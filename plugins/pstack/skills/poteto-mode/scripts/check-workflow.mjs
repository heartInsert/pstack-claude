#!/usr/bin/env node
// Validate a repository's .agents/workflow.md (5-slot contract) and fall back
// to legacy check-playbooks.mjs if the repository still uses .agents/playbooks/.

import { existsSync, lstatSync, readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { spawnSync } from "node:child_process";

const ALLOWED_SLOTS = new Set([
  "context",
  "preflight",
  "development",
  "verify",
  "land",
  "reflect",
]);

function normalizeSlotName(heading) {
  return heading
    .toLowerCase()
    .replace(/[^a-z\s-]/g, " ")
    .trim()
    .split(/\s+/)[0] || "";
}

function validateWorkflowFile(workflowPath) {
  const errors = [];
  const stat = lstatSync(workflowPath);
  if (stat.isSymbolicLink() || !stat.isFile()) {
    errors.push(`${workflowPath}: must be a regular file (not a symlink)`);
    return errors;
  }

  const content = readFileSync(workflowPath, "utf8");
  const bytes = Buffer.byteLength(content, "utf8");
  if (bytes === 0) {
    errors.push(`${workflowPath}: file is empty`);
    return errors;
  }
  if (bytes > 24000) {
    errors.push(`${workflowPath}: exceeds 24,000 bytes (${bytes} bytes); keep project workflow concise`);
  }

  const headings = [...content.matchAll(/^##\s+(.+)$/gm)].map((m) => m[1].trim());
  if (headings.length === 0) {
    errors.push(`${workflowPath}: missing level-2 slot headings (expected any of: ## Preflight, ## Development, ## Verify, ## Land, ## Reflect)`);
    return errors;
  }

  const matchedSlots = new Set();
  for (const h of headings) {
    const token = normalizeSlotName(h);
    if (ALLOWED_SLOTS.has(token)) {
      matchedSlots.add(token);
    }
  }

  if (matchedSlots.size === 0) {
    errors.push(`${workflowPath}: no recognized standard slot heading found (use ## Preflight, ## Development, ## Verify, ## Land, or ## Reflect)`);
  }

  return errors;
}

const repoRoot = resolve(process.argv[2] || process.cwd());
const workflowPath = join(repoRoot, ".agents", "workflow.md");
const legacyPlaybooksDir = join(repoRoot, ".agents", "playbooks");

let hadTarget = false;

if (existsSync(workflowPath)) {
  hadTarget = true;
  const errors = validateWorkflowFile(workflowPath);
  if (errors.length > 0) {
    for (const err of errors) console.error(`FAIL: ${err}`);
    process.exit(1);
  }
  console.log(`ok: ${workflowPath} conforms to the standard workflow slot contract`);
}

if (existsSync(legacyPlaybooksDir)) {
  hadTarget = true;
  const scriptDir = dirname(fileURLToPath(import.meta.url));
  const legacyChecker = join(scriptDir, "check-playbooks.mjs");
  if (existsSync(legacyChecker)) {
    const res = spawnSync(process.execPath, [legacyChecker, repoRoot], { stdio: "inherit" });
    if (res.status !== 0) {
      process.exit(res.status ?? 1);
    }
  }
}

if (!hadTarget) {
  console.log(`ok: no .agents/workflow.md or .agents/playbooks/ in ${repoRoot} (Level 0/1 repository)`);
}
