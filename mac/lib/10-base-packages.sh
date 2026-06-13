#!/usr/bin/env bash
# 10-base-packages.sh: Homebrew と基本パッケージ（macOS）
set -euo pipefail
log()  { printf "\033[1;34m[10-base]\033[0m %s\n" "$*"; }
die()  { printf "\033[1;31m[error]\033[0m %s\n" "$*" >&2; exit 1; }

# Homebrew（無ければ公式 install.sh で導入）
if ! command -v brew >/dev/null 2>&1; then
  log "Homebrew を導入します"
  NONINTERACTIVE=1 /bin/bash -c \
    "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Apple Silicon の brew は /opt/homebrew。現プロセスで PATH を通す。
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
  command -v brew >/dev/null 2>&1 || die "Homebrew の導入に失敗しました"
fi

# 基本パッケージ（curl / python3 は macOS 同梱のため brew では入れない）
PKGS=(git tmux jq)
log "brew install: ${PKGS[*]}"
for pkg in "${PKGS[@]}"; do
  if brew list --formula "$pkg" >/dev/null 2>&1; then
    log "  $pkg は導入済み"
  else
    brew install "$pkg"
  fi
done
log "完了"
