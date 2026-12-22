/**
 * Typed screen tools wrapping the Peekaboo CLI:
 * - see_screen: capture an app's UI element list + screenshot (path returned;
 *   read the PNG with the read tool if visual detail is needed)
 * - click: click an element by visible label text, element id from a
 *   see_screen result, or coordinates. A fresh snapshot is taken internally
 *   first, so callers never juggle snapshot ids.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "typebox";
import { execFile } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { promisify } from "node:util";

const execFileAsync = promisify(execFile);
const PEEKABOO = join(process.env.HOME ?? "", ".local/bin/peekaboo");

// Last element dump per app (element ids are snapshot-specific and shift
// when the UI changes, so id-based clicks re-resolve by label instead).
const lastSeeByApp = new Map<string, any[]>();

// Accessibility labels often spell symbols as words ("Plus", not "+").
// If a click by symbol fails, retry once with the word (and vice versa).
const QUERY_VARIANTS: Record<string, string[]> = {
	"+": ["Add", "Plus"],
	"=": ["Equals"],
	"-": ["Subtract", "Minus"],
	"−": ["Subtract", "Minus"],
	"×": ["Multiply", "Times"],
	"*": ["Multiply", "Times"],
	"÷": ["Divide"],
	"/": ["Divide"],
	Plus: ["Add", "+"],
	Add: ["Plus", "+"],
	Equals: ["="],
	Subtract: ["Minus", "-"],
	Minus: ["Subtract", "-"],
	Multiply: ["Times", "×", "*"],
	Times: ["Multiply", "×", "*"],
	Divide: ["÷", "/"],
};

async function runPeekaboo(
	args: string[],
	envExtra?: Record<string, string>,
): Promise<{ stdout: string; stderr: string; ok: boolean }> {
	try {
		const { stdout, stderr } = await execFileAsync(PEEKABOO, args, {
			timeout: 60000,
			maxBuffer: 4 * 1024 * 1024,
			...(envExtra ? { env: { ...process.env, ...envExtra } } : {}),
		});
		return { stdout, stderr, ok: true };
	} catch (e: any) {
		return {
			stdout: String(e?.stdout ?? ""),
			stderr: String(e?.stderr ?? e?.message ?? e),
			ok: false,
		};
	}
}

type SeeResult = { stdout: string; stderr: string; ok: boolean; shot: string; launched: boolean };

async function seeApp(app?: string): Promise<SeeResult> {
	const attempt = async (): Promise<SeeResult> => {
		const shot = join(tmpdir(), `pi-see-${Date.now()}.png`);
		const args = ["see", "--path", shot];
		if (app) args.push("--app", app);
		// Full element list, not Peekaboo's truncated 10-element summary.
		const r = await runPeekaboo(args, { PEEKABOO_AX_MAX_ELEMENTS: "500" });
		return { ...r, shot, launched: false };
	};
	let r = await attempt();
	if (!r.ok && app) {
		// App may simply not be running: launch it and retry once.
		try {
			await execFileAsync("/usr/bin/open", ["-a", app], { timeout: 15000 });
		} catch {}
		await new Promise((res) => setTimeout(res, 1500));
		const retry = await attempt();
		if (retry.ok) return { ...retry, launched: true };
		return retry;
	}
	return r;
}

type JsonSee = SeeResult & {
	elements: any[];
	snapshotId?: string;
	appName?: string;
	title?: string;
	count?: number;
	interactable?: number;
};

async function seeAppJson(app?: string): Promise<JsonSee> {
	const attempt = async (): Promise<JsonSee> => {
		const shot = join(tmpdir(), `pi-see-${Date.now()}.png`);
		const args = ["see", "--json", "--path", shot];
		if (app) args.push("--app", app);
		const r = await runPeekaboo(args);
		let elements: any[] = [];
		let snapshotId: string | undefined;
		let appName: string | undefined;
		let title: string | undefined;
		let count: number | undefined;
		let interactable: number | undefined;
		try {
			const d = JSON.parse(r.stdout);
			elements = d?.data?.ui_elements ?? [];
			snapshotId = d?.data?.snapshot_id;
			appName = d?.data?.application_name;
			title = d?.data?.window_title;
			count = d?.data?.element_count;
			interactable = d?.data?.interactable_count;
		} catch {}
		if (elements.length > 0) lastSeeByApp.set(app ?? "frontmost", elements);
		return { ...r, shot, launched: false, elements, snapshotId, appName, title, count, interactable };
	};
	let r = await attempt();
	if (!r.ok && app) {
		try {
			await execFileAsync("/usr/bin/open", ["-a", app], { timeout: 15000 });
		} catch {}
		await new Promise((res) => setTimeout(res, 1500));
		const retry = await attempt();
		if (retry.ok) return { ...retry, launched: true };
		return retry;
	}
	return r;
}

async function freshSnapshot(app?: string): Promise<string | undefined> {
	const r = await seeApp(app);
	const m = r.stdout.match(/Snapshot ID:\s*(\S+)/);
	return m?.[1];
}

export default function (pi: ExtensionAPI) {
	const clickFailures = new Map<string, number>();
	pi.registerTool({
		name: "see_screen",
		label: "See Screen",
		description:
			"Capture an app's UI elements (Peekaboo see) and return the element list with element ids (elem_N) plus the screenshot path. Omit app for the frontmost app. Launches the app automatically if it isn't running. Read the screenshot PNG with the read tool if you need visual detail. Call this before clicking anything unfamiliar.",
		promptSnippet: "Inspect app UI elements and screenshot via Peekaboo see",
		parameters: Type.Object({
			app: Type.Optional(
				Type.String({
					description: "Application name or bundle id (e.g. Calculator, net.imput.helium). Omit for frontmost app.",
				}),
			),
		}),
		async execute(_id, params) {
			const app = params.app?.trim() || undefined;
			const r = await seeAppJson(app);
			const shot = r.shot;
			const snap = r.snapshotId;
			let body: string;
			if (r.elements.length > 0) {
				const lines = [
					`Application: ${r.appName ?? app ?? "frontmost"}${r.title ? ` — ${r.title}` : ""} (${r.count ?? r.elements.length} elements, ${r.interactable ?? "?"} interactable)`,
				];
				for (const e of r.elements.slice(0, 120)) {
					const label = String(e.label || e.description || "").trim();
					const val = (e as any).value;
					const suffix = val !== undefined && String(val) !== label ? ` = ${val}` : "";
					if (!label && !suffix) continue;
					lines.push(`• ${e.id} (${e.role_description || e.role}) - ${label}${suffix}`);
				}
				if (r.elements.length > 120) {
					lines.push(`... and ${r.elements.length - 120} more elements (read the screenshot for the rest)`);
				}
				body = lines.join("\n");
			} else {
				body = r.stdout.trim();
			}
			const text = [
				body,
				r.stderr.trim(),
				r.launched ? `Launched ${app} automatically (was not running)` : "",
				`Screenshot: ${shot}`,
				snap ? `Snapshot ID: ${snap}` : "",
				"To read on-screen text: use the element labels/values above. If the text you need is custom-drawn and missing from the elements, read the screenshot PNG with the read tool.",
			]
				.filter(Boolean)
				.join("\n");
			return {
				content: [{ type: "text", text: text || "(no output)" }],
				details: { app: app ?? "frontmost", snapshot: snap, ok: r.ok },
				...(r.ok ? {} : { isError: true }),
			} as any;
		},
	});

	pi.registerTool({
		name: "click",
		label: "Click",
		description:
			"THE tool for clicking/pressing any on-screen UI element (buttons, links, controls). Always use this for clicks — never AppleScript, System Events, or bash osascript for clicking. Identifies the element by visible label text (query), element id (elem_N from see_screen), or window-relative coordinates. For a sequence of presses (e.g. calculator keys '1', '+', '2', '='), pass them all in ONE call via sequence instead of separate calls. Provide app whenever possible. Background delivery by default; set foreground only when the target window must be focused. Verify the result afterwards (see_screen or a state query). If the app isn't running it is launched automatically. Symbol queries (+, =, ×, ÷) automatically retry with word labels (Add, Equals, Multiply, Divide) and resolve via the full element list when needed.",
		promptSnippet: "Click UI elements by label/id/coordinates via Peekaboo (background by default)",
		promptGuidelines: [
			"For every UI click or button press, use the click tool; never use applescript or bash osascript to click elements.",
			"Use see_screen to discover element labels/ids, then use the click tool by query label; verify state after clicking.",
			"Use the click tool's sequence parameter to batch sequential presses (e.g. calculator keys) into ONE call, not one call per press.",
		],
		parameters: Type.Object({
			app: Type.Optional(Type.String({ description: "Target application name or bundle id (e.g. Calculator)" })),
			query: Type.Optional(
				Type.String({ description: "Visible element text/label to click, e.g. '7' or 'New Tab'" }),
			),
			sequence: Type.Optional(
				Type.Array(Type.String(), {
					description:
						"Ordered list of element labels to click in ONE call, e.g. ['1', '+', '2', '='] for a calculator sequence. Stops at first failure.",
				}),
			),
			elementId: Type.Optional(
				Type.String({ description: "Element id from see_screen output, e.g. elem_42" }),
			),
			x: Type.Optional(Type.Number({ description: "Window-relative x coordinate (with y)" })),
			y: Type.Optional(Type.Number({ description: "Window-relative y coordinate (with x)" })),
			button: Type.Optional(
				Type.Union([Type.Literal("left"), Type.Literal("right"), Type.Literal("middle")], {
					description: "Mouse button. Default left.",
				}),
			),
			double: Type.Optional(Type.Boolean({ description: "Double-click instead of single" })),
			foreground: Type.Optional(
				Type.Boolean({ description: "Focus the target window and use foreground delivery" }),
			),
		}),
		async execute(_id, params) {
			const app = params.app?.trim() || undefined;
			type OneClick = { query?: string; elementId?: string; x?: number; y?: number };
			const ones: OneClick[] = params.sequence?.length
				? params.sequence.map((q: string) => ({ query: q }))
				: [{ query: params.query, elementId: params.elementId, x: params.x, y: params.y }];

			const buildArgs = (
				one: OneClick,
				opts: { query?: string; onId?: string; snapshot?: string } = {},
			): string[] => {
				const args: string[] = ["click", "--wait-for", "2000"];
				const q = opts.query ?? one.query;
				const onId = opts.onId ?? one.elementId;
				if (q && !onId) args.push(q);
				if (opts.snapshot) args.push("--snapshot", opts.snapshot);
				if (onId) args.push("--on", onId);
				if (one.x !== undefined && one.y !== undefined) {
					args.push("--at", `${Math.round(one.x)},${Math.round(one.y)}`);
				}
				if (app) args.push("--app", app);
				if (params.button === "right") args.push("--right");
				if (params.button === "middle") args.push("--middle");
				if (params.double) args.push("--double");
				if (params.foreground) args.push("--foreground");
				return args;
			};

			const attemptOne = async (one: OneClick) => {
				// Element ids shift between snapshots when the UI changes: remap
				// an id-only click to its label from the last see dump, then click by label.
				if (one.elementId && !one.query) {
					const cached = lastSeeByApp.get(app ?? "frontmost");
					const el = cached?.find((e: any) => e.id === one.elementId);
					const label = el ? String(el.label || el.description || "").trim() : "";
					if (label) one = { ...one, query: label, elementId: undefined };
				}
				// Fast path: no snapshot minting; Peekaboo uses the latest snapshot.
				let r = await runPeekaboo(buildArgs(one));
				let retriedAs: string | undefined;
				if (!r.ok && one.query) {
					const snapshot = await freshSnapshot(app);
					for (const alt of [one.query, ...(QUERY_VARIANTS[one.query] ?? [])]) {
						const retry = await runPeekaboo(buildArgs(one, { query: alt, snapshot }));
						if (retry.ok) {
							r = retry;
							retriedAs = alt === one.query ? undefined : alt;
							break;
						}
					}
					if (!r.ok && app) {
						const see = await seeAppJson(app);
						const wanted = [one.query, ...(QUERY_VARIANTS[one.query] ?? [])].map((s) =>
							s.toLowerCase(),
						);
						const el = see.elements.find((e) =>
							wanted.includes(String(e.label || e.description || "").trim().toLowerCase()),
						);
						if (el?.id) {
							const retry = await runPeekaboo(
								buildArgs(one, { onId: el.id, snapshot: see.snapshotId }),
							);
							if (retry.ok) {
								r = retry;
								retriedAs = `${el.label || el.description} (${el.id})`;
							}
						}
					}
				} else if (!r.ok && (one.elementId || one.x !== undefined)) {
					const snapshot = await freshSnapshot(app);
					const retry = await runPeekaboo(buildArgs(one, { snapshot }));
					if (retry.ok) r = retry;
				}
				return { r, retriedAs };
			};

			const lines: string[] = [];
			let allOk = true;
			for (let i = 0; i < ones.length; i++) {
				const one = ones[i];
				const failKey = `${app ?? "frontmost"}|${one.query ?? one.elementId ?? `${one.x},${one.y}`}`;
				const priorFails = clickFailures.get(failKey) ?? 0;
				if (priorFails >= 2) {
					lines.push(
						`[${i + 1}] STOP: click (${failKey}) already failed ${priorFails} times — do not retry; report the exact error to the user.`,
					);
					allOk = false;
					break;
				}
				const { r, retriedAs } = await attemptOne(one);
				if (r.ok) clickFailures.delete(failKey);
				else clickFailures.set(failKey, priorFails + 1);
				const base =
					[r.stdout.trim(), r.stderr.trim()].filter(Boolean).join("\n") ||
					(r.ok ? "clicked" : "click failed (no output)");
				lines.push(`[${i + 1}] ${retriedAs ? `(resolved as "${retriedAs}") ` : ""}${base}`);
				if (!r.ok) {
					allOk = false;
					break;
				}
			}
			return {
				content: [{ type: "text", text: lines.join("\n") }],
				details: { app: app ?? "frontmost", ok: allOk, clicks: ones.length },
				...(allOk ? {} : { isError: true }),
			} as any;
		},
	});

	pi.registerTool({
		name: "fill_field",
		label: "Fill Field",
		description:
			"Set a text field's value directly via Accessibility (Peekaboo set-value), e.g. a browser address/search bar. Resolves the field from a fresh element dump by label/element id, tries set-value first, falls back to typed input with clear. submit=true presses Return afterwards and waits briefly for navigation. Use this for typing URLs, search queries, and form fields — never AppleScript keystrokes.",
		promptSnippet: "Fill text fields (address bars, forms) via Accessibility set-value with optional Enter submit",
		promptGuidelines: [
			"For typing into fields/address bars, use fill_field with the exact label from see_screen (e.g. 'Address and search bar') and submit: true for URLs/searches.",
		],
		parameters: Type.Object({
			app: Type.Optional(Type.String({ description: "Target application name or bundle id (e.g. Helium)" })),
			query: Type.Optional(
				Type.String({ description: "Field label from see_screen, e.g. 'Address and search bar'" }),
			),
			elementId: Type.Optional(
				Type.String({ description: "Field element id from see_screen, e.g. elem_12" }),
			),
			value: Type.String({ description: "Text to put in the field" }),
			submit: Type.Optional(
				Type.Boolean({ description: "Press Return after setting the value (navigate/submit)" }),
			),
		}),
		async execute(_id, params) {
			const app = params.app?.trim() || undefined;
			const see = await seeAppJson(app);

			let onTarget: string | undefined;
			if (see.elements.length > 0) {
				let wanted: string[] = [params.query, params.elementId].filter(Boolean) as string[];
				if (params.elementId && !params.query) {
					const cached = lastSeeByApp.get(app ?? "frontmost")?.find((e: any) => e.id === params.elementId);
					const lab = String(cached?.label || cached?.description || "").trim();
					if (lab) wanted = [lab];
				}
				const editable = see.elements.filter(
					(e: any) =>
						["textField", "searchField", "comboBox", "textArea"].includes(e.role) ||
						e.ax_role === "AXTextField" ||
						e.ax_role === "AXComboBox",
				);
				const pool = editable.length > 0 ? editable : see.elements;
				const el = pool.find((e: any) =>
					wanted.some(
						(w) =>
							String(e.label || e.description || "").trim().toLowerCase() ===
								String(w).toLowerCase() ||
							String(e.label || e.description || "")
								.trim()
								.toLowerCase()
								.includes(String(w).toLowerCase()),
					),
				);
				if (el?.id) onTarget = el.id;
			}

			const parts: string[] = [];
			let ok = false;
			let method = "";

			if (onTarget) {
				const args = ["set-value", params.value, "--on", onTarget];
				if (see.snapshotId) args.push("--snapshot", see.snapshotId);
				if (app) args.push("--app", app);
				const r = await runPeekaboo(args);
				parts.push(
					`set-value(${onTarget}): ${[r.stdout.trim(), r.stderr.trim()].filter(Boolean).join("\n") || (r.ok ? "ok" : "failed")}`,
				);
				ok = r.ok;
				method = "set-value";
			}

			if (!ok) {
				const args = ["type", params.value];
				if (see.snapshotId) args.push("--snapshot", see.snapshotId);
				args.push("--clear");
				if (app) args.push("--app", app);
				const r = await runPeekaboo(args);
				parts.push(
					`type: ${[r.stdout.trim(), r.stderr.trim()].filter(Boolean).join("\n") || (r.ok ? "ok" : "failed")}`,
				);
				ok = r.ok;
				method = "type";
			}

			if (ok && params.submit) {
				const args = ["press", "Return", ...(app ? ["--app", app] : []), "--foreground"];
				const r = await runPeekaboo(args);
				parts.push(
					`submit(Return): ${[r.stdout.trim(), r.stderr.trim()].filter(Boolean).join("\n") || (r.ok ? "ok" : "failed")}`,
				);
				ok = r.ok;
				await new Promise((res) => setTimeout(res, 1500));
			}

			const text = parts.join("\n");
			return {
				content: [
					{ type: "text", text: text || (ok ? `${method} ok` : "fill_field failed with no output") },
				],
				details: { app: app ?? "frontmost", method, ok },
				...(ok ? {} : { isError: true }),
			} as any;
		},
	});

	pi.registerTool({
		name: "press_key",
		label: "Press Key",
		description:
			"Press keyboard key(s)/chords in an app via Peekaboo press, e.g. 'Return', 'Escape', 'Tab', 'cmd+t', 'cmd+l'. Background delivery with an app target by default; foreground=true focuses the target first (required for some chords).",
		promptSnippet: "Send keyboard shortcuts/keys to an app via Peekaboo press",
		parameters: Type.Object({
			app: Type.Optional(Type.String({ description: "Target application name or bundle id" })),
			keys: Type.String({
				description: "Key or chord, e.g. Return, Escape, Tab, cmd+t, cmd+l (space-separated for sequences)",
			}),
			foreground: Type.Optional(
				Type.Boolean({ description: "Focus the target app first (required for some chords)" }),
			),
		}),
		async execute(_id, params) {
			const app = params.app?.trim() || undefined;
			const tokens = params.keys.trim().split(/\s+/).filter(Boolean);
			// Foreground presses focus the target window first (needed when it
			// does not hold keyboard focus - background keystrokes cannot reach
			// unfocused windows). Without foreground, mint a fresh exact-window
			// snapshot and deliver in the background against that receipt.
			const snapshot = !params.foreground && app ? await freshSnapshot(app) : undefined;
			const args = [
				"press",
				...tokens,
				...(app ? ["--app", app] : []),
				...(snapshot ? ["--snapshot", snapshot] : params.foreground ? ["--foreground"] : []),
			];
			const r = await runPeekaboo(args);
			const text =
				[r.stdout.trim(), r.stderr.trim()].filter(Boolean).join("\n") || (r.ok ? "pressed" : "press failed (no output)");
			return {
				content: [{ type: "text", text }],
				details: { app: app ?? "frontmost", ok: r.ok },
				...(r.ok ? {} : { isError: true }),
			} as any;
		},
	});
}
