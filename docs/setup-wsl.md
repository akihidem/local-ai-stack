# セットアップ手順（Windows 11 + WSL2）

自分の Windows PC にローカル AI スタックを構築する手順。macOS は [`setup-mac.md`](setup-mac.md) を参照。

前提条件は [`prerequisites.md`](prerequisites.md) を確認してください。

## フェーズ 1: Windows プリフライト

管理者 PowerShell を開いて事前チェック（読み取り専用）:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\windows\preflight.ps1
```

`OK=... / NG=0` を確認。NG が出たら案内に従い解消する（NVIDIA ドライバ / WSL2 / Tailscale など）。

> WSL2 が未導入なら `wsl --install -d Ubuntu-24.04`（要再起動）。

## フェーズ 2: WSL2 セットアップ

WSL2（Ubuntu）のターミナルで:

```bash
git clone https://github.com/akihidem/local-ai-stack.git
cd local-ai-stack/wsl
cp config.env.example config.env
# config.env を編集（OLLAMA_MODELS, TELEGRAM_BOT_TOKEN など）
./setup.sh
```

所要時間の目安:
- 初回 apt + Node + Ollama 導入 + モデル pull で 30〜60 分（モデルサイズ依存）
- 再実行は数分（冪等）

`setup.sh` が順に実行する内容: 環境チェック → 基本パッケージ → Node.js → Python venv →
**Ollama 導入・起動・モデル pull** → Claude Code → OpenClaw → SOUL/HEARTBEAT 配置 →
tmux 自動起動 → 動作確認。

## フェーズ 3: 認証

1. **Claude Code**: `claude` を実行 → ブラウザで Anthropic にログイン
2. **OpenClaw**: `openclaw gateway` を実行 → 対話で Telegram トークンを登録
3. **Tailscale (Windows 側)**: `tailscale up` → 自分の Tailscale アカウントで認証

## フェーズ 4: 動作確認

- Telegram で bot にメッセージを送る → 返信が来る
- 「天気を教えて」など簡単なタスクで Ollama 経由の応答を確認
- bash を一度閉じて開き直し、tmux セッション（`openclaw-system` / `claude`）が自動起動することを確認

単体での検証:

```bash
bash wsl/lib/90-verify.sh   # 期待: OK=7 / NG=0
```

## OpenClaw のバージョン更新

`openclaw gateway` 起動時に更新通知が出ることがある。バージョン乖離が長引くと
設定スキーマ変更で詰まることがあるので、こまめに（≒月1）追従する。

```bash
# 0. 念のため設定をバックアップ
cp -r ~/.openclaw ~/.openclaw.backup-$(date +%Y%m%d)

# 1. 走っている gateway を止める
tmux kill-session -t openclaw-system

# 2. 更新
openclaw update

# 3. 再起動
tmux new-session -d -s openclaw-system
tmux send-keys -t openclaw-system \
  "export PATH=\"\$HOME/.npm-global/bin:\$PATH\" && openclaw gateway" Enter
sleep 8
tmux capture-pane -t openclaw-system -p | tail -20
# heartbeat / telegram プロバイダが立ち上がっていれば OK
```

更新後に設定ファイルが clobbered になるケース（`~/.openclaw/openclaw.json.clobbered.*`）がある。
動作異常があれば backup から戻し、リリースノートを確認のうえ手動マージ。

## トラブル時

[`troubleshooting.md`](troubleshooting.md) を参照。
