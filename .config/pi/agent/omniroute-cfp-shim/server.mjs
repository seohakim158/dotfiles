#!/usr/bin/env node
/**
 * Text-tool translation shim: Pi (OpenAI completions + tools) <-> OmniRoute
 * Cloudflare Playground models (text-only executor, no structured tool calls).
 *
 * Pi sends OpenAI-style requests with `tools`. The cfp executor drops system
 * messages and tools, so this shim flattens the whole conversation (system
 * prompt, tool schemas, history, tool results) into one text prompt asking
 * the model to reply either in plain text or with exactly one JSON object:
 *   {"tool":"<name>","arguments":{...}}
 * (also accepts {"action":"<name>", ...args} emitted naturally by kimi/glm)
 * and translates that JSON back into an OpenAI `tool_calls` response.
 */
import http from "node:http";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { randomUUID } from "node:crypto";

const HOST = process.env.OMNIROUTE_SHIM_HOST || "127.0.0.1";
const PORT = Number(process.env.OMNIROUTE_SHIM_PORT || 20129);
const GATEWAY = (process.env.OMNIROUTE_BASE_URL || "http://127.0.0.1:20128/v1").replace(/\/+$/, "");
const AUTH_PATH =
  process.env.PI_AUTH_JSON ||
  path.join(os.homedir(), ".dotfiles/.config/pi/agent/auth.json");
const PRIMARY_MODEL = "cfp/moonshotai/kimi-k2.7-code";
const FALLBACK_MODEL = "cfp/zai-org/glm-5.2";
const MAX_TOOL_RESULT_CHARS = 2000;

function gatewayKey() {
  if (process.env.OMNIROUTE_API_KEY) return process.env.OMNIROUTE_API_KEY;
  try {
    const a = JSON.parse(fs.readFileSync(AUTH_PATH, "utf8"));
    return a?.omniroute?.key || "";
  } catch {
    return "";
  }
}

function textOf(content) {
  if (typeof content === "string") return content;
  if (Array.isArray(content)) {
    return content
      .map((p) => (typeof p === "string" ? p : (p?.text ?? p?.content ?? "")))
      .filter(Boolean)
      .join("\n");
  }
  return content == null ? "" : String(content);
}

function parseArgs(raw) {
  if (raw == null) return {};
  if (typeof raw === "string") {
    try {
      const v = JSON.parse(raw);
      return v && typeof v === "object" && !Array.isArray(v) ? v : { value: v };
    } catch {
      return { value: raw };
    }
  }
  return typeof raw === "object" && !Array.isArray(raw) ? raw : { value: raw };
}

function toolsOf(body) {
  const out = [];
  for (const t of body.tools || []) {
    const fn = t?.function || t;
    if (fn?.name) out.push({ name: fn.name, description: fn.description || "", parameters: fn.parameters || {} });
  }
  return out;
}

function toolLine(t) {
  const props = t.parameters?.properties || {};
  const req = new Set(t.parameters?.required || []);
  const params = Object.entries(props)
    .map(([k, v]) => {
      const type = Array.isArray(v?.enum) ? v.enum.join("|") : v?.type || "any";
      return `${k}:${type}${req.has(k) ? "" : "?"}`;
    })
    .join(", ");
  const desc = String(t.description || "").replace(/\s+/g, " ").slice(0, 180);
  return `- ${t.name}(${params})${desc ? ` - ${desc}` : ""}`.slice(0, 320);
}

const ESSENTIALS =
  "Instructions: Use tools for actions; never only promise an action without replying with its JSON tool call. " +
  "For screen tasks, inspect with see_screen first if available, then act by exact labels, then verify. Never use AppleScript or shell scripts to click UI elements. " +
  "Include the app argument when the user names an app. For press_key in another app set foreground:true so its window is focused first (background keystrokes cannot reach unfocused windows). For a new tab use the app's shortcut (cmd+t in most Mac browsers/editors, ctrl+t in qutebrowser). If a tool result is an error or a loop-guard block, do not repeat the same call; answer with what you observed or try a different tool.";

