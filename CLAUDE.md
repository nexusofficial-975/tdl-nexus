# CLAUDE.md — TDL NEXUS

Guidance for AI agents working in this repository.

## What this is

A single Bash script (`tdl`, ~3k lines) plus a companion userscript
(`tdl-linksite.user.js`). There is no build step, no package manager and no test
suite. `setup.sh` copies the two files into `~/.local/bin`.

## Key files

| File | Role |
|---|---|
| `tdl` | Entire CLI: argument parsing, routing, download engines, post-processing |
| `tdl-linksite.user.js` | Browser sender for `tdl --receive` |
| `setup.sh` | Install into `~/.local/bin` (override with `TDL_INSTALL_DIR`) |
| `.env.example` | Supported environment variables (placeholders only) |
| `README.md` | User documentation |

## Commands

```bash
bash -n tdl                              # syntax check (always run after edits)
tdl --help                               # built-in flag reference
TDL_BASE=/tmp/tdl-test ./tdl -y <url>     # isolated test download
TDL_DRYRUN=1 ./tdl --play <url>           # playback dry-run
```

## Architecture

- Global state: `MODE`, `URL`, `QUALITY`, `DIR`, `TDL_BASE`, `NO_ASK`, flags.
- Flow: parse args → interactive menu (if no URL) → `migrate_single_bulk` →
  `resolve_dir` → route.
- Route order in the file's tail: `file`, `page`, linksite bulk, generic bulk,
  `receive`, `linksite`, `list`, `-f`, `hive`, `play`, `listen`, `insta`, `audio`,
  `video`, then `auto`.
- Network failures go through `retry_download`; resume is built into each engine.
- Scrapers are embedded Python heredocs (page files, stream candidates,
  obfuscated-player XOR decode, parallel HLS segments).

## Rules for edits

1. Keep curl as the only hard dependency; guard everything else with `command -v`.
2. Keep output quiet by default; verbose lines only when `VERBOSE=1`.
3. Reuse UI helpers (`ui_ok`, `ui_warn`, `ui_err`, `ui_kv`, `short_url`).
4. Never hardcode keys, cookies, home paths or personal identifiers.
5. Update `README.md` and `.env.example` when behaviour or env vars change.
6. Run `bash -n tdl` and one isolated download before declaring done.

## Safety

Do not commit `.env`, `*.key`, `*.pem`, download libraries, or the generated
`FORK_REPORT.md` / `SANITIZATION_REPORT.md`.
