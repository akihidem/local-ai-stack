# shellcheck shell=bash
# このファイルは ~/.zshrc に追記されるスニペット（shebang なし / macOS / zsh）
# Apple Silicon の Homebrew を PATH に通す
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
export PATH="$HOME/.npm-global/bin:$PATH"

# Ollama は Mac 上でネイティブ稼働（localhost:11434 固定）
export OLLAMA_HOST="http://localhost:11434"
# brew services の ollama が無い環境向けの保険：応答しなければ serve を起動
if command -v ollama >/dev/null 2>&1 && \
   ! curl -fsS --max-time 2 "$OLLAMA_HOST/api/tags" >/dev/null 2>&1; then
  nohup ollama serve >/tmp/ollama-serve.log 2>&1 &
fi

if ! tmux has-session -t openclaw-system 2>/dev/null; then
  tmux new-session -d -s openclaw-system
  tmux send-keys -t openclaw-system "export PATH=\"$HOME/.npm-global/bin:\$PATH\" && openclaw gateway" Enter
fi
if ! tmux has-session -t claude 2>/dev/null; then
  tmux new-session -d -s claude
fi

[ -f "$HOME/.openclaw/completions/openclaw.zsh" ] && \
  source "$HOME/.openclaw/completions/openclaw.zsh"
