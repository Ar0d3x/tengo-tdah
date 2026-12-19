# SessionStart hook fallback for Windows PowerShell. Injects the full
# i-have-adhd ruleset when the user has opted in by creating
# $CLAUDE_CONFIG_DIR/.i-have-adhd-always (default ~/.claude), or the Spanish
# tengo-tdah ruleset when the flag is .tengo-tdah-always (the Spanish flag wins
# when both exist). This file stays ASCII-only: Windows PowerShell 5.1 reads a
# BOM-less script in the ANSI code page, so accented text is built from [char].
# When CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1 strips CLAUDE_CONFIG_DIR, checks the
# parent of \plugins\cache\ before falling back to ~/.claude.
# Never blocks session start: any failure exits 0.

function Resolve-FlagPath([string]$scriptDir, [string]$flagName) {
  if ($env:CLAUDE_CONFIG_DIR) {
    return Join-Path $env:CLAUDE_CONFIG_DIR $flagName
  }
  if (-not $env:PLUGIN_ROOT -or $env:CLAUDE_PLUGIN_ROOT) {
    $sep = [System.IO.Path]::DirectorySeparatorChar
    $marker = "${sep}plugins${sep}cache${sep}"
    $index = $scriptDir.IndexOf($marker, [System.StringComparison]::OrdinalIgnoreCase)
    if ($index -gt 0) {
      $cacheFlag = Join-Path $scriptDir.Substring(0, $index) $flagName
      if (Test-Path -LiteralPath $cacheFlag -PathType Leaf) {
        return $cacheFlag
      }
    }
  }
  return Join-Path (Join-Path ([Environment]::GetFolderPath("UserProfile")) ".claude") $flagName
}

try {
  $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

  # Checked in order: the first flag that exists picks the ruleset.
  $mode = $null
  $flagPath = Resolve-FlagPath $scriptDir ".tengo-tdah-always"
  if (Test-Path -LiteralPath $flagPath -PathType Leaf) {
    $mode = "tengo-tdah"
  } else {
    $flagPath = Resolve-FlagPath $scriptDir ".i-have-adhd-always"
    if (Test-Path -LiteralPath $flagPath -PathType Leaf) {
      $mode = "i-have-adhd"
    }
  }

  if (-not $mode) {
    exit 0
  }

  $skillPath = Join-Path $scriptDir "../skills/$mode/SKILL.md"
  if (-not (Test-Path -LiteralPath $skillPath -PathType Leaf)) {
    exit 0
  }

  $lines = [System.IO.File]::ReadAllLines($skillPath)
  $bodyStart = 0

  if ($lines.Length -gt 0 -and $lines[0] -match '^---\s*$') {
    # Only treat the block as frontmatter when the closing delimiter exists;
    # an unterminated fence is not frontmatter, so keep the whole file.
    for ($i = 1; $i -lt $lines.Length; $i++) {
      if ($lines[$i] -match '^---\s*$') {
        $bodyStart = $i + 1
        break
      }
    }
  }

  $body = if ($bodyStart -lt $lines.Length) {
    [string]::Join([Environment]::NewLine, $lines[$bodyStart..($lines.Length - 1)])
  } else {
    ""
  }

  if ($mode -eq "tengo-tdah") {
    $o = [string][char]0x00F3
    $banner = 'MODO TDAH ACTIVO (siempre encendido). Las reglas de abajo aplican a todas las respuestas. ' +
      '"modo normal" lo apaga en esta sesi' + $o + 'n; borra '
    $text = $banner + $flagPath + " para apagar el modo siempre encendido de forma definitiva.`n`n" + $body + "`n"
  } else {
    $banner = 'ADHD MODE ACTIVE (always-on). The ruleset below applies to every response. ' +
      '"stop adhd mode" turns it off for this session; delete '
    $text = $banner + $flagPath + " to turn always-on off for good.`n`n" + $body + "`n"
  }

  # Write UTF-8 bytes straight to stdout. [Console]::Out encodes through the
  # console code page -- IBM437 on a default en-US Windows PowerShell -- which
  # replaces every non-ASCII character in the ruleset with "?" before the
  # agent sees it. The Node and sh hooks both emit UTF-8.
  $bytes = (New-Object System.Text.UTF8Encoding $false).GetBytes($text)
  $stdout = [Console]::OpenStandardOutput()
  $stdout.Write($bytes, 0, $bytes.Length)
  $stdout.Flush()
} catch {
  # Never block session start.
  exit 0
}
