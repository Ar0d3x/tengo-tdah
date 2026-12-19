#!/usr/bin/env sh
# SessionStart hook: injects the full i-have-adhd ruleset when the user has
# opted in by creating $CLAUDE_CONFIG_DIR/.i-have-adhd-always (default ~/.claude),
# or the Spanish tengo-tdah ruleset when the flag is .tengo-tdah-always (the
# Spanish flag wins when both exist).
# When CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1 strips CLAUDE_CONFIG_DIR, checks the
# parent of /plugins/cache/ before falling back to ~/.claude.
# Never blocks session start: any failure exits 0.
#
# POSIX fallback for environments where the default Node hook cannot run. It
# works with sh on macOS/Linux and Git Bash on Windows without a Node install.

# Resolve the script directory cleanly so SKILL.md and cache-parent lookup work
# even if $0 is a relative path.
script_dir=$(cd -- "$(dirname -- "$0")" 2>/dev/null && pwd) || exit 0

# Prints the path where the flag named $1 is looked up.
resolve_flag() {
  if [ -n "$CLAUDE_CONFIG_DIR" ]; then
    printf '%s\n' "$CLAUDE_CONFIG_DIR/$1"
    return
  fi
  if [ -z "$PLUGIN_ROOT" ] || [ -n "$CLAUDE_PLUGIN_ROOT" ]; then
    case "$script_dir" in
      */plugins/cache/*)
        cache_root="${script_dir%%/plugins/cache/*}"
        if [ -n "$cache_root" ] && [ -f "$cache_root/$1" ]; then
          printf '%s\n' "$cache_root/$1"
          return
        fi
        ;;
    esac
  fi
  printf '%s\n' "$HOME/.claude/$1"
}

# Checked in order: the first flag that exists picks the ruleset.
mode=""
flag_path=$(resolve_flag ".tengo-tdah-always")
if [ -f "$flag_path" ]; then
  mode="tengo-tdah"
else
  flag_path=$(resolve_flag ".i-have-adhd-always")
  [ -f "$flag_path" ] && mode="i-have-adhd"
fi

# Only fire when the user has opted in.
[ -n "$mode" ] || exit 0

skill_path="$script_dir/../skills/$mode/SKILL.md"
[ -f "$skill_path" ] || exit 0

# Strip a leading YAML frontmatter block (--- ... --- at the very top of file).
# An unterminated fence is not frontmatter, so the whole file is kept unless the
# closing delimiter exists (two passes; matches the Node and PowerShell hooks).
body=$(awk '
  NR == FNR {
    if (NR == 1 && $0 ~ /^---[[:space:]]*$/) { in_fm = 1; next }
    if (in_fm && $0 ~ /^---[[:space:]]*$/)   { in_fm = 0; closed = 1 }
    next
  }
  FNR == 1 { strip = closed }
  strip && FNR == 1 && $0 ~ /^---[[:space:]]*$/ { skipping = 1; next }
  skipping && $0 ~ /^---[[:space:]]*$/          { skipping = 0; next }
  !skipping { print }
' "$skill_path" "$skill_path") || exit 0

if [ "$mode" = "tengo-tdah" ]; then
  printf 'MODO TDAH ACTIVO (siempre encendido). Las reglas de abajo aplican a todas las respuestas. "modo normal" lo apaga en esta sesión; borra %s para apagar el modo siempre encendido de forma definitiva.\n\n%s\n' \
    "$flag_path" "$body"
else
  printf 'ADHD MODE ACTIVE (always-on). The ruleset below applies to every response. "stop adhd mode" turns it off for this session; delete %s to turn always-on off for good.\n\n%s\n' \
    "$flag_path" "$body"
fi
