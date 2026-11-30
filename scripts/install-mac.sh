#!/usr/bin/env bash
set -euo pipefail

# One-click macOS / Linux installer for codex-sol and codex-gc CLI wrappers.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${HOME}/.local/bin"

mkdir -p "${BIN_DIR}"
chmod +x "${SCRIPT_DIR}/codex-sol.py" "${SCRIPT_DIR}/codex-gc.py"

ln -sf "${SCRIPT_DIR}/codex-sol.py" "${BIN_DIR}/codex-sol"
ln -sf "${SCRIPT_DIR}/codex-gc.py" "${BIN_DIR}/codex-gc"

echo "[OK] Installed symlinks:"
echo "  ${BIN_DIR}/codex-sol -> ${SCRIPT_DIR}/codex-sol.py"
echo "  ${BIN_DIR}/codex-gc  -> ${SCRIPT_DIR}/codex-gc.py"

if [[ ":${PATH}:" != *":${BIN_DIR}:"* ]]; then
  echo ""
  echo "[TIP] Add ~/.local/bin to your shell PATH (e.g. ~/.zshrc):"
  echo '  export PATH="$HOME/.local/bin:$PATH"'
fi

echo ""
echo "[CHECK] Testing Python 3 and Codex CLI:"
python3 --version
if command -v codex >/dev/null 2>&1; then
  codex --version
  codex login status || true
elif [[ -x "/Applications/Codex.app/Contents/Resources/codex" ]]; then
  "/Applications/Codex.app/Contents/Resources/codex" --version
  "/Applications/Codex.app/Contents/Resources/codex" login status || true
else
  echo "[WARN] Codex CLI not found yet. Install via: npm i -g @openai/codex  (or install Codex Desktop app) and run: codex login"
fi
