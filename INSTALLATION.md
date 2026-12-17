# Installation

## One line (recommended)

```bash
curl -fsSL https://raw.githubusercontent.com/nexusofficial-975/tdl-nexus/main/setup.sh | bash
```

This installs `tdl` and `tdl-linksite.user.js` into `~/.local/bin` and prints a
PATH hint if needed. To also install the optional tools (asks first):

```bash
curl -fsSL https://raw.githubusercontent.com/nexusofficial-975/tdl-nexus/main/setup.sh | bash -s -- --with-deps
```

> The one-liner fetches files from GitHub, so it works once the repository is
> public. Before publication, use the clone method below.

## Clone and install locally

```bash
git clone https://github.com/nexusofficial-975/tdl-nexus.git
cd tdl-nexus
./setup.sh
```

Options:

```bash
./setup.sh --dir ~/bin          # custom install directory
./setup.sh --with-deps          # install optional tools too
./setup.sh --no-gemini          # skip the Gemini key question
./setup.sh --gemini-key KEY     # store a key non-interactively (see note below)
./setup.sh --help
```

### Gemini key (optional)

On a terminal install, setup asks: **"Enable Gemini lyrics/translation? [y/N]"**.
If you say yes, the key is read with hidden input and saved to
`~/.config/tdl/gemini.key` with `chmod 600`. Nothing is printed or stored in the
repo. If you decline, everything else still works — only `--lyrics` and
`--translate` are disabled until you add a key later:

```bash
mkdir -p ~/.config/tdl
printf '%s' 'YOUR_KEY' > ~/.config/tdl/gemini.key
chmod 600 ~/.config/tdl/gemini.key
```

For piped/non-interactive installs, set `GEMINI_API_KEY` in the environment (it
is offered/saved automatically) or pass `--gemini-key KEY`. Prefer those over
typing a key directly into shell history. `--no-gemini` skips the prompt cleanly.

## Manual install

```bash
install -m 0755 tdl ~/.local/bin/tdl
install -m 0644 tdl-linksite.user.js ~/.local/bin/tdl-linksite.user.js
```

Add `~/.local/bin` to `PATH` if it isn't already:

```bash
# ~/.bashrc or ~/.zshrc
export PATH="$HOME/.local/bin:$PATH"
```

Open a new terminal (or `source ~/.bashrc`), then verify:

```bash
tdl --version     # tdl NEXUS v3.0.0
tdl --help
TDL_DRYRUN=1 tdl --play https://www.youtube.com/watch?v=<public-id>
```

## Choose where downloads go

By default TDL builds a library at `~/TDL`:

```
~/TDL/YouTube/{single,bulk/<playlist>}/
~/TDL/Instagram/{single,bulk/<playlist>}/
~/TDL/Files/
~/TDL/Videos Through Link/{Anime/<name>/season <n>,Normal videos}/
```

Override it:

```bash
tdl --here URL              # save in the current folder
export TDL_BASE=/media/dl   # different library root
export TDL_BASE=""          # disable library, always use current folder
tdl --dir /exact/path --linksite URL
```

## Optional: browser bridge

1. Run `tdl --receive` in a terminal (listens on `127.0.0.1:12345`).
2. Install `~/.local/bin/tdl-linksite.user.js` in Tampermonkey/Violentmonkey.
3. On a supported stream page, click a download button, pick a folder in Chrome's
   File System Access dialog, and the terminal starts the download.

Change the port with `TDL_RECEIVE_PORT=12346 tdl --receive`. The userscript has a
matching `TDL_PORT` constant near the top.

## Updating

TDL checks for a newer GitHub release at most once per day on interactive runs and
asks before installing. Answering `y` downloads the release tarball, verifies its
SHA-256 against the published `SHA256SUMS`, replaces `tdl` and the userscript
atomically, and re-runs your original command. Declining suppresses the prompt for
a day; `-y`/non-tty runs skip the check entirely.

```bash
tdl --self-update        # force a check + install now
tdl --no-update-check <url>   # skip the check for this run
tdl --update             # refresh yt-dlp (different thing)
```

Set `TDL_UPDATE_API`, `TDL_UPDATE_BASE` or `TDL_NO_UPDATE_CHECK=1` to change or
disable the check. Update state is cached in `~/.cache/tdl/latest-version`; delete
that file to force a fresh check.

## Uninstall

```bash
rm -f ~/.local/bin/tdl ~/.local/bin/tdl-linksite.user.js
```

Your downloads under `~/TDL` and optional keys under `~/.config/tdl` are left
untouched — delete them separately if you want.

## Troubleshooting setup

| Problem | Fix |
|---|---|
| `tdl: command not found` | Add `~/.local/bin` to `PATH` and open a new shell |
| `curl is required` | `sudo apt install curl` |
| Remote installer cannot fetch | Repo not public yet, or proxy/DNS; use clone + `./setup.sh` |
| Playback does nothing | Install `mpv` (or `vlc` / `ffplay`) |
| Downloads fail on YouTube | `tdl --update`; see [DEPENDENCIES.md](DEPENDENCIES.md) |
