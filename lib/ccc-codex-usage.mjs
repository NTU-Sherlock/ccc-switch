// ccc-codex-usage.mjs
// Read the latest Codex usage data from local session JSONL files.
// Extracted from the ccc-switch package — no external dependencies.

import { existsSync, readFileSync, readdirSync, statSync } from 'node:fs';
import path from 'node:path';

function walkJsonlFiles(root) {
  if (!existsSync(root)) return [];
  const out = [];
  const stack = [root];
  while (stack.length > 0) {
    const dir = stack.pop();
    for (const entry of readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) stack.push(full);
      else if (entry.isFile() && entry.name.endsWith('.jsonl')) out.push(full);
    }
  }
  return out;
}

function numberOrNull(value) {
  const n = Number(value);
  return Number.isFinite(n) ? n : null;
}

function normalizeLimit(limit) {
  if (!limit || typeof limit !== 'object') return null;
  const usedPercent = numberOrNull(
    limit.used_percent ?? limit.usedPercent ?? limit.percent_used ?? limit.percentUsed,
  );
  if (usedPercent === null) return null;
  return {
    used_percent: usedPercent,
    reset_at: limit.reset_at ?? limit.resets_at ?? limit.resetAt ?? limit.resetsAt ?? null,
  };
}

export function parseUsageLine(line, source, fallbackMs = Date.now()) {
  if (!line.trim()) return null;
  let event;
  try { event = JSON.parse(line); } catch { return null; }
  const payload = event.payload && typeof event.payload === 'object' ? event.payload : event;
  if (payload.type !== 'token_count' || !payload.rate_limits) return null;
  const primary = normalizeLimit(payload.rate_limits.primary);
  const secondary = normalizeLimit(payload.rate_limits.secondary);
  if (!primary && !secondary) return null;
  const raw = payload.timestamp ?? payload.created_at ?? event.timestamp ?? event.created_at;
  const observed_at = (typeof raw === 'string' || typeof raw === 'number')
    ? (d => isNaN(d.getTime()) ? new Date(fallbackMs).toISOString() : d.toISOString())(new Date(raw))
    : new Date(fallbackMs).toISOString();
  return { observed_at, source, primary, secondary };
}

export function readLatestUsage(codexHome) {
  const files = [
    ...walkJsonlFiles(path.join(codexHome, 'sessions')),
    ...walkJsonlFiles(path.join(codexHome, 'archived_sessions')),
  ];
  let latest = null;
  let latestMs = -1;
  for (const file of files) {
    let fallbackMs = 0;
    try { fallbackMs = statSync(file).mtimeMs; } catch { fallbackMs = Date.now(); }
    const lines = readFileSync(file, 'utf8').split(/\r?\n/);
    for (const line of lines) {
      const usage = parseUsageLine(line, file, fallbackMs);
      if (!usage) continue;
      const ms = new Date(usage.observed_at).getTime();
      if (ms >= latestMs) { latest = usage; latestMs = ms; }
    }
  }
  return latest;
}
