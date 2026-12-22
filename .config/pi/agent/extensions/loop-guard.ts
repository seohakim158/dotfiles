/**
 * Loop guard: watches every tool call and blocks repetition loops —
 * identical calls in a row, alternating A-B-A-B cycles, calls that keep
 * failing, and high-frequency repeats within a sliding window. Blocked
 * calls return a stop instruction instead of executing.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

function stableStringify(v: unknown): string {
	if (v === null || typeof v !== "object") return JSON.stringify(v) ?? "undefined";
	if (Array.isArray(v)) return `[${v.map(stableStringify).join(",")}]`;
	const keys = Object.keys(v as Record<string, unknown>).sort();
	return `{${keys
		.map((k) => `${JSON.stringify(k)}:${stableStringify((v as Record<string, unknown>)[k])}`)
		.join(",")}}`;
}

const sigOf = (toolName: string, input: unknown) =>
	`${toolName}:${stableStringify(input ?? {})}`;

export default function (pi: ExtensionAPI) {
	const history: string[] = [];
	const failures = new Map<string, number>();
	const byId = new Map<string, string>();

	pi.on("session_start", () => {
		history.length = 0;
		failures.clear();
		byId.clear();
	});

	pi.on("tool_call", async (event, ctx) => {
		const sig = sigOf(event.toolName, event.input);
		const n = history.length;
		let reason: string | undefined;

		const failCount = failures.get(sig) ?? 0;
		if (failCount >= 2) {
			reason = `Loop guard: "${event.toolName}" with these exact arguments has already failed ${failCount} times. Do not retry it. Try a different approach or report the exact error to the user.`;
		} else if (n >= 2 && history[n - 1] === sig && history[n - 2] === sig) {
			reason = `Loop guard: identical call repeated 3 times in a row (${event.toolName}). Stop repeating it — batch repeated presses with the click tool's sequence parameter where applicable, or report the result you already have.`;
		} else if (
			n >= 4 &&
			history[n - 4] === sig &&
			history[n - 2] === sig &&
			history[n - 3] === history[n - 1] &&
			history[n - 4] !== history[n - 3]
		) {
			reason = `Loop guard: alternating loop detected (${history[n - 3]} <-> ${sig}). Break the cycle: do not repeat these calls; try a different approach or report the exact error/result to the user.`;
		} else {
			const recent = history.slice(-20);
			const count = recent.filter((s) => s === sig).length;
			if (count >= 6) {
				reason = `Loop guard: identical call ${count} times in the last ${recent.length} calls (${event.toolName}). Stop repeating it; report what you have or change approach.`;
			}
		}

		if (reason) {
			ctx.ui.notify(reason, "warning");
			return { block: true, reason };
		}

		history.push(sig);
		byId.set(event.toolCallId, sig);
		if (history.length > 200) history.splice(0, history.length - 200);
		return {};
	});

	pi.on("tool_result", async (event) => {
		const sig = byId.get(event.toolCallId) ?? sigOf(event.toolName, event.input);
		if (event.isError) failures.set(sig, (failures.get(sig) ?? 0) + 1);
		else failures.delete(sig);
		byId.delete(event.toolCallId);
		return {};
	});
}
