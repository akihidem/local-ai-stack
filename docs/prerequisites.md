# 動作要件

本パッケージは **Windows 11 + WSL2** または **macOS (Apple Silicon)** に対応。

## 必須（Windows + WSL2）

| 項目 | 最低 | 推奨 |
|---|---|---|
| OS | Windows 11 | Windows 11 (最新) |
| GPU | NVIDIA GeForce / Quadro VRAM 8GB | VRAM 12GB 以上 |
| RAM | 16 GB | 32 GB |
| ストレージ空き | 30 GB | 50 GB（モデル増加分） |
| ネット | 30 Mbps 以上（モデル DL 時） | 100 Mbps |

## 必須（macOS）

| 項目 | 最低 | 推奨 |
|---|---|---|
| チップ | Apple Silicon (M1) | M2 Pro / M3 / M4 以降 |
| RAM (unified) | 16 GB | 32 GB 以上 |
| ストレージ空き | 30 GB | 50 GB（モデル増加分） |
| ネット | 30 Mbps 以上（モデル DL 時） | 100 Mbps |

GPU は Apple の Metal が自動で使われるため、ドライバ等の追加導入は不要。
unified memory のため RAM が大きいほど大きなモデルを GPU に載せられる。

## 不可

- VRAM 4GB 以下の NVIDIA GPU（量子化 7B モデルすら厳しい）
- WSL2 を有効化できない Home Edition の古いビルド
- AMD GPU（Ollama の GPU サポートが限定的、現時点では非対応扱いとする）
- **Intel Mac**（GPU 加速が効かずローカル LLM に不向きなため非対応）
- Linux 単体（Windows + WSL2 または macOS のみ。別途検討）

> **Ollama について**: Windows 側へのインストールは不要です。`setup.sh` が WSL2 内に
> Ollama を導入・起動します。GPU は Windows の NVIDIA ドライバ経由で WSL から利用されるため、
> 必須なのは「最新の NVIDIA ドライバ」だけです（CUDA toolkit の手動導入は不要）。

## 用意するアカウント

| サービス | 用途 | 料金 | 必須/任意 |
|---|---|---|---|
| Anthropic | Claude Code 認証 | 従量課金 | 必須 |
| Tailscale | 外出先からの VPN | 無料プランで可 | 必須 |
| Telegram | bot 経由でメッセージ | 無料 | 必須 |
| GitHub | コード同期（任意） | 無料 | 任意 |

## 月額ランニングコストの目安

- Anthropic API: 用途次第。ライト利用で月 ¥500〜¥3000、ヘビーで ¥1〜2万
- Tailscale: 個人 3 デバイスまで無料
- Telegram: 無料
- 電気代: PC 常時起動で月 ¥1500〜¥3000 程度
