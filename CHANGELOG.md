# Changelog

All notable changes to TDL NEXUS are documented here. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [3.0.0] - 2026-12-17

First public release. Everything below shipped together as the "NEXUS Edition"
single-script tool.

### Added

- **Modes**: auto, video, audio, Instagram, InstaHive, page scrape, linksite/anime
  scrape, bulk, list/format-code, file, play/listen and the localhost receiver.
- **Site support** via yt-dlp: YouTube (Shorts/music), Instagram, TikTok, X,
  Facebook, Reddit, SoundCloud, Vimeo and other extractors.
- **Direct downloads** with aria2c/curl/wget, resume (`-c` / `-C -`) and automatic
  network retry with up to 3 non-interactive attempts.
- **Page scraping** of file links with extension filters and number/range/`all`
  selection.
- **Stream/anime scraping**: embedded m3u8/mp4/iframe discovery, decryption of
  `window.__P` / `otaku-embed-v1` obfuscated players, parallel HLS segment
  download with a resumable cache, ffmpeg remux, and `epN.mp4` numbering.
- **Anime continuity**: dub/sub filtering, season folders, resume from the
  highest existing episode, serial bulk numbering, separate or embedded subtitles.
- **Audio extras**: separate MP3 copy with bitrate selection and dubbed-track pinning.
- **Captions**: SRT/VTT/TXT/JSON fetch, language mapping (`en`, `hi`, `hinglish`,
  `all`, custom codes), embedding into mp4 with ffmpeg, ffprobe verification, and
  local Whisper fallback when platform captions are missing.
- **Gemini extras**: `gemini-2.5-flash` lyrics extraction (`Stem.lyrics.txt`) and
  SRT translation (`Stem.<iso>.srt`) with runtime API key and remote file cleanup.
  `setup.sh` offers to store the key privately; skipping it leaves all other
  features working.
- **Library layout**: dated bundle folders under `~/TDL/{YouTube,Instagram,Files}`
  and `~/TDL/Videos Through Link/`, with automatic migration of loose files into
  `single/`. `TDL_BASE`, `--dir` and `--here` overrides.
- **Browser bridge**: `tdl --receive` HTTP server plus the `tdl-linksite.user.js`
  userscript for sending stream links from the browser to the terminal.
- **Playback**: mpv/vlc/ffplay chain for `--play`, `--listen` and post-download play.
- **Self-update**: once-a-day release check on interactive runs with opt-in
  install (`y`). Downloads the latest release archive, verifies `SHA256SUMS`,
  atomically replaces `tdl`/userscript and re-executes the original command.
  `--self-update` forces it; `--no-update-check` skips it. Offline/no-release/
  non-tty runs stay silent. `tdl --update` remains the yt-dlp updater.
- **Packaging**: MIT license, one-line installer, dependency docs, issue templates,
  release script and GitHub Actions release workflow.

### Fixed

- Direct downloads via aria2c use `--out="FILE"` instead of `-o=FILE`, which
  previously saved files with a stray leading `=`. Paths are quoted so folders
  with spaces work.

### Changed

- Output is quiet by default (progress bar + one-line status); `-V` reveals full logs.
- yt-dlp intentionally does not use aria2c for site URLs (googlevideo 403); aria2c
  is reserved for direct files and stream CDNs.

## [2.x] - pre-release (private)

- Local evolution of the script: direct downloads, yt-dlp wrapper, simple quality
  prompts, and the first page-scraping experiments. Not tagged publicly.

## [1.x] - pre-release (private)

- Initial single-purpose download helper. Not tagged publicly.

[3.0.0]: https://github.com/nexusofficial-975/tdl-nexus/releases/tag/v3.0.0
