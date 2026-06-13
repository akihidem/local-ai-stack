#!/usr/bin/env bash
# 00-checks.sh: 前提環境の確認
set -euo pipefail
log()  { printf "\033[1;34m[00-checks]\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[warn]\033[0m %s\n" "$*" >&2; }
die()  { printf "\033[1;31m[error]\033[0m %s\n" "$*" >&2; exit 1; }

# WSL2 か
grep -qi microsoft /proc/version || die "WSL2 で実行してください"

# Ubuntu 24.04 を期待
if command -v lsb_release >/dev/null; then
  release="$(lsb_release -rs)"
  [[ "$release" == "24.04" ]] || warn "Ubuntu 24.04 を推奨（現在: $release）"
fi

# Ollama は WSL 内で稼働させる（localhost:11434）。バイナリ導入と serve 起動は
# 40-ollama.sh が担当するため、ここでは未導入でも die しない（soft check のみ）。
export OLLAMA_HOST="${OLLAMA_HOST:-http://localhost:11434}"
if curl -fsS --max-time 3 "${OLLAMA_HOST}/api/tags" >/dev/null 2>&1; then
  log "Ollama 到達 OK ($OLLAMA_HOST)"
else
  log "Ollama は未起動（$OLLAMA_HOST）。40-ollama.sh で導入・起動します。"
fi

# GPU 確認（任意）
if command -v nvidia-smi >/dev/null; then
  log "GPU: $(nvidia-smi --query-gpu=name,memory.total --format=csv,noheader | head -1)"
else
  warn "nvidia-smi が見つかりません。Ollama は CPU 推論になる可能性があります。"
fi

# ディスク空きと RAM
free_gb="$(df -BG --output=avail "$HOME" | tail -1 | tr -d 'G ')"
[[ "$free_gb" -ge 20 ]] || warn "ホーム領域の空きが ${free_gb}GB です（20GB 以上推奨）"

mem_gb="$(awk '/MemTotal/ {printf "%d", $2/1024/1024}' /proc/meminfo)"
[[ "$mem_gb" -ge 8 ]] || warn "RAM が ${mem_gb}GB です（16GB 以上推奨）"

log "前提チェック完了"
