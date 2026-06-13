#!/usr/bin/env bash
# 40-ollama.sh: Mac に Ollama を導入し、起動してモデルを pull する
# Apple Silicon では Metal による GPU 推論が自動で有効（ドライバ不要）。
set -euo pipefail
log()  { printf "\033[1;34m[40-ollama]\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[warn]\033[0m %s\n" "$*" >&2; }
die()  { printf "\033[1;31m[error]\033[0m %s\n" "$*" >&2; exit 1; }

OLLAMA_HOST="${OLLAMA_HOST:-http://localhost:11434}"
MODELS="${OLLAMA_MODELS:-gemma4:latest}"

# Homebrew を本プロセスの PATH に通す
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"

# --- 1. Ollama の導入（冪等）---
if command -v ollama >/dev/null 2>&1; then
  log "Ollama は導入済み: $(ollama --version 2>/dev/null | head -1)"
else
  log "Ollama を Homebrew で導入します"
  brew install ollama
  command -v ollama >/dev/null 2>&1 || die "Ollama の導入に失敗しました"
fi

# --- 2. serve の起動を担保 ---
# brew services は launchd エージェントを登録し、login 時に自動起動する。
# 利用できない場合は nohup でバックグラウンド起動。
ollama_up() { curl -fsS --max-time 3 "${OLLAMA_HOST}/api/tags" >/dev/null 2>&1; }

if ! ollama_up; then
  if command -v brew >/dev/null 2>&1; then
    log "brew services 経由で ollama を起動"
    brew services start ollama 2>/dev/null \
      || warn "brew services での起動に失敗。nohup フォールバックを試みます"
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
