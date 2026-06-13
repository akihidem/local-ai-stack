#!/usr/bin/env bash
# 70-aki-stack.sh: SOUL.md / HEARTBEAT.md / multi_agent の設置（任意）
set -euo pipefail
log() { printf "\033[1;34m[70-aki]\033[0m %s\n" "$*"; }

WORKSPACE="${AI_WORKSPACE:-$HOME/Projects/ai-assistant}"
TEMPLATES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../templates" && pwd)"

mkdir -p "$WORKSPACE/openclaw-workspace"

# SOUL.md
if [[ ! -f "$WORKSPACE/openclaw-workspace/SOUL.md" ]]; then
  cp "$TEMPLATES_DIR/SOUL.md.template" "$WORKSPACE/openclaw-workspace/SOUL.md"
  log "SOUL.md を配置"
fi

# HEARTBEAT.md
if [[ ! -f "$WORKSPACE/openclaw-workspace/HEARTBEAT.md" ]]; then
  cp "$TEMPLATES_DIR/HEARTBEAT.md.template" "$WORKSPACE/openclaw-workspace/HEARTBEAT.md"
  log "HEARTBEAT.md を配置"
fi

# multi_agent オプション
if [[ "${INSTALL_MULTI_AGENT:-false}" == "true" ]]; then
  log "multi_agent は別途 git clone で配布する想定（TODO）"
fi

log "完了"
