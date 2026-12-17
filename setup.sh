#!/usr/bin/env bash
# TDL NEXUS — one-command installer.
# Works from a clone, or piped straight from GitHub:
#   curl -fsSL https://raw.githubusercontent.com/nexusofficial-975/tdl-nexus/main/setup.sh | bash
#   curl -fsSL .../setup.sh | bash -s -- --with-deps
set -euo pipefail

REPO_RAW="${TDL_REPO:-https://raw.githubusercontent.com/nexusofficial-975/tdl-nexus/main}"
INSTALL_DIR="${TDL_INSTALL_DIR:-$HOME/.local/bin}"
WITH_DEPS=0
GEMINI_NO=0
GEMINI_KEY=""

usage() {
  cat <<'EOF'
TDL NEXUS installer

Usage:
  ./setup.sh [options]
  curl -fsSL https://raw.githubusercontent.com/nexusofficial-975/tdl-nexus/main/setup.sh | bash
  curl -fsSL .../setup.sh | bash -s -- --with-deps

Options:
  -d, --dir PATH     Install into PATH (default: ~/.local/bin)
      --with-deps    Also install optional tools (sudo apt + pip, asks first)
      --repo URL     Base URL to fetch files from when run via curl | bash
      --no-gemini    Skip the Gemini API key prompt
      --gemini-key K Save a key non-interactively (prefer the prompt or env var:
                     a command-line key is visible in shell history)
  -h, --help         Show this help

Environment:
  TDL_INSTALL_DIR    Same as --dir
  TDL_REPO           Same as --repo
  GEMINI_API_KEY     Used/offered as the key when set

Gemini is optional: --lyrics and --translate need a key. Without one, tdl still
does everything else; setup prints how to add a key later.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -d|--dir) INSTALL_DIR="${2:?--dir needs a path}"; shift 2 ;;
    --dir=*) INSTALL_DIR="${1#*=}"; shift ;;
    --with-deps) WITH_DEPS=1; shift ;;
    --no-gemini) GEMINI_NO=1; shift ;;
    --gemini-key) GEMINI_KEY="${2:?--gemini-key needs a value}"; shift 2 ;;
    --gemini-key=*) GEMINI_KEY="${1#*=}"; shift ;;
    --repo) REPO_RAW="${2:?--repo needs a URL}"; shift 2 ;;
    --repo=*) REPO_RAW="${1#*=}"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]:-}")" 2>/dev/null && pwd || true)"
[[ -n "$SOURCE_DIR" ]] || SOURCE_DIR="$PWD"

install_file() {
  local name="$1"
  local mode="$2"
  local src="$SOURCE_DIR/$name"
  local tmp=""
  mkdir -p -- "$INSTALL_DIR"
  if [[ -f "$src" ]]; then
    install -m "$mode" -- "$src" "$INSTALL_DIR/$name"
  else
    command -v curl >/dev/null 2>&1 || {
      echo "curl is required to fetch $name when setup.sh is run without its files." >&2
      exit 1
    }
    tmp="$(mktemp)"
    curl -fsSL --retry 3 --connect-timeout 15 "${REPO_RAW%/}/$name" -o "$tmp" || {
      echo "Could not fetch $name from $REPO_RAW" >&2
      rm -f "$tmp"; exit 1
    }
    install -m "$mode" -- "$tmp" "$INSTALL_DIR/$name"
    rm -f "$tmp"
  fi
  echo "  installed: $INSTALL_DIR/$name"
}

install_deps() {
  local ans=""
  if [[ -t 0 ]]; then
    read -rp "Install optional tools with sudo apt + pip? [y/N]: " ans || true
  else
    ans="y"   # --with-deps was explicit
  fi
  if [[ ! "$ans" =~ ^[Yy] ]]; then
    echo "  skipped dependency install (see DEPENDENCIES.md)."
    return 0
  fi
  if command -v apt-get >/dev/null 2>&1 && command -v sudo >/dev/null 2>&1; then
    echo "  apt: yt-dlp ffmpeg aria2 python3 mpv w3m"
    sudo apt-get update -qq
    sudo apt-get install -y -qq yt-dlp ffmpeg aria2 python3 mpv w3m
  else
    echo "  apt-get/sudo unavailable — skipping system packages."
  fi
  if command -v pip3 >/dev/null 2>&1; then
    echo "  pip: instaloader faster-whisper"
    pip3 install --break-system-packages -q instaloader faster-whisper 2>/dev/null || \
      pip3 install -q instaloader faster-whisper || echo "  pip install failed — see DEPENDENCIES.md"
  else
    echo "  pip3 unavailable — Python extras skipped."
  fi
}

setup_gemini() {
  local key="$GEMINI_KEY" ans=""
  if [[ $GEMINI_NO -eq 1 ]]; then
    echo "  Gemini: skipped (--no-gemini). --lyrics/--translate need a key."
    return 0
  fi
  if [[ -z "$key" && -n "${GEMINI_API_KEY:-}" ]]; then
    key="${GEMINI_API_KEY}"
    if [[ -t 0 ]]; then
      read -rp "  Gemini key found in environment. Save it? [Y/n]: " ans || true
      [[ "$ans" =~ ^[Nn] ]] && key=""
    else
      echo "  Gemini: using GEMINI_API_KEY from environment"
    fi
  fi
  if [[ -z "$key" && -t 0 ]]; then
    read -rp "  Enable Gemini lyrics/translation? [y/N]: " ans || true
    if [[ "$ans" =~ ^[Yy] ]]; then
      read -rsp "  Gemini API key (hidden, never echoed): " key || true
      echo ""
    fi
  fi
  if [[ -z "$key" ]]; then
    echo "  Gemini: no key — --lyrics and --translate won't work until you add one:"
    echo "    mkdir -p ~/.config/tdl; printf '%s' 'YOUR_KEY' > ~/.config/tdl/gemini.key"
    echo "    chmod 600 ~/.config/tdl/gemini.key"
    return 0
  fi
  if [[ ${#key} -lt 16 || "$key" == *[[:space:]]* ]]; then
    echo "  Gemini: key looks invalid (too short or has whitespace) — not saved."
    unset key
    return 0
  fi
  mkdir -p "$HOME/.config/tdl"
  printf '%s\n' "$key" > "$HOME/.config/tdl/gemini.key"
  chmod 600 "$HOME/.config/tdl/gemini.key"
  echo "  Gemini: saved to ~/.config/tdl/gemini.key (chmod 600)"
  unset key
}

echo "TDL NEXUS — installing into $INSTALL_DIR"
install_file tdl 0755
install_file tdl-linksite.user.js 0644

case ":$PATH:" in
  *":$INSTALL_DIR:"*) : ;;
  *) echo "  add to your shell profile: export PATH=\"$INSTALL_DIR:\$PATH\"" ;;
esac

if [[ $WITH_DEPS -eq 1 ]]; then install_deps; fi
setup_gemini

echo ""
echo "Verify:"
"$INSTALL_DIR/tdl" --version || true
echo "  tdl --help"
echo "  TDL_DRYRUN=1 tdl --play <public-url>"
echo ""
echo "Done. See INSTALLATION.md, DEPENDENCIES.md and README.md."
