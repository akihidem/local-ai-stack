#!/usr/bin/env bash
# 60-openclaw.sh: OpenClaw インストールと初期設定（macOS / zsh）
set -euo pipefail
log()  { printf "\033[1;34m[60-openclaw]\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[warn]\033[0m %s\n" "$*" >&2; }

export PATH="$HOME/.npm-global/bin:$PATH"
ZSHRC="$HOME/.zshrc"

if command -v openclaw >/dev/null; then
  log "openclaw 既にインストール済み"
else
  log "openclaw をインストール"
  npm install -g openclaw
fi

OPENCLAW_DIR="$HOME/.openclaw"
mkdir -p "$OPENCLAW_DIR"

# zsh 補完を有効化
if [[ -f "$OPENCLAW_DIR/completions/openclaw.zsh" ]]; then
  COMP_LINE="source \"$OPENCLAW_DIR/completions/openclaw.zsh\""
  touch "$ZSHRC"
  if ! grep -Fq "$COMP_LINE" "$ZSHRC"; then
    echo "$COMP_LINE" >> "$ZSHRC"
  fi
fi

# Telegram トークン設定（環境変数 or 対話）
if [[ -n "${TELEGRAM_BOT_TOKEN:-}" ]]; then
  log "Telegram トークンを config.env から読み込み"
  # openclaw 自身のトークン登録 CLI に渡す（コマンド体系は要確認、暫定ヒント）
  # openclaw config set telegram.token "$TELEGRAM_BOT_TOKEN"
  warn "openclaw への Telegram 登録手順は openclaw のバージョンに依存。初回 \`openclaw gateway\` 実行時の対話で設定してください。"
else
  warn "TELEGRAM_BOT_TOKEN 未設定。後で \`openclaw\` の対話設定から登録してください。"
fi

log "OpenClaw 設置完了（初回 \`openclaw gateway\` で対話設定）"
