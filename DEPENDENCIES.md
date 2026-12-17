# Dependencies

TDL NEXUS is designed to run with as little as **curl** installed. Every other
tool is detected at runtime with `command -v`; missing tools only disable the
feature that needs them.

## Required

| Tool | Why | Install |
|---|---|---|
| `curl` | Fetching pages/playlists, direct downloads, Gemini API calls, remote installer | `sudo apt install curl` / `brew install curl` |

Without curl, TDL cannot start a download. `wget` is only used as a last-resort
fallback inside `direct_download`, so it does not replace curl.

## Optional tools

| Tool | Unlocks | Without it |
|---|---|---|
| `yt-dlp` | YouTube, Instagram, TikTok, X, SoundCloud and all other sites; captions; `-l` / `-f` | Only direct file URLs work (`--file`) |
| `ffmpeg` | m3u8→mp4, HLS remux, audio extraction/conversion, subtitle convert & embed | HLS streams fail; audio saves raw; `.srt` conversion falls back to `.vtt` |
| `ffprobe` | Verifies subtitles were actually muxed into the mp4 | `verify_embed` skips its check |
| `aria2c` | 16-connection resumable direct downloads | Falls back to `curl -C -`, then `wget -c` |
| `python3` | Built-in page/linksite scrapers, HLS segment downloader, Gemini JSON, InstaHive | Scraping, AI extras and `--hive` unavailable |
| `node` / `deno` | YouTube JS challenge (`--js-runtimes`) | Some YouTube formats may be unavailable |
| `mpv` / `vlc` / `ffplay` | `--play`, `--listen`, "play here?" after a download | Playback features disabled |
| `faster-whisper` (Python) or CLI `whisper` | Local transcription when platform captions are missing | `--transcript` only saves existing captions |
| `instaloader` (Python) | `--hive` path for private/login-walled Instagram | `--hive` prints an install hint |
| `gallery-dl` | Extra fallback when Instagram extraction fails | Skipped silently |
| `w3m` | `tdl browse` | Prints an install hint |

## Install everything (Debian/Ubuntu)

```bash
sudo apt update
sudo apt install -y curl yt-dlp ffmpeg aria2 python3 mpv w3m
pip3 install --break-system-packages instaloader faster-whisper
```

Or let the installer do it:

```bash
curl -fsSL https://raw.githubusercontent.com/nexusofficial-975/tdl-nexus/main/setup.sh | bash -s -- --with-deps
```

## Keep yt-dlp current

Sites change their players often. Update yt-dlp regularly:

```bash
tdl --update
```

## Python extras

- `faster-whisper` downloads a ~250 MB model on first use (default: `small`).
  On a small machine try `--whisper-model tiny` or `base`.
- `instaloader` sessions are stored in `~/.config/instahive/`, never in the repo.

## Gemini key (optional)

`--lyrics` and `--translate` need a Gemini API key:

`./setup.sh` now asks for this on a terminal install and saves it with
`chmod 600`; declining leaves all non-Gemini features working. You can also do it
manually:

```bash
mkdir -p ~/.config/tdl
printf '%s\n' 'YOUR_KEY' > ~/.config/tdl/gemini.key
chmod 600 ~/.config/tdl/gemini.key
```

Or export `GEMINI_API_KEY` (the installer will offer to save it). The script uses
`gemini-2.5-flash`, uploads media via the Files API, and deletes it afterwards.
No key is ever written into this repo.