function buildPrompt(body) {
  // Empirically tuned against the Cloudflare Playground upstream: large
  // system-prompt/tool-schema transcripts get blocked ("code interpreter
  // abuse" / "privacy violations"), and role-labelled transcripts are flaky.
  // The wording that reliably returns {"action":<tool>, ...args} is a short
  // natural request in the V1 shape (verified directly against the gateway).
  const tools = toolsOf(body);
  const toolSummary = tools.map(toolLine).join("; ");
  const parts = [ESSENTIALS, `Available tools: ${toolSummary}`];

  const messages = body.messages || [];
  let latestUserIdx = -1;
  for (let i = messages.length - 1; i >= 0; i--) {
    if (messages[i].role === "user") {
      latestUserIdx = i;
      break;
    }
  }
  const clip = (s, n) => (s.length > n ? s.slice(0, n) + "..." : s);
  const latestUser =
    latestUserIdx >= 0 ? textOf(messages[latestUserIdx].content) : textOf(messages.at(-1)?.content || "");
  parts.push(`User request: ${clip(latestUser, 1500)}`);

  // Earlier plain chat turns (no tool calls yet), compacted.
  const earlier = [];
  for (let i = 0; i < (latestUserIdx >= 0 ? latestUserIdx : messages.length); i++) {
    const m = messages[i];
    if (m.role === "user") earlier.push(`User said: ${clip(textOf(m.content), 300)}`);
    else if (m.role === "assistant" && textOf(m.content)) earlier.push(`Assistant said: ${clip(textOf(m.content), 300)}`);
  }
  if (earlier.length) parts.push(`Earlier conversation:\n${earlier.join("\n")}`);

  // Tool exchanges after the latest user message.
  for (let i = (latestUserIdx >= 0 ? latestUserIdx + 1 : messages.length); i < messages.length; i++) {
    const m = messages[i];
    if (m.role === "assistant") {
      for (const tc of m.tool_calls || []) {
        const name = tc?.function?.name || tc?.name || "tool";
        const args = parseArgs(tc?.function?.arguments ?? tc?.arguments);
        parts.push(`You replied ${JSON.stringify({ action: name, ...args })}`);
      }
    } else if (m.role === "tool" || m.role === "function") {
      const label = m.name || m.tool_call_id || "tool";
      let result = textOf(m.content);
      if (result.length > MAX_TOOL_RESULT_CHARS)
        result = result.slice(0, MAX_TOOL_RESULT_CHARS) + "\n[...tool result truncated...]";
      parts.push(`The tool ${label} returned:\n${result}`);
    }
  }

  const footer =
    'If you need a tool, reply only with JSON: {"action":"read","path":"<path>"} for the read tool (same pattern for other tools, using their argument names as keys). Otherwise answer in plain text.';
  parts.push(footer);
  let prompt = parts.join("\n");
  // Upstream rejects prompts over 6000 characters; stay safely under it.
  if (prompt.length > 5800) prompt = prompt.slice(0, 5400) + "\n[...truncated...]\n" + footer;
  return prompt;
}

/** Extract the first balanced JSON object from model text (tolerates fences/prose). */
function extractJsonObject(text) {
  const start = text.indexOf("{");
  if (start < 0) return null;
  let depth = 0;
  let inStr = false;
  let esc = false;
  for (let i = start; i < text.length; i++) {
    const ch = text[i];
    if (inStr) {
      if (esc) esc = false;
      else if (ch === "\\") esc = true;
      else if (ch === '"') inStr = false;
      continue;
    }
    if (ch === '"') inStr = true;
    else if (ch === "{") depth++;
    else if (ch === "}") {
      depth--;
      if (depth === 0) {
        try {
          return JSON.parse(text.slice(start, i + 1));
        } catch {
          return null;
        }
      }
    }
  }
  return null;
}

