#!/usr/bin/env bash
# 80-zsh-autostart.sh: zshrc への自動起動スニペット追加（macOS）
set -euo pipefail
log() { printf "\033[1;34m[80-zsh]\033[0m %s\n" "$*"; }

[[ "${ENABLE_ZSH_AUTOSTART:-true}" == "true" ]] || { log "スキップ"; exit 0; }

SNIPPET_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../templates" && pwd)/zshrc-snippet.sh"
ZSHRC="$HOME/.zshrc"
MARKER="# >>> local-ai-stack autostart >>>"

touch "$ZSHRC"
if grep -Fq "$MARKER" "$ZSHRC"; then
  log "自動起動スニペットは既に追加済み"
  exit 0
fi

{
  echo ""
  echo "$MARKER"
  cat "$SNIPPET_FILE"
  echo "# <<< local-ai-stack autostart <<<"
} >> "$ZSHRC"

log "zshrc に自動起動を追加（次回ターミナル起動で tmux openclaw-system / claude が起動）"
