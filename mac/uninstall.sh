#!/usr/bin/env bash
# uninstall.sh: パッケージを削除（顧客の他データには触らない / macOS）
set -euo pipefail
log() { printf "\033[1;34m[uninstall]\033[0m %s\n" "$*"; }

read -rp "アンインストールしますか？ [y/N] " ans
[[ "$ans" =~ ^[Yy]$ ]] || { echo "中止"; exit 0; }

[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"

log "tmux セッション停止"
tmux kill-session -t openclaw-system 2>/dev/null || true
tmux kill-session -t claude 2>/dev/null || true

log "npm グローバルパッケージ削除"
export PATH="$HOME/.npm-global/bin:$PATH"
npm uninstall -g openclaw @anthropic-ai/claude-code 2>/dev/null || true

log "zshrc から自動起動スニペット削除"
if [[ -f "$HOME/.zshrc" ]] && grep -Fq "# >>> local-ai-stack autostart >>>" "$HOME/.zshrc"; then
  # macOS の sed は -i に空文字の拡張子引数が必要
  sed -i '' '/# >>> local-ai-stack autostart >>>/,/# <<< local-ai-stack autostart <<</d' "$HOME/.zshrc"
fi

log "Ollama サービス停止（brew services）"
if command -v brew >/dev/null 2>&1; then
  brew services stop ollama 2>/dev/null || true
fi

log "OpenClaw 設定（~/.openclaw）は手動で削除してください（履歴・認証情報を含むため）"
log "Ollama 本体とモデルを消す場合: brew uninstall ollama && rm -rf ~/.ollama"
log "完了"
