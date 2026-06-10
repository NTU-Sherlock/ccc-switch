---
name: ccc-switch
description: Set up and use the ccc multi-account AI agent switcher. Handles account setup, relay between Claude Code and Codex accounts when quota is hit, and smart session resume. Trigger words: ccc, account switch, multi-account, second claude account, codex accounts, quota relay, session resume across accounts.
---

# ccc-switch Skill

This skill guides setup and use of the ccc multi-account AI agent switcher.

## When to use this skill

- User wants to set up a second Claude Code or Codex account
- User hit a quota/rate limit and wants to switch accounts
- User wants to resume a conversation from another account
- User asks about `ccc`, `ccc-relay-smart`, or the status line

---

## Setup flow

### Step 1 — Install

```bash
git clone https://github.com/YOUR_USERNAME/ccc-switch.git ~/.ccc-switch
cd ~/.ccc-switch && bash install.sh
source ~/.zshrc
```

### Step 2 — Add a second Claude Code account

```bash
mkdir -p ~/.claude-2
CLAUDE_CONFIG_DIR=~/.claude-2 claude
# Log in when prompted, then exit
```

Add to `~/.zshrc`:
```bash
export CLAUDE_CONFIG_DIR_2=~/.claude-2
```

### Step 3 — Add Codex accounts (optional)

```bash
# Account 1 (server)
mkdir -p ~/.codex-homes/server
CODEX_HOME=~/.codex-homes/server codex login --device-auth

# Account 2 (client)
mkdir -p ~/.codex-homes/client
CODEX_HOME=~/.codex-homes/client codex login --device-auth
```

---

## Daily usage

| What you want | How |
|---------------|-----|
| Open agent picker | Type `ccc` |
| Relay session when quota hit | `q` to exit → `Alt+R` → `y` |
| Manual Claude 1↔2 relay | `ccc` → "Claude 接力" |
| Manual Codex server↔client relay | `ccc` → "Codex 接力" |
| Sync account 2 settings | `ccc-mirror-config` |

---

## Troubleshooting

**`ccc` opens but picks nothing / silent exit:**
Token expired. Run: `CODEX_HOME=~/.codex-homes/server codex login --device-auth`

The `ccc` script now detects token expiry automatically and prompts for re-auth.

**"unbound variable" errors:**
Make sure `CCC_LIB_DIR` is set (run `install.sh` or add manually to `.zshrc`).

**`Alt+R` does nothing:**
Check that `source ~/.zshrc` was run after install.

---

## Environment variables

| Variable | Default | Purpose |
|----------|---------|---------|
| `CLAUDE_CONFIG_DIR_2` | `~/.claude-2` | Second Claude account |
| `CODEX_ACCOUNT_HOMES_DIR` | `~/.codex-homes` | Codex homes parent |
| `CCC_LIB_DIR` | `~/.ccc-switch/lib` | Bundled JS library path |
