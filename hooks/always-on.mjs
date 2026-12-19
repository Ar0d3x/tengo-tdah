// SessionStart hook: injects the full i-have-adhd ruleset when the user has
// opted in by creating a .i-have-adhd-always flag, or the Spanish tengo-tdah
// ruleset when the flag is .tengo-tdah-always (the Spanish flag wins when both
// exist). Claude Code and Codex
// look in $CLAUDE_CONFIG_DIR (default ~/.claude); Copilot sessions (VS Code,
// Copilot CLI) pass I_HAVE_ADHD_CLIENT=copilot and look in $COPILOT_HOME
// (default ~/.copilot). When CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1 strips
// CLAUDE_CONFIG_DIR in Claude Code, fall back to the parent directory of
// /plugins/cache/ before ~/.claude. Never blocks session start: any failure
// exits 0.
//
// Runs under Node so it works on macOS, Linux, and Windows. The shared
// launcher of each harness starts this module from the plugin-root
// environment rather than relying on platform-specific shell expansion for
// the script path. Native sh and PowerShell implementations remain available
// as fallbacks.

import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

function resolveFlagPath(scriptDir, flagName) {
  if (process.env.I_HAVE_ADHD_CLIENT === "copilot") {
    const copilotDir =
      process.env.COPILOT_HOME || path.join(os.homedir(), ".copilot");
    return path.join(copilotDir, flagName);
  }

  if (process.env.CLAUDE_CONFIG_DIR) {
    return path.join(process.env.CLAUDE_CONFIG_DIR, flagName);
  }

  const isCodexOnly =
    Boolean(process.env.PLUGIN_ROOT) && !process.env.CLAUDE_PLUGIN_ROOT;
  if (!isCodexOnly) {
    const marker = `${path.sep}plugins${path.sep}cache${path.sep}`;
    const index = scriptDir.indexOf(marker);
    if (index > 0) {
      const cacheFlag = path.join(scriptDir.slice(0, index), flagName);
      if (fs.existsSync(cacheFlag)) return cacheFlag;
    }
  }

  return path.join(os.homedir(), ".claude", flagName);
}

// Checked in order: the first flag that exists picks the ruleset.
const MODES = [
  {
    flag: ".tengo-tdah-always",
    skill: "tengo-tdah",
    banner: (flagPath) =>
      "MODO TDAH ACTIVO (siempre encendido). Las reglas de abajo aplican a todas las respuestas. " +
      '"modo normal" lo apaga en esta sesión; ' +
      `borra ${flagPath} para apagar el modo siempre encendido de forma definitiva.`,
  },
  {
    flag: ".i-have-adhd-always",
    skill: "i-have-adhd",
    banner: (flagPath) =>
      "ADHD MODE ACTIVE (always-on). The ruleset below applies to every response. " +
      '"stop adhd mode" turns it off for this session; ' +
      `delete ${flagPath} to turn always-on off for good.`,
  },
];

try {
  // Resolve SKILL.md relative to this script's own location, not a trusted env var.
  const scriptDir = path.dirname(fileURLToPath(import.meta.url));
  let mode;
  let flagPath;
  for (const candidate of MODES) {
    const candidatePath = resolveFlagPath(scriptDir, candidate.flag);
    if (fs.existsSync(candidatePath)) {
      mode = candidate;
      flagPath = candidatePath;
      break;
    }
  }

  // Only fire when the user has opted in.
  if (!mode) process.exit(0);

  const skillPath = path.join(scriptDir, "..", "skills", mode.skill, "SKILL.md");
  if (!fs.existsSync(skillPath)) process.exit(0);

  // Strip a leading YAML frontmatter block (--- ... --- at the very top of file).
  const body = fs
    .readFileSync(skillPath, "utf8")
    .replace(
      /^---[^\S\r\n]*\r?\n[\s\S]*?\r?\n---[^\S\r\n]*(?:\r?\n|$)/,
      "",
    )
    .replace(/(?:\r?\n)+$/, "");

  const text = `${mode.banner(flagPath)}\n\n${body}\n`;

  // Copilot only consumes a JSON object with additionalContext from a
  // sessionStart hook and ignores plain stdout; Claude Code and Codex take the
  // plain text as context.
  process.stdout.write(
    process.env.I_HAVE_ADHD_CLIENT === "copilot"
      ? `${JSON.stringify({ additionalContext: text })}\n`
      : text,
  );
} catch {
  // Never block session start.
  process.exit(0);
}
