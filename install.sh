#!/usr/bin/env bash
# install.sh — ccc-switch installer
# Installs scripts to ~/bin (or ~/.local/bin), sets up Alt+R keybinding in ~/.zshrc

set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
SCRIPTS_DIR="$REPO_DIR/scripts"

# ── Determine install directory ───────────────────────────────────────────────

if echo "$PATH" | tr ':' '\n' | grep -qx "$HOME/bin"; then
  BIN_DIR="$HOME/bin"
elif echo "$PATH" | tr ':' '\n' | grep -qx "$HOME/.local/bin"; then
  BIN_DIR="$HOME/.local/bin"
else
  BIN_DIR="$HOME/bin"
  echo "Note: $BIN_DIR is not in PATH. Adding it to ~/.zshrc..."
fi

mkdir -p "$BIN_DIR"

# ── Install scripts ───────────────────────────────────────────────────────────

echo "Installing scripts to $BIN_DIR ..."
for script in ccc ccc-resume2 ccc-codex-resume ccc-relay-smart ccc-mirror-config; do
  src="$SCRIPTS_DIR/$script"
  dst="$BIN_DIR/$script"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "  ✓ $script (already linked)"
  else
    ln -sf "$src" "$dst"
    chmod +x "$src"
    echo "  🔗 $script → $src"
  fi
done

# ── Write CCC_LIB_DIR to .zshrc ───────────────────────────────────────────────

ZSHRC="$HOME/.zshrc"
LIB_LINE="export CCC_LIB_DIR=\"$REPO_DIR/lib\""

if grep -qF "CCC_LIB_DIR" "$ZSHRC" 2>/dev/null; then
  # Update existing line
  sed -i.bak "s|export CCC_LIB_DIR=.*|$LIB_LINE|" "$ZSHRC"
  echo ""
  echo "Updated CCC_LIB_DIR in $ZSHRC"
else
  echo "" >> "$ZSHRC"
  echo "# ccc-switch" >> "$ZSHRC"
  echo "$LIB_LINE" >> "$ZSHRC"
  echo "" >> "$ZSHRC"
  echo "Added CCC_LIB_DIR to $ZSHRC"
fi

# Ensure bin dir is in PATH
if ! grep -qF "$BIN_DIR" "$ZSHRC" 2>/dev/null; then
  echo "export PATH=\"$BIN_DIR:\$PATH\"" >> "$ZSHRC"
  echo "Added $BIN_DIR to PATH in $ZSHRC"
fi

# ── Alt+R keybinding ──────────────────────────────────────────────────────────

if grep -qF "_ccc_relay_widget" "$ZSHRC" 2>/dev/null; then
  echo "Alt+R keybinding already present, skipping."
else
  cat >> "$ZSHRC" << 'EOF'

# Alt+R → one-key AI session relay (ccc-relay-smart)
_ccc_relay_widget() {
  BUFFER="ccc-relay-smart"
  zle accept-line
}
zle -N _ccc_relay_widget
bindkey '^[r' _ccc_relay_widget
EOF
  echo "Added Alt+R keybinding to $ZSHRC"
fi

# ── Done ──────────────────────────────────────────────────────────────────────

echo ""
echo "✅ ccc-switch installed!"
echo ""
echo "Next steps:"
echo "  1. Run:  source ~/.zshrc"
echo "  2. Set up accounts (see README.md)"
echo "  3. Type 'ccc' to open the agent picker"
echo "  4. Press Alt+R to relay a session when quota is hit"
