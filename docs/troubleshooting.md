# トラブルシュート

## Ollama に繋がらない

Ollama は WSL 内で稼働します（`localhost:11434`）。

```bash
curl http://localhost:11434/api/tags
```

接続エラー → 原因と対処：

| 症状 | 原因 | 対処 |
|---|---|---|
| connection refused | ollama serve が未起動 | `systemctl status ollama`（systemd 環境）または `nohup ollama serve &` で起動 |
| command not found | Ollama 未導入 | `bash wsl/lib/40-ollama.sh` を再実行（`curl -fsSL https://ollama.com/install.sh \| sh`） |
| GPU を使わない | NVIDIA ドライバ未認識 | WSL 内で `nvidia-smi` が通るか確認。通らなければ Windows 側ドライバを更新 |

## Telegram bot が応答しない

1. `tmux attach -t openclaw-system` で OpenClaw のログを見る
2. トークンを誤って登録した場合は `~/.openclaw/openclaw.json` を編集
3. ネット切れ → Tailscale / 物理回線確認

## Claude Code が「セッション切れ」

```bash
claude
```
で再ログイン。長期未使用で OAuth リフレッシュ切れ。

## tmux 自動起動が効かない

- `~/.bashrc` 末尾の `# >>> local-ai-stack autostart >>>` ブロックがあるか確認
- WSL2 を bash 以外（zsh など）で運用している場合、`.zshrc` に同じスニペットを追加

## モデルロード時に GPU メモリ不足

- 軽いモデルへ：`ollama pull gemma4:e2b`（7.2GB の軽量版）
- 量子化レベルを下げる：`ollama pull <model>:q4_k_s`（精度は落ちる）

## アンインストール

```bash
# クローンしたディレクトリ内で（WSL: wsl/ / macOS: mac/）
bash wsl/uninstall.sh   # または bash mac/uninstall.sh
```

完全に元に戻す場合は WSL2 ディストロごと削除：

```powershell
wsl --unregister Ubuntu-24.04
```
