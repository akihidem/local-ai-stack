# セットアップ手順（macOS / Apple Silicon）

自分の Apple Silicon Mac にローカル AI スタックを構築する手順。
Windows + WSL2 は [`setup-wsl.md`](setup-wsl.md) を参照。

## 前提

- Apple Silicon (M1 以降) の Mac / macOS（できれば最新）
- RAM 16GB 以上、ストレージ空き 30GB 以上
- Anthropic / Tailscale / Telegram のアカウント（[`prerequisites.md`](prerequisites.md)）

Intel Mac は GPU 加速が効かないため非対応です。

## フェーズ 1: プリフライト

ターミナルで実行（読み取り専用・破壊的変更なし）:

```bash
git clone https://github.com/akihidem/local-ai-stack.git
cd local-ai-stack
bash mac/preflight.sh
```

`OK=... / NG=0` を確認。NG が出たら案内に従い解消する。

| NG | 対処 |
|---|---|
| Apple Silicon でない | Intel Mac は非対応 |
| Tailscale 未導入 | App Store または https://tailscale.com/download/mac |

> Homebrew・Ollama は未導入でも OK（`setup.sh` が自動導入します）。

## フェーズ 2: セットアップ

```bash
cd local-ai-stack/mac
cp config.env.example config.env
# config.env を編集（OLLAMA_MODELS / TELEGRAM_BOT_TOKEN など）
bash setup.sh
```

`setup.sh` が順に実行する内容:

1. `00-checks` — macOS / Apple Silicon / RAM / ディスク確認
2. `10-base` — Homebrew（無ければ導入）+ `git tmux jq`
3. `20-node` — Node.js (Homebrew) + `~/.npm-global`、PATH を `~/.zshrc` へ
4. `30-python` — `~/venv` 作成
5. `40-ollama` — Ollama 導入 → `brew services start ollama`（login 時自動起動）→ モデル pull
6. `50-claude` / `60-openclaw` — Claude Code / OpenClaw を npm global 導入
7. `70-aki` — SOUL.md / HEARTBEAT.md 配置
8. `80-zsh-autostart` — `~/.zshrc` に tmux 自動起動スニペット追加
9. `90-verify` — 全コンポーネントの動作確認

所要時間の目安: 初回 Homebrew + Node + Ollama 導入 + モデル pull で 30〜60 分（モデルサイズ依存）。

## フェーズ 3: 認証

- `claude` を初回起動 → ブラウザで Anthropic ログイン
- Tailscale.app でログイン（`tailscale up`）
- `openclaw gateway` 初回起動の対話で Telegram トークンを登録

## フェーズ 4: 動作確認

`setup.sh` 完走後、以下が通ることを確認:

- [ ] `curl http://localhost:11434/api/tags` が JSON を返す
- [ ] 指定モデル（既定 `gemma4:latest`）が pull 済み（`ollama list`）
- [ ] `bash mac/lib/90-verify.sh` が `OK=7 / NG=0`
- [ ] `brew services list` で `ollama` が `started`
- [ ] 新しいターミナルを開くと tmux `openclaw-system` / `claude` セッションが起動している
- [ ] Telegram で bot にメッセージ → 返信が来る

## アンインストール

```bash
bash mac/uninstall.sh
```

`~/.openclaw`（認証・履歴）と Ollama 本体は安全のため手動削除（手順はスクリプトが案内）。

## トラブルシュート

Ollama に繋がらない場合は [`troubleshooting.md`](troubleshooting.md) の「Ollama に繋がらない」を参照
（`brew services restart ollama` または `nohup ollama serve &`）。
