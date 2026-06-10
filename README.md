# ccc-switch

Multi-account AI agent switcher for terminal power users. Run two Claude Code or Codex accounts simultaneously, switch when one hits its quota, and resume the same conversation on the other — all from a single menu.

## What it does

```
ccc                    # Open agent picker (fzf menu)
Alt + R                # One-key relay: auto-find latest session → switch account → resume
```

When you hit a quota limit in Claude Code or Codex:

**Before:** `q` → type `ccc` → select relay → pick source account → scroll for session → wait  
**After:** `q` → `Alt+R` → `y`

## Requirements

| Tool | Purpose |
|------|---------|
| bash | All scripts |
| [fzf](https://github.com/junegunn/fzf) | Interactive picker UI |
| python3 | JWT token decode, session parsing |
| node ≥ 18 | Codex usage display (optional) |
| [claude](https://claude.ai/code) | Claude Code CLI |
| [codex](https://github.com/openai/codex) | OpenAI Codex CLI (optional) |
| [gemini](https://github.com/google-gemini/gemini-cli) | Gemini CLI (optional) |

## Supported environments

Works in any terminal emulator that runs a login shell:

- **macOS Terminal** (`Terminal.app`)
- **Ghostty**
- **iTerm2**
- **Kitty**, **Alacritty**, **WezTerm**
- Any terminal running **zsh** or **bash**

> Does **not** require tmux. Does **not** work inside browser-based terminals (Claude.ai web, GitHub Codespaces web terminal) because `claude` / `codex` CLIs need a local installation.

Claude Code and Codex each need to be installed and authenticated independently. See their respective setup docs.

## Installation

```bash
git clone https://github.com/YOUR_USERNAME/ccc-switch.git ~/.ccc-switch
cd ~/.ccc-switch
bash install.sh
```

The installer:
1. Symlinks scripts to `~/bin/` (or `~/.local/bin/`)
2. Adds `Alt+R` keybinding to `~/.zshrc`
3. Sets `CCC_LIB_DIR` so the scripts find their bundled library

After install, open a new terminal or run `source ~/.zshrc`.

## Setup: two accounts

### Claude Code

```bash
# Account 1 — default (~/.claude), already logged in
# Account 2 — second directory
mkdir -p ~/.claude-2
CLAUDE_CONFIG_DIR=~/.claude-2 claude   # log in when prompted
```

Add to `~/.zshrc`:
```bash
export CLAUDE_CONFIG_DIR_2=~/.claude-2
```

### Codex

```bash
mkdir -p ~/.codex-homes/server
CODEX_HOME=~/.codex-homes/server codex login --device-auth

mkdir -p ~/.codex-homes/client
CODEX_HOME=~/.codex-homes/client codex login --device-auth
```

> **Important:** Always use `--device-auth` on each machine separately. Never copy `auth.json` between machines — OpenAI will invalidate the token.

## Scripts

| Script | Purpose |
|--------|---------|
| `ccc` | Main fzf picker — opens Claude (1), Claude (2), Codex server/client, Gemini, Antigravity |
| `ccc-resume2` | Manual cross-account Claude resume (bidirectional 1↔2) |
| `ccc-codex-resume` | Manual cross-account Codex resume (server↔client) |
| `ccc-relay-smart` | **Auto-relay**: find most recent session across all accounts, switch with one confirmation |
| `ccc-mirror-config` | Sync Claude account 2 settings from account 1 via symlinks |

## Status line (optional)

A rich two-line Claude Code status bar showing:
- Current account (① ②), model, context usage
- Dual-account 5h/7d quota bars with reset times
- Git branch + dirty state + diff stats

See [`statusline/README.md`](statusline/README.md) for setup.

## Environment variables

| Variable | Default | Purpose |
|----------|---------|---------|
| `CLAUDE_CONFIG_DIR_2` | `~/.claude-2` | Second Claude account directory |
| `CODEX_ACCOUNT_HOMES_DIR` | `~/.codex-homes` | Parent directory for Codex account homes |
| `CCC_LIB_DIR` | `<install-dir>/lib` | Path to bundled JS library |

## License

MIT
