#!/usr/bin/env bash
# =================================================================
# local-ai-stack :: macOS (Apple Silicon) installer
# 顧客の Mac のターミナルで実行する。冪等（再実行で壊れない）。
#   $ bash mac/setup.sh
# =================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$SCRIPT_DIR/lib"
CONFIG_FILE="${CONFIG_FILE:-$SCRIPT_DIR/config.env}"

log()  { printf "\033[1;34m[setup]\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[warn] \033[0m %s\n" "$*" >&2; }
die()  { printf "\033[1;31m[error]\033[0m %s\n" "$*" >&2; exit 1; }

# ---- 設定読み込み ----
if [[ ! -f "$CONFIG_FILE" ]]; then
  warn "$CONFIG_FILE が見つかりません。config.env.example をコピーして編集してください。"
  warn "対話入力モードで進めます。"
fi
# 各フェーズは別プロセスで実行されるため、config.env の変数を
# 自動 export（set -a）して子スクリプト（OLLAMA_MODELS 等）へ伝播させる。
set -a
# shellcheck disable=SC1090
[[ -f "$CONFIG_FILE" ]] && source "$CONFIG_FILE"
set +a

# ---- フェーズ実行 ----
PHASES=(
  "00-checks.sh"
  "10-base-packages.sh"
  "20-node.sh"
  "30-python.sh"
  "40-ollama.sh"
  "50-claude-cli.sh"
  "60-openclaw.sh"
  "70-aki-stack.sh"
  "80-zsh-autostart.sh"
  "90-verify.sh"
)

for phase in "${PHASES[@]}"; do
  script="$LIB_DIR/$phase"
  [[ -x "$script" ]] || die "missing or not executable: $script"
  log ">>> $phase"
  "$script"
  log "<<< $phase 完了"
done

log "セットアップ完了。新しいターミナルを開く（または exec zsh）と tmux openclaw-system / claude が起動します。"
