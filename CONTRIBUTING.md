# Contributing to TDL NEXUS

Thanks for helping improve TDL. This is a single-file Bash tool, so changes should
stay small, readable and backwards compatible.

## Ground rules

- **Never commit secrets** — API keys, cookies, Instagram sessions, `.env` files,
  real download links to private content, or downloaded media.
- **Never commit the download library** (`~/TDL`). It is user data, not source.
- Keep `tdl` POSIX-ish Bash (`#!/bin/bash`) and guard new tools with
  `command -v` so the script still runs with only curl installed.
- Preserve the quiet-by-default output; new chatter belongs behind `-V`.

## Reporting bugs

Use the bug report template. Include:

- `tdl --version` output (`head -1 ~/.local/bin/tdl`) and `yt-dlp --version`
- the exact command and URL (redact private links)
- output with `-V`
- your OS and shell

## Development loop

```bash
git clone https://github.com/nexusofficial-975/tdl-nexus.git
cd tdl-nexus
bash -n tdl                       # syntax check
chmod +x tdl

# Safe dry-run for playback paths — prints commands instead of launching a player
TDL_DRYRUN=1 ./tdl --play <public-url>

# Test a download into a throwaway folder
TDL_BASE=/tmp/tdl-test ./tdl -y <public-url>
```

No test framework is bundled yet; acceptance is "does the documented command
produce the documented file". If you add one, keep it dependency-free.

## Pull requests

1. Fork and branch from `main`.
2. Make one focused change; update `README.md` when behaviour changes.
3. Run `bash -n tdl` and at least one real download into a temporary `TDL_BASE`.
4. Describe what you tested in the PR.

## Code style

- Two-space indentation in Bash; functions named `lower_case`.
- Reuse `ui_ok` / `ui_warn` / `ui_err` for all user-facing status.
- Wrap network calls in `retry_download "label" -- command …`.
- Document new environment variables in `.env.example` and the README.
