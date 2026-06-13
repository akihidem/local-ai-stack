#!/usr/bin/env bash
# 80-tmux-autostart.sh: bashrc への自動起動スニペット追加
set -euo pipefail
log() { printf "\033[1;34m[80-tmux]\033[0m %s\n" "$*"; }

[[ "${ENABLE_TMUX_AUTOSTART:-true}" == "true" ]] || { log "スキップ"; exit 0; }

SNIPPET_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../templates" && pwd)/bashrc-snippet.sh"
MARKER="# >>> local-ai-stack autostart >>>"

if grep -Fq "$MARKER" "$HOME/.bashrc"; then
  log "自動起動スニペットは既に追加済み"
  exit 0
fi

{
  echo ""
  echo "$MARKER"
  cat "$SNIPPET_FILE"
  echo "# <<< local-ai-stack autostart <<<"
} >> "$HOME/.bashrc"

log "bashrc に自動起動を追加（次回ログインで tmux openclaw-system / claude が起動）"
