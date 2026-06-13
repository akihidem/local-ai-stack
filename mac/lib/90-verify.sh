#!/usr/bin/env bash
# 90-verify.sh: 動作確認（macOS）
set -euo pipefail
log()  { printf "\033[1;34m[90-verify]\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[warn]\033[0m %s\n" "$*" >&2; }

export PATH="$HOME/.npm-global/bin:$PATH"
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"

ok=0; ng=0
# `set -e` 下では post-increment `((ok++))` が初回 0→1 で「式の値 0」を返し
# シェル全体が終了するため、前置インクリメントを使う。
check() { if eval "$2" >/dev/null 2>&1; then log "OK : $1"; ((++ok)); else warn "NG : $1"; ((++ng)); fi; }

check "node v24+"            'node -v | grep -qE "v(2[4-9]|[3-9][0-9])"'
check "claude CLI"            'command -v claude'
check "openclaw CLI"          'command -v openclaw'
check "tmux"                  'command -v tmux'
check "Ollama 接続"           "curl -fsS --max-time 3 \"${OLLAMA_HOST:-http://localhost:11434}/api/tags\""
check "venv"                  '[ -x "$HOME/venv/bin/python" ]'
check "OpenClaw 設定ディレクトリ" '[ -d "$HOME/.openclaw" ]'

log "結果: OK=$ok / NG=$ng"
[[ $ng -eq 0 ]] || exit 1
