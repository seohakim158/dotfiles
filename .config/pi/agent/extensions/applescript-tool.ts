/**
 * Typed AppleScript/JXA tool: the script language is an explicit field and
 * the script is passed to osascript on stdin (no shell quoting), so the
 * two syntaxes can't be mangled by shell escaping or mixed accidentally.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "typebox";
import { execFile } from "node:child_process";
import { promisify } from "node:util";

const execFileAsync = promisify(execFile);

const PARAMS = Type.Object({
	language: Type.Optional(
		Type.Union([Type.Literal("applescript"), Type.Literal("javascript")], {
			description: "Script language. Default: applescript.",
		}),
	),
	script: Type.String({
		description:
			'Complete script source in the chosen language only. AppleScript: tell/application syntax, e.g. tell application "Finder" to get name. JavaScript (JXA): Application("Finder").name(), no tell blocks.',
	}),
});

export default function (pi: ExtensionAPI) {
	pi.registerTool({
		name: "applescript",
		label: "AppleScript / JXA",
		description:
			'Execute an AppleScript or JavaScript-for-Automation (JXA) script via osascript, passed on stdin with no shell quoting. Pick exactly one language and write pure syntax in it: AppleScript uses `tell application "X" to ...`; JavaScript uses JXA `Application("X")` calls and no tell blocks. Returns stdout; failures include stderr. NOT for clicking or pressing UI elements — use the click tool for ALL UI interaction; this tool is only for app-internal data/scripting (counts, titles, document content).',
		promptSnippet: "Run AppleScript/JXA scripts with explicit language selection (no shell quoting)",
		promptGuidelines: [
			"Use the applescript tool instead of shell osascript one-liners; set language to match the syntax you wrote.",
			"Never use the applescript tool to click or press UI elements — use the click tool for all UI interaction.",
		],
		parameters: PARAMS,
		async execute(_toolCallId, params) {
			const language = params.language === "javascript" ? "javascript" : "applescript";
			const args = language === "javascript" ? ["-l", "JavaScript"] : [];
			try {
				const { stdout, stderr } = await execFileAsync("/usr/bin/osascript", args, {
					input: params.script,
					timeout: 60000,
					maxBuffer: 1024 * 1024,
				});
				const out = [stdout, stderr].filter(Boolean).join("").trim() || "(no output)";
				return { content: [{ type: "text", text: out }], details: { language, ok: true } };
			} catch (e: any) {
				const out =
					[e?.stdout, e?.stderr].filter(Boolean).join("").trim() || String(e?.message ?? e);
				return {
					content: [{ type: "text", text: `osascript (${language}) failed:\n${out}` }],
					details: { language, ok: false },
					isError: true,
				} as any;
			}
		},
	});
}
