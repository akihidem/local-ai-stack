#!/usr/bin/env bash
# 20-node.sh: Node.js (Homebrew) + npm-global ディレクトリ（macOS）
set -euo pipefail
log() { printf "\033[1;34m[20-node]\033[0m %s\n" "$*"; }

NODE_MAJOR=24
NPM_GLOBAL="$HOME/.npm-global"
ZSHRC="$HOME/.zshrc"

# 直前のフェーズで導入した Homebrew を本プロセスの PATH に通す
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"

if command -v node >/dev/null && [[ "$(node -v | sed 's/v\([0-9]*\).*/\1/')" -ge $NODE_MAJOR ]]; then
  log "Node.js $(node -v) 既にインストール済み"
else
  log "Node.js を Homebrew で導入"
  brew install node
fi

mkdir -p "$NPM_GLOBAL"
npm config set prefix "$NPM_GLOBAL"

# PATH の永続化（~/.zshrc・重複追加を防ぐ）
PATH_LINE="export PATH=\"\$HOME/.npm-global/bin:\$PATH\""
touch "$ZSHRC"
if ! grep -Fq "$PATH_LINE" "$ZSHRC"; then
  echo "$PATH_LINE" >> "$ZSHRC"
fi
export PATH="$NPM_GLOBAL/bin:$PATH"
log "Node.js $(node -v) / npm $(npm -v)"
