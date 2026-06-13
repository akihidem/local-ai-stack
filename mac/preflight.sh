#!/usr/bin/env bash
# =================================================================
# local-ai-stack :: macOS プリフライトチェック（読み取り専用）
# 顧客 Mac のターミナルで実行する。setup.sh の前に環境を確認する。
#   $ bash mac/preflight.sh
# =================================================================
set -uo pipefail
ok=0; ng=0
pass() { printf "\033[1;32m[OK]\033[0m  %s\n" "$*"; ((++ok)); }
fail() { printf "\033[1;31m[NG]\033[0m  %s\n" "$*"; ((++ng)); }
warn() { printf "\033[1;33m[WARN]\033[0m %s\n" "$*"; }

echo "=== macOS プリフライト ==="

# 1. macOS か
if [[ "$(uname -s)" == "Darwin" ]]; then
  pass "OS: macOS $(sw_vers -productVersion 2>/dev/null)"
else
  fail "macOS で実行してください（現在: $(uname -s)）"
fi

# 2. Apple Silicon（arm64）か — 本パッケージは Apple Silicon 専用
if [[ "$(uname -m)" == "arm64" ]]; then
  pass "チップ: Apple Silicon ($(sysctl -n machdep.cpu.brand_string 2>/dev/null))"
else
  fail "Apple Silicon (M1 以降) が必要です（現在: $(uname -m)）。Intel Mac は非対応。"
fi

# 3. RAM
mem_bytes="$(sysctl -n hw.memsize 2>/dev/null || echo 0)"
mem_gb=$(( mem_bytes / 1024 / 1024 / 1024 ))
if (( mem_gb >= 16 )); then pass "RAM: ${mem_gb} GB"; else warn "RAM: ${mem_gb} GB（16GB 以上推奨。unified memory のため大きいほど良い）"; fi

# 4. ディスク空き
free_gb="$(df -g / 2>/dev/null | awk 'NR==2 {print $4}')"
if [[ -n "$free_gb" ]] && (( free_gb >= 30 )); then pass "空き容量: ${free_gb} GB"; else warn "空き容量: ${free_gb:-?} GB（30GB 以上推奨）"; fi

# 5. Homebrew
if command -v brew >/dev/null 2>&1; then
  pass "Homebrew: $(brew --version 2>/dev/null | head -1)"
else
  warn "Homebrew 未導入。setup.sh が自動導入します（手動: https://brew.sh）"
fi

# 6. Tailscale（アプリ or CLI）
if [[ -d "/Applications/Tailscale.app" ]] || command -v tailscale >/dev/null 2>&1; then
  pass "Tailscale 検出"
else
  warn "Tailscale 未導入。App Store または https://tailscale.com/download/mac から入れてください。"
fi

echo ""
echo "=== 結果: OK=$ok / NG=$ng ==="
if (( ng > 0 )); then
  echo "必須項目が未充足です。上記 [NG] を解消してから setup.sh を実行してください。"
  exit 1
fi
echo "プリフライト合格。次は bash mac/setup.sh を実行してください。"
