#!/usr/bin/env bash
# 10-base-packages.sh: 基本パッケージ
set -euo pipefail
log() { printf "\033[1;34m[10-base]\033[0m %s\n" "$*"; }

PKGS=(curl git tmux build-essential ca-certificates jq python3-venv python3-pip)

if dpkg -s "${PKGS[@]}" >/dev/null 2>&1; then
  log "必須パッケージはインストール済み"
  exit 0
fi

log "apt update + 必須パッケージインストール"
sudo apt-get update -qq
sudo apt-get install -y -qq "${PKGS[@]}"
log "完了"
