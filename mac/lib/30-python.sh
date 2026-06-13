#!/usr/bin/env bash
# 30-python.sh: Python venv（multi_agent 用 / macOS 同梱の python3 を使用）
set -euo pipefail
log() { printf "\033[1;34m[30-python]\033[0m %s\n" "$*"; }

VENV_DIR="$HOME/venv"

if [[ ! -d "$VENV_DIR" ]]; then
  log "venv 作成: $VENV_DIR"
  python3 -m venv "$VENV_DIR"
else
  log "venv 既存: $VENV_DIR"
fi

# 共通ライブラリのみ最低限
"$VENV_DIR/bin/pip" install --upgrade -q pip
"$VENV_DIR/bin/pip" install -q requests psutil

log "Python $("$VENV_DIR/bin/python" -V)"
