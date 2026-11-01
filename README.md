# claude-statusline

A small status line for [Claude Code](https://docs.claude.com/en/docs/claude-code/statusline)
on Windows, written in PowerShell 7. One line, no dependencies beyond `pwsh` and `git`.

```
Fable 5.1 | my-project | git:main | ctx:42% | 5h:17% (reset 23:05)
```

| Segment | Meaning |
|---|---|
| `Fable 5.1` | Model currently in use |
| `my-project` | Name of the current working directory |
| `git:main` | Current branch (only shown inside a git repo) |
| `ctx:42%` | How much of the context window is used |
| `5h:17% (reset 23:05)` | 5-hour rate-limit usage and when it resets, in local time |

## Install

1. Copy `statusline.ps1` into your Claude config folder, usually `C:\Users\<you>\.claude\`.
2. Add the `statusLine` block to `C:\Users\<you>\.claude\settings.json`
   (see `settings.snippet.json`, adjust the path):

   ```json
   "statusLine": {
     "type": "command",
     "command": "pwsh -NoProfile -File C:/Users/<you>/.claude/statusline.ps1"
   }
   ```

3. Restart Claude Code. The status line appears below the input box.

Requires PowerShell 7 (`pwsh`). Windows PowerShell 5.1 will not work because of
`ConvertFrom-Json` differences and `[DateTimeOffset]::FromUnixTimeSeconds`.

## Options

* `CLAUDE_STATUSLINE_TZ` — time zone for the reset time, e.g. `Europe/Berlin`
  or `W. Europe Standard Time`. Default is the machine's local time zone.

## Test without Claude Code

```powershell
'{"model":{"display_name":"Test"},"cwd":"C:\Users\you","context_window":{"used_percentage":12.4},"rate_limits":{"five_hour":{"used_percentage":30,"resets_at":1762030800}}}' | pwsh -NoProfile -File .\statusline.ps1
```

## License

MIT
