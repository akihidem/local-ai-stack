#!/usr/bin/env bash
# 40-ollama.sh: WSL 内に Ollama を導入し、serve を起動してモデルを pull する
# （以前は Windows 側 Ollama 前提だったが、WSL 単独運用に統合）
set -euo pipefail
log()  { printf "\033[1;34m[40-ollama]\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[warn]\033[0m %s\n" "$*" >&2; }
die()  { printf "\033[1;31m[error]\033[0m %s\n" "$*" >&2; exit 1; }

OLLAMA_HOST="${OLLAMA_HOST:-http://localhost:11434}"
MODELS="${OLLAMA_MODELS:-gemma4:latest}"

# --- 1. Ollama バイナリの導入（冪等）---
if command -v ollama >/dev/null 2>&1; then
  log "Ollama は導入済み: $(ollama --version 2>/dev/null | head -1)"
else
  log "Ollama を WSL に導入します（ollama.com/install.sh）"
  curl -fsSL https://ollama.com/install.sh | sh
  command -v ollama >/dev/null 2>&1 || die "Ollama の導入に失敗しました"
fi

# --- 2. serve の起動を担保 ---
# install.sh は systemd 有効環境なら ollama.service を作成・enable する。
# それに乗れない環境（systemd 無効など）では nohup でバックグラウンド起動。
ollama_up() { curl -fsS --max-time 3 "${OLLAMA_HOST}/api/tags" >/dev/null 2>&1; }

if ! ollama_up; then
  if command -v systemctl >/dev/null 2>&1 && systemctl list-unit-files 2>/dev/null | grep -q '^ollama\.service'; then
    log "systemd 経由で ollama.service を起動"
    sudo systemctl enable --now ollama 2>/dev/null \
      || warn "systemctl での起動に失敗。nohup フォールバックを試みます"
  fi
fi

if ! ollama_up; then
  log "ollama serve をバックグラウンド起動（nohup フォールバック）"
  nohup ollama serve >/tmp/ollama-serve.log 2>&1 &
fi

# --- 3. localhost:11434 が応答するまで待機 ---
log "Ollama の起動待ち ($OLLAMA_HOST) ..."
for _ in $(seq 1 30); do
  if ollama_up; then break; fi
  sleep 1
done
ollama_up || die "Ollama が $OLLAMA_HOST で応答しません（/tmp/ollama-serve.log を確認）"
log "Ollama 応答 OK ($OLLAMA_HOST)"

# --- 4. モデルの pull ---
for model in $MODELS; do
  log "pull: $model"
  if curl -fsS -X POST "${OLLAMA_HOST}/api/pull" \
       -H 'Content-Type: application/json' \
       -d "{\"name\":\"${model}\",\"stream\":false}" \
       --max-time 1800 >/dev/null; then
    log "完了: $model"
  else
    warn "pull 失敗: $model（後で手動で再試行してください）"
  fi
done

log "搭載済みモデル一覧:"
curl -fsS "${OLLAMA_HOST}/api/tags" | jq -r '.models[].name' | sed 's/^/  - /'
