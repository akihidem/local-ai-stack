#!/usr/bin/env bash
# 00-checks.sh: 前提環境の確認（macOS / Apple Silicon）
set -euo pipefail
log()  { printf "\033[1;34m[00-checks]\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[warn]\033[0m %s\n" "$*" >&2; }
die()  { printf "\033[1;31m[error]\033[0m %s\n" "$*" >&2; exit 1; }

# macOS か
[[ "$(uname -s)" == "Darwin" ]] || die "macOS で実行してください"

# Apple Silicon (arm64) 専用
[[ "$(uname -m)" == "arm64" ]] || die "Apple Silicon (M1 以降) が必要です（現在: $(uname -m)）。Intel Mac は非対応。"
log "チップ: $(sysctl -n machdep.cpu.brand_string 2>/dev/null)"

# Homebrew（無ければ 10-base-packages.sh が導入するので soft check）
if command -v brew >/dev/null 2>&1; then
  log "Homebrew: $(brew --version 2>/dev/null | head -1)"
else
  log "Homebrew は未導入。10-base-packages.sh で導入します。"
fi

# Ollama は Mac でネイティブ稼働（localhost:11434）。導入・起動は 40-ollama.sh が担当。
export OLLAMA_HOST="${OLLAMA_HOST:-http://localhost:11434}"
if curl -fsS --max-time 3 "${OLLAMA_HOST}/api/tags" >/dev/null 2>&1; then
  log "Ollama 到達 OK ($OLLAMA_HOST)"
else
  log "Ollama は未起動（$OLLAMA_HOST）。40-ollama.sh で導入・起動します。"
fi

# RAM（unified memory）
mem_gb=$(( $(sysctl -n hw.memsize 2>/dev/null || echo 0) / 1024 / 1024 / 1024 ))
[[ "$mem_gb" -ge 16 ]] || warn "RAM が ${mem_gb}GB です（16GB 以上推奨）"

# ディスク空き
free_gb="$(df -g / 2>/dev/null | awk 'NR==2 {print $4}')"
[[ -n "$free_gb" && "$free_gb" -ge 20 ]] || warn "起動ボリュームの空きが ${free_gb:-?}GB です（20GB 以上推奨）"

log "前提チェック完了"
