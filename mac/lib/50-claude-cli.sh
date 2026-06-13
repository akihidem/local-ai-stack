#!/usr/bin/env bash
# 50-claude-cli.sh: Anthropic Claude Code CLI（macOS）
set -euo pipefail
log() { printf "\033[1;34m[50-claude]\033[0m %s\n" "$*"; }

export PATH="$HOME/.npm-global/bin:$PATH"

if command -v claude >/dev/null; then
  log "claude 既にインストール済み: $(claude --version 2>/dev/null || echo unknown)"
else
  log "@anthropic-ai/claude-code をインストール"
  npm install -g @anthropic-ai/claude-code
fi

log "claude --version: $(claude --version 2>/dev/null || echo '初回はログイン必要')"
log "初回起動時にブラウザで Anthropic アカウントにログインしてください: claude"
