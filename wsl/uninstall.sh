#!/usr/bin/env bash
# uninstall.sh: パッケージを削除（顧客の他データには触らない）
set -euo pipefail
log() { printf "\033[1;34m[uninstall]\033[0m %s\n" "$*"; }

read -rp "アンインストールしますか？ [y/N] " ans
[[ "$ans" =~ ^[Yy]$ ]] || { echo "中止"; exit 0; }

log "tmux セッション停止"
tmux kill-session -t openclaw-system 2>/dev/null || true
tmux kill-session -t claude 2>/dev/null || true

log "npm グローバルパッケージ削除"
export PATH="$HOME/.npm-global/bin:$PATH"
npm uninstall -g openclaw @anthropic-ai/claude-code 2>/dev/null || true

log "bashrc から自動起動スニペット削除"
if grep -Fq "# >>> local-ai-stack autostart >>>" "$HOME/.bashrc"; then
  sed -i '/# >>> local-ai-stack autostart >>>/,/# <<< local-ai-stack autostart <<</d' "$HOME/.bashrc"
fi

log "OpenClaw 設定（~/.openclaw）は手動で削除してください（履歴・認証情報を含むため）"
log "Ollama モデルは Windows 側 Ollama アプリから個別削除してください"
log "完了"
