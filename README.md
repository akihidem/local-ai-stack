# local-ai-stack

外出先のスマホからでも呼び出せる「自分専用のプライベート AI アシスタント」を、
**自分の PC に** 構築するためのインストーラ一式。

自宅 PC で動く [Ollama](https://ollama.com)（ローカル LLM）と
[Claude Code](https://github.com/anthropics/claude-code) を、
[OpenClaw](https://www.npmjs.com/package/openclaw) ゲートウェイ＋
[Tailscale](https://tailscale.com) VPN 経由で Telegram から呼び出せる状態まで、
フェーズ別の冪等スクリプトで一括セットアップします。

```
[スマホ Telegram] ─── Tailscale ───→ [自分の PC]
                                        ├─ Ollama（ローカル LLM / GPU 推論）
                                        ├─ Claude Code（コード生成・調査）
                                        └─ OpenClaw Gateway（窓口）
```

- スマホから日本語でメッセージ → 自宅の GPU が応答を返す
- 重いコード生成・調査は Claude API に委譲、軽いものはローカルモデルで処理
- 通信は Tailscale（WireGuard）で暗号化、ポート開放不要

## 対応プラットフォーム

| プラットフォーム | 手順書 | GPU |
|---|---|---|
| **Windows 11 + WSL2** | [`docs/setup-wsl.md`](docs/setup-wsl.md) | NVIDIA (CUDA) |
| **macOS (Apple Silicon)** | [`docs/setup-mac.md`](docs/setup-mac.md) | Apple Metal（自動） |

> どちらも同じスタックを構築します。Intel Mac は GPU 加速が効かないため非対応。

## 動作要件（最低）

- **Windows + WSL2**: Windows 11 / NVIDIA GPU（VRAM 8GB 以上推奨）/ RAM 16GB 以上 / 空き 30GB 以上
- **macOS**: Apple Silicon (M1 以降) / RAM 16GB 以上 / 空き 30GB 以上
- 共通: [Anthropic](https://console.anthropic.com) / [Tailscale](https://tailscale.com) / [Telegram](https://telegram.org) のアカウント

詳細は [`docs/prerequisites.md`](docs/prerequisites.md)。

## クイックスタート

```bash
git clone https://github.com/akihidem/local-ai-stack.git
cd local-ai-stack
```

### Windows + WSL2

```powershell
# 1) 管理者 PowerShell で事前チェック
Set-ExecutionPolicy -Scope Process Bypass
.\windows\preflight.ps1
```
```bash
# 2) WSL2 (Ubuntu) のターミナルで
cd local-ai-stack/wsl
cp config.env.example config.env   # 中身を編集（モデル・Telegram トークン等）
./setup.sh
```
詳細: [`docs/setup-wsl.md`](docs/setup-wsl.md)

### macOS (Apple Silicon)

```bash
# 1) 事前チェック
bash mac/preflight.sh
# 2) セットアップ
cd mac
cp config.env.example config.env   # 中身を編集
bash setup.sh
```
詳細: [`docs/setup-mac.md`](docs/setup-mac.md)

## 何が入るか

`setup.sh` がフェーズ別（冪等・再実行で壊れない）に導入します:

| | 内容 |
|---|---|
| Ollama | ローカル LLM ランタイム（既定モデル `gemma4:latest`）。WSL は内部に導入、Mac は Homebrew |
| Node.js + npm-global | `~/.npm-global` に隔離 |
| Claude Code | `@anthropic-ai/claude-code`（初回はブラウザでログイン） |
| OpenClaw | Telegram ゲートウェイ |
| tmux | `openclaw-system` / `claude` セッションを自動起動 |
| Python venv | `~/venv` |

## 動作確認

セットアップ末尾の `90-verify` が全コンポーネントをチェックします。単体でも実行可:

```bash
bash wsl/lib/90-verify.sh   # または mac/lib/90-verify.sh
# 期待: OK=7 / NG=0
```

## アンインストール

```bash
bash wsl/uninstall.sh   # または bash mac/uninstall.sh
```

認証情報・履歴を含む `~/.openclaw` と Ollama 本体は、安全のため手動削除（スクリプトが案内します）。

## トラブルシュート

[`docs/troubleshooting.md`](docs/troubleshooting.md) を参照。

## ライセンス

[MIT](LICENSE)
