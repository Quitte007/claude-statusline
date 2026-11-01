# Claude Code status line (Windows / PowerShell 7)
#
# Shows:  <model> | <folder> | git:<branch> | ctx:<used %> | 5h:<used %> (reset HH:mm)
#
# Claude Code pipes a JSON document with session data to stdin and prints
# whatever this script writes to stdout as the status line.
# Reference: https://docs.claude.com/en/docs/claude-code/statusline

$ErrorActionPreference = 'SilentlyContinue'

$inputJson = [Console]::In.ReadToEnd()
$data = $inputJson | ConvertFrom-Json

# --- model -----------------------------------------------------------------
$model = $data.model.display_name
if (-not $model) { $model = "Claude" }

# --- working directory -----------------------------------------------------
$cwd = $data.workspace.current_dir
if (-not $cwd) { $cwd = $data.cwd }

$dirName = Split-Path -Path $cwd -Leaf
if (-not $dirName) { $dirName = $cwd }

# --- git branch (only if cwd is inside a repo) ------------------------------
$branch = $null
if ($cwd -and (Test-Path -LiteralPath $cwd)) {
    Push-Location -LiteralPath $cwd
    $isRepo = git --no-optional-locks rev-parse --is-inside-work-tree 2>$null
    if ($isRepo -eq "true") {
        $branch = git --no-optional-locks branch --show-current 2>$null
    }
    Pop-Location
}

$parts = New-Object System.Collections.Generic.List[string]
$parts.Add($model)
$parts.Add($dirName)

if ($branch) {
    $parts.Add("git:$branch")
}

# --- context window usage --------------------------------------------------
$usedPct = $data.context_window.used_percentage
if ($null -ne $usedPct) {
    $rounded = [math]::Round([double]$usedPct)
    $parts.Add("ctx:$rounded%")
}

# --- 5-hour rate limit + reset time in local time --------------------------
$fiveHourPct = $data.rate_limits.five_hour.used_percentage
$fiveHourResetsAt = $data.rate_limits.five_hour.resets_at
if (($null -ne $fiveHourPct) -and ($null -ne $fiveHourResetsAt)) {
    # Default: the machine's local time zone. Set $env:CLAUDE_STATUSLINE_TZ
    # (IANA or Windows id, e.g. "Europe/Berlin") to override.
    $tz = $null
    if ($env:CLAUDE_STATUSLINE_TZ) {
        try { $tz = [System.TimeZoneInfo]::FindSystemTimeZoneById($env:CLAUDE_STATUSLINE_TZ) } catch {}
    }
    if (-not $tz) { $tz = [System.TimeZoneInfo]::Local }

    $resetUtc = [DateTimeOffset]::FromUnixTimeSeconds([long]$fiveHourResetsAt).UtcDateTime
    $resetLocal = [System.TimeZoneInfo]::ConvertTimeFromUtc($resetUtc, $tz)
    $fiveHourRounded = [math]::Round([double]$fiveHourPct)
    $parts.Add("5h:$fiveHourRounded% (reset $($resetLocal.ToString('HH:mm')))")
}

Write-Output ($parts -join " | ")
