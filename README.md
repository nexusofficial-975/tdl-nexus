<div align="center">

# TDL NEXUS

### One Bash script. Every download.

**Terminal Downloader · NEXUS Edition — v3.0.0**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Shell: Bash](https://img.shields.io/badge/Shell-Bash-4eaa25.svg)](tdl)
[![Version](https://img.shields.io/badge/version-3.0.0-blue.svg)](CHANGELOG.md)

</div>

TDL NEXUS turns a pasted link into an organised file — video, MP3, subtitles,
lyrics, a whole anime season, or every ZIP on a webpage. It is a single Bash
script that needs only **curl** to start, detects every other tool at runtime,
and quietly builds a dated library under `~/TDL`.

```bash
cd anywhere
tdl https://www.youtube.com/watch?v=<id>     # asks quality, saves into ~/TDL/YouTube/single/
tdl -a https://soundcloud.com/artist/track   # audio -> mp3
tdl --linksite https://example-anime.se/watch/<id>
tdl --receive                                # browser -> terminal bridge
```

---

## Why TDL?

| | |
|---|---|
| **One file** | ~3,000 lines of Bash. No build, no runtime, no package manager. |
| **Works everywhere** | curl is the only hard requirement; yt-dlp, ffmpeg, aria2c, Whisper, Gemini and players are optional and auto-detected. |
| **Resumes everything** | aria2c `-c`, curl `-C -`, yt-dlp continuation, and a persistent HLS segment cache. Network errors auto-retry. |
| **Organised by default** | `YYYY-MM-DD <title> [id]/` folders sort newest-first; anime episodes become `ep1.mp4`, `ep2.mp4`, … |
| **More than a downloader** | Captions, local Whisper transcription, subtitles burned into the mp4, Gemini lyrics/translation, and inline playback. |

## Features

- **Sites**: YouTube (watch/Shorts/music), Instagram, TikTok, X/Twitter, Facebook,
  Reddit, Vimeo, SoundCloud, Mixcloud, Bandcamp and everything else yt-dlp supports.
- **Instagram**: reels, posts, carousels and stories; original-quality images; an
  InstaHive/`instaloader` login path for private posts.
- **Direct files**: audio, video, images, PDFs, archives, ebooks, ISOs — with resume.
- **Page scraping**: give a *page* URL, then pick file links by number, range or `all`.
- **Stream/anime pages**: find embedded m3u8/mp4/iframe streams, decrypt JS-obfuscated
  players (`window.__P`, key `otaku-embed-v1`), download HLS in parallel and remux
  to mp4.
- **Bulk & continuity**: many links at once, dub/sub filters, season folders, resume
  from the highest existing episode, and serial episode numbering.
- **Audio & subtitles**: separate MP3 with bitrate and dubbed-track selection;
  SRT/VTT/TXT/JSON captions; ffmpeg subtitle embedding; local Whisper fallback.
- **Gemini extras**: `--lyrics` writes `Stem.lyrics.txt`; `--translate` writes
  `Stem.<iso>.srt` (key from env or `~/.config/tdl/gemini.key`).
- **Playback**: `--play` / `--listen` stream with mpv/vlc/ffplay; "play here?" after
  a download.
- **Browser bridge**: `tdl --receive` plus a userscript sends stream links from your
  browser to the terminal over localhost.

## Screenshots

Real, unretouched terminal output (transcripts in `docs/screenshots/*.txt`):

**Interactive menu**

![tdl interactive menu](docs/screenshots/02-menu.png)

**A live download**

![tdl live download](docs/screenshots/03-download.png)

**Built-in help**

<details>
<summary>Click to expand the full <code>tdl --help</code> screenshot</summary>

![tdl help](docs/screenshots/01-help.png)

</details>

## Demo video

The Gemini-powered NEXUS Short (42 s, vertical):

<video src="docs/demo/tdl-nexus-demo.mp4" controls width="360"></video>

[Download the demo (40 MB)](docs/demo/tdl-nexus-demo.mp4) · [details and shot list](docs/demo/README.md)

## Installation

One line:

```bash
curl -fsSL https://raw.githubusercontent.com/nexusofficial-975/tdl-nexus/main/setup.sh | bash
```

Add `--with-deps` to install the optional tools too, or clone and run `./setup.sh`.
Setup also offers to save a Gemini API key (hidden input, `chmod 600`); if you
decline, only `--lyrics`/`--translate` stay disabled. Full details, custom paths
and uninstall steps are in **[INSTALLATION.md](INSTALLATION.md)**. What needs what
is in **[DEPENDENCIES.md](DEPENDENCIES.md)**.

### Staying updated

On interactive runs TDL checks GitHub **once a day** for a newer release. When one
exists it asks `update now? [y/N]`; answering `y` downloads the latest
`tdl-nexus-vX.Y.Z.tar.gz`, verifies it against `SHA256SUMS`, atomically replaces
`tdl` and the userscript, and re-runs your original command. Offline, before the
first release, with `-y`, or on a non-tty run, the check is silent. Force it with
`tdl --self-update`, or suppress it for one run with `tdl --no-update-check`.
(`tdl --update` still refreshes yt-dlp.)

```bash
tdl --version    # tdl NEXUS v3.0.0
tdl --help
```

## Quick start

```bash
tdl                                        # interactive menu
tdl -y <url>                               # no questions, best quality
tdl -q 720 <url>                           # cap video at 720p
tdl -a -q 192k <url>                       # mp3 at 192 kbps
tdl -i https://www.instagram.com/reel/<id>/
tdl --page https://example.com/downloads/  # pick from files found on page
tdl --linksite https://example.com/watch/<id>
tdl --transcript --embed-subs <url>        # captions inside the mp4
tdl --lyrics hindi <url>                   # Gemini lyrics (needs key)
tdl --play <url>                           # stream, save nothing
```

Run `tdl --help` for the full flag list: modes (`-a`, `-i`, `-p`, `--linksite`,
`--hive`, `--play`, `--listen`, `-l`, `--receive`), quality (`-q`, `-f`, `-y`),
selection (`--all`, `--ext`, `--dir`, `--here`, `--bulk`), auth (cookies), audio
tracks, transcripts, Whisper, Gemini and verbose logs.

## How it works

1. **Parse** flags/URL or run the interactive menu.
2. **Resolve** the destination from mode, URL type and `--dir`/`--here`.
3. **Route** to direct download, page scrape, linksite scrape, receive server,
   bulk loop, playback, format listing, InstaHive or yt-dlp extraction.
4. **Download** via yt-dlp / aria2c / curl / ffmpeg-HLS / instaloader, wrapped in
   a retry helper that recognises network failures and resumes partial files.
5. **Post-process** with optional MP3 copy, captions or Whisper, subtitle muxing,
   Gemini, bundling into a dated folder, and a playback offer.

## Output layout

```
~/TDL/
├── YouTube/{single,bulk/<playlist>}/
├── Instagram/{single,bulk/<playlist>}/
├── Files/
└── Videos Through Link/{Anime/<name>/season <n>,Normal videos}/
```

One-off videos land in dated folders `YYYY-MM-DD <title> [<id>]/`; anime episodes
are `ep1.mp4`, `ep2.mp4`, … with optional `epN-subs.vtt`. Override with `TDL_BASE`,
`--dir` or `--here`.

## Environment

`TDL_BASE`, `TDL_RECEIVE_PORT`, `GEMINI_API_KEY`, `INSTAHIVE_USER`,
`INSTAHIVE_PASSWORD`, `NO_COLOR`, `TDL_OFFER_PLAY`, `TDL_DRYRUN`.
All are documented with placeholders in `.env.example`.

## Browser bridge

Run `tdl --receive` (default `127.0.0.1:12345`), install
`tdl-linksite.user.js` in a userscript manager, click a supported download
button, pick a folder, and the terminal starts the job:

```json
{"url":"...","dir":"...","anime":true,"dub":true,"season":"1","embed":true}
```

## Documentation

- **Website:** https://nexusofficial-975.github.io/tdl-nexus/ — install guide, FAQ and demo
- [INSTALLATION.md](INSTALLATION.md) — setup, overrides, uninstall, troubleshooting
- [DEPENDENCIES.md](DEPENDENCIES.md) — required vs optional tools
- [CHANGELOG.md](CHANGELOG.md) — version history
- [RELEASES.md](RELEASES.md) — versioning, tested artifacts, release checklist
- [CONTRIBUTING.md](CONTRIBUTING.md) — how to help
- [CLAUDE.md](CLAUDE.md) — architecture notes for AI agents

## License

MIT — see [LICENSE](LICENSE). Copyright (c) 2026 NEXUS.
