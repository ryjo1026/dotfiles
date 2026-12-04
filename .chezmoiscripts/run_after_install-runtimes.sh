#!/usr/bin/env bash
# Installs the runtimes that mise (dot_config/mise/config.toml) and fnm point at.
# Deliberately runs every apply: each step is a quick no-op once done, and on a fresh Mac
# fnm and mise arrive from the detached brew bundle *after* this script has run, so the
# next apply is what installs the runtimes.
set -euo pipefail

if [[ -x /opt/homebrew/bin/brew ]]; then eval "$(/opt/homebrew/bin/brew shellenv)"; fi

missing=()

if command -v mise >/dev/null 2>&1; then
  mise install --quiet
else
  missing+=(mise)
fi

if command -v fnm >/dev/null 2>&1; then
  # fnm makes the first version it installs the default.
  if ! fnm list | grep -q ' default'; then
    echo "fnm: no default Node, installing the latest LTS"
    fnm install --lts # imperative-install: fnm has no file that declares a global version; gap recorded in AGENTS.md
  fi
else
  missing+=(fnm)
fi

if (( ${#missing[@]} )) && command -v brew >/dev/null 2>&1; then
  echo "runtimes: ${missing[*]} not installed yet (brew bundle may still be running); rerun chezmoi apply once it finishes"
fi