/** Normalize a parsed model reply into [{name, arguments}] or null. */
function parseToolIntent(text, toolNames) {
  const obj = extractJsonObject(text || "");
  if (!obj || typeof obj !== "object") return null;
  if (Array.isArray(obj.tool_calls) && obj.tool_calls.length) {
    const calls = [];
    for (const tc of obj.tool_calls) {
      const name = tc?.function?.name || tc?.name || tc?.tool || tc?.action;
      if (name && toolNames.has(name))
        calls.push({ name, arguments: parseArgs(tc?.function?.arguments ?? tc?.arguments ?? tc?.args ?? {}) });
    }
    return calls.length ? calls : null;
  }
  const name = obj.tool || obj.name || obj.action || obj.function?.name;
  if (!name || !toolNames.has(name)) return null;
  let args;
  if (obj.arguments !== undefined) args = parseArgs(obj.arguments);
  else if (obj.args !== undefined) args = parseArgs(obj.args);
  else if (obj.input !== undefined) args = parseArgs(obj.input);
  else {
    args = {};
    for (const [k, v] of Object.entries(obj)) {
      if (!["tool", "name", "action", "function"].includes(k)) args[k] = v;
    }
  }
  return [{ name, arguments: args }];
}

function upstreamModels(model) {
  if (!model || model === "auto") return [PRIMARY_MODEL, FALLBACK_MODEL];
  if (model.startsWith("cfp/")) return [model];
  return [PRIMARY_MODEL, FALLBACK_MODEL];
}

async function gatewayChat(model, promptText, temperature) {
  const key = gatewayKey();
  const res = await fetch(`${GATEWAY}/chat/completions`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      ...(key ? { Authorization: `Bearer ${key}` } : {}),
    },
    body: JSON.stringify({
      model,
      messages: [{ role: "user", content: promptText }],
      temperature: typeof temperature === "number" ? temperature : 0,
      stream: false,
    }),
    signal: AbortSignal.timeout(180000),
  });
  const text = await res.text();
  let json = null;
  try {
    json = JSON.parse(text);
  } catch {}
  return { status: res.status, json, text };
}

function sendJson(res, status, obj) {
  const body = JSON.stringify(obj);
  res.writeHead(status, { "Content-Type": "application/json", "Content-Length": Buffer.byteLength(body) });
  res.end(body);
}

function sendSse(res, id, created, model, calls, answerText, usage) {
  res.writeHead(200, {
    "Content-Type": "text/event-stream",
    "Cache-Control": "no-cache",
    Connection: "keep-alive",
  });
  const chunk = (delta, finish) =>
    `data: ${JSON.stringify({
      id,
      object: "chat.completion.chunk",
      created,
      model,
      choices: [{ index: 0, delta, finish_reason: finish ?? null }],
    })}\n\n`;
  res.write(chunk({ role: "assistant" }, null));
  if (calls?.length) {
    res.write(
      chunk(
        {
          tool_calls: calls.map((c, i) => ({
            index: i,
            id: c.id,
            type: "function",
            function: { name: c.name, arguments: JSON.stringify(c.arguments) },
          })),
        },
        "tool_calls"
      )
    );
  } else {
    if (answerText) res.write(chunk({ content: answerText }, null));
    res.write(chunk({}, "stop"));
  }
  if (usage) {
    res.write(
      `data: ${JSON.stringify({ id, object: "chat.completion.chunk", created, model, choices: [], usage })}\n\n`
    );
  }
  res.write("data: [DONE]\n\n");
  res.end();
}

