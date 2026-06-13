#!/usr/bin/env bash
# 20-node.sh: Node.js + npm-global ディレクトリ
set -euo pipefail
log() { printf "\033[1;34m[20-node]\033[0m %s\n" "$*"; }

NODE_MAJOR=24
NPM_GLOBAL="$HOME/.npm-global"

if command -v node >/dev/null && [[ "$(node -v | sed 's/v\([0-9]*\).*/\1/')" -ge $NODE_MAJOR ]]; then
  log "Node.js $(node -v) 既にインストール済み"
else
  log "Node.js v${NODE_MAJOR} (NodeSource) インストール"
  curl -fsSL "https://deb.nodesource.com/setup_${NODE_MAJOR}.x" | sudo -E bash -
  sudo apt-get install -y -qq nodejs
fi

mkdir -p "$NPM_GLOBAL"
npm config set prefix "$NPM_GLOBAL"

# PATH の永続化（重複追加を防ぐ）
PATH_LINE="export PATH=\"\$HOME/.npm-global/bin:\$PATH\""
if ! grep -Fq "$PATH_LINE" "$HOME/.bashrc"; then
  echo "$PATH_LINE" >> "$HOME/.bashrc"
fi
export PATH="$NPM_GLOBAL/bin:$PATH"
log "Node.js $(node -v) / npm $(npm -v)"
