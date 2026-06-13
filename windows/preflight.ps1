# =================================================================
# local-ai-stack :: Windows 側プリフライトチェック
# 顧客 PC で管理者 PowerShell を開いて実行する。
#   PS> Set-ExecutionPolicy -Scope Process Bypass
#   PS> .\preflight.ps1
# =================================================================

$ErrorActionPreference = "Stop"
$ok = 0; $ng = 0
function Pass($msg){ Write-Host "[OK]  $msg" -ForegroundColor Green; $script:ok++ }
function Fail($msg){ Write-Host "[NG]  $msg" -ForegroundColor Red;   $script:ng++ }
function Warn($msg){ Write-Host "[WARN] $msg" -ForegroundColor Yellow }

Write-Host "=== Windows プリフライト ===" -ForegroundColor Cyan

# 1. Windows バージョン
$os = Get-CimInstance Win32_OperatingSystem
if ($os.Caption -match "Windows 11") { Pass "OS: $($os.Caption)" } else { Warn "OS: $($os.Caption)（Windows 11 推奨）" }

# 2. WSL2
try {
  $wsl = wsl -l -v 2>&1
  if ($LASTEXITCODE -eq 0 -and $wsl -match "Ubuntu") { Pass "WSL2 + Ubuntu 検出" }
  else { Fail "WSL2 / Ubuntu が見つかりません。`wsl --install -d Ubuntu-24.04` を実行してください。" }
} catch { Fail "wsl コマンドが使えません。WSL を有効化してください。" }

# 3. NVIDIA GPU
try {
  $smi = nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader 2>&1
  if ($LASTEXITCODE -eq 0) { Pass "GPU: $smi" }
  else { Fail "nvidia-smi が動きません。NVIDIA ドライバを最新版に更新してください。" }
} catch { Fail "NVIDIA ドライバが見つかりません。" }

# 4. Ollama は WSL 内に導入するため Windows 側へのインストールは不要
#    （setup.sh が WSL2 内に Ollama を導入・起動する）。
#    GPU は手順3の NVIDIA ドライバ経由で WSL から利用される。

# 5. Tailscale
$tailscalePath = "$env:ProgramFiles\Tailscale\tailscale.exe"
if (Test-Path $tailscalePath) {
  Pass "Tailscale インストール済み"
  $status = & $tailscalePath status 2>&1
  if ($LASTEXITCODE -eq 0) { Write-Host "  $($status[0])" } else { Warn "Tailscale 未ログイン。`tailscale up` してください。" }
} else { Fail "Tailscale 未インストール。https://tailscale.com/download/windows から入れてください。" }

# 6. メモリ・ディスク
$mem = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
if ($mem -ge 16) { Pass "RAM: ${mem} GB" } else { Warn "RAM: ${mem} GB（16GB 以上推奨）" }

$drive = Get-PSDrive C
$freeGb = [math]::Round($drive.Free / 1GB, 1)
if ($freeGb -ge 30) { Pass "C: 空き ${freeGb} GB" } else { Warn "C: 空き ${freeGb} GB（30GB 以上推奨）" }

Write-Host "`n=== 結果: OK=$ok / NG=$ng ===" -ForegroundColor Cyan
if ($ng -gt 0) {
  Write-Host "未充足項目があります。上記を解消してから再実行してください。" -ForegroundColor Red
  exit 1
} else {
  Write-Host "プリフライト合格。次は WSL2 内で wsl/setup.sh を実行してください。" -ForegroundColor Green
}