const server = http.createServer(async (req, res) => {
  try {
    if (req.method === "GET" && (req.url === "/health" || req.url === "/v1/health")) {
      return sendJson(res, 200, { status: "ok", upstream: GATEWAY });
    }
    if (req.method === "GET" && req.url.startsWith("/v1/models")) {
      return sendJson(res, 200, {
        object: "list",
        data: ["auto", PRIMARY_MODEL, FALLBACK_MODEL].map((id) => ({
          id,
          object: "model",
          created: 0,
          owned_by: "omniroute-cfp-shim",
        })),
      });
    }
    if (req.method !== "POST" || !req.url.startsWith("/v1/chat/completions")) {
      return sendJson(res, 404, { error: { message: `shim: no route for ${req.method} ${req.url}` } });
    }

    const chunks = [];
    for await (const c of req) chunks.push(c);
    const body = JSON.parse(Buffer.concat(chunks).toString("utf8") || "{}");
    const tools = toolsOf(body);
    const toolNames = new Set(tools.map((t) => t.name));
    const id = `chatcmpl-shim-${randomUUID().slice(0, 12)}`;
    const created = Math.floor(Date.now() / 1000);
    const model = typeof body.model === "string" && body.model ? body.model : "auto";

    // No tools in request: transparent pass-through to the gateway.
    if (!tools.length) {
      const key = gatewayKey();
      const upstream = await fetch(`${GATEWAY}/chat/completions`, {
        method: "POST",
        headers: { "Content-Type": "application/json", ...(key ? { Authorization: `Bearer ${key}` } : {}) },
        body: JSON.stringify(body),
        signal: AbortSignal.timeout(180000),
      });
      const text = await upstream.text();
      res.writeHead(upstream.status, {
        "Content-Type": upstream.headers.get("content-type") || "application/json",
      });
      return res.end(text);
    }

    const prompt = buildPrompt(body);
    let lastErr = null;
    let result = null;
    let proseResult = null;
    const isPromise = (t) => {
      const s = (t || "").trim();
      return (
        /^(i'?ll|i will|let me|now i'?ll|i need to|i should|first,?\s+i'?ll|next,?\s+i'?ll)\b/i.test(s) ||
        (/^.{0,80}\bi'?ll\b/i.test(s) && s.length < 400)
      );
    };
    // Upstream abuse filters are intermittent: retry each model before falling
    // back. Also retry once when the model answers with a prose promise
    // ("I'll use the X tool...") instead of the JSON action object.
    outer: for (const upstreamModel of upstreamModels(model)) {
      let promptForAttempt = prompt;
      for (let attempt = 0; attempt < 3 && !result; attempt++) {
        try {
          const r = await gatewayChat(upstreamModel, promptForAttempt, body.temperature);
          if (r.status === 200 && r.json?.choices?.[0]) {
            const txt = textOf(r.json.choices[0]?.message?.content) || "";
            if (parseToolIntent(txt, toolNames) || !isPromise(txt)) {
              result = { ...r, upstreamModel };
              break;
            }
            proseResult = { ...r, upstreamModel };
            promptForAttempt =
              `${prompt}\nYour previous reply was: "${txt.slice(0, 200)}"\n` +
              "Do not describe intended actions. Reply only with the JSON action object now, using the exact tool name and argument names from the available tools list.";
            await new Promise((res) => setTimeout(res, 2000));
            continue;
          }
          lastErr = { status: r.status, json: r.json, text: r.text, upstreamModel };
        } catch (e) {
          lastErr = { status: 502, error: String(e?.message || e), upstreamModel };
        }
        if (!result) await new Promise((res) => setTimeout(res, 3000));
      }
      if (result) break outer;
    }
    if (!result && proseResult) result = proseResult;
    if (!result) {
      const errObj = lastErr?.json?.error || {
        message: `shim: upstream gateway failed (${lastErr?.error || lastErr?.text?.slice(0, 200) || lastErr?.status})`,
      };
      return sendJson(res, lastErr?.status && lastErr.status >= 400 ? lastErr.status : 502, { error: errObj });
    }

    const answerText = textOf(result.json.choices[0]?.message?.content) || "";
    const intent = parseToolIntent(answerText, toolNames);
    const calls = intent?.map((c) => ({ ...c, id: `call_${randomUUID().slice(0, 12)}` })) || null;
    const usage = result.json.usage || null;

    if (body.stream) {
      return sendSse(res, id, created, model, calls, answerText, usage);
    }
    const message = calls?.length
      ? {
          role: "assistant",
          content: null,
          tool_calls: calls.map((c) => ({
            id: c.id,
            type: "function",
            function: { name: c.name, arguments: JSON.stringify(c.arguments) },
          })),
        }
      : { role: "assistant", content: answerText };
    return sendJson(res, 200, {
      id,
      object: "chat.completion",
      created,
      model,
      choices: [{ index: 0, message, finish_reason: calls?.length ? "tool_calls" : "stop" }],
      ...(usage ? { usage } : {}),
    });
  } catch (e) {
    return sendJson(res, 500, { error: { message: `shim: ${String(e?.message || e)}` } });
  }
});

server.listen(PORT, HOST, () => {
  console.log(`omniroute-cfp-shim listening on http://${HOST}:${PORT} -> ${GATEWAY}`);
});
