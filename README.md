# claudeenv

Simple environment switcher for [Claude Code](https://docs.anthropic.com/en/docs/claude-code). Inspired by [tfenv](https://github.com/tfutils/tfenv).

Manages switching between multiple Claude Code configurations (e.g., work account vs. personal account) by swapping `~/.claude/` and `~/.claude.json` from pre-saved "gold" snapshots. Each environment can have its own auth, MCP servers, agents, and shell hooks.

## Install

1. Clone the repo:

```
git clone <repo-url> ~/claudeenv
```

2. Create the runtime directory:

```
mkdir -p ~/.claudeenv/envs
```

3. Add to `~/.zshrc`:

```zsh
source ~/claudeenv/claudeenv.sh
```

4. Reload your shell:

```
source ~/.zshrc
```

## Quick start

Set up Claude Code the way you want for a profile, then save it:

```
mkdir -p ~/.claudeenv/envs/profile1/claude
claudeenv save profile1
```

Repeat for a second profile:

```
mkdir -p ~/.claudeenv/envs/profile2/claude
# ... configure Claude Code differently ...
claudeenv save profile2
```

Switch between them:

```
claudeenv use profile1
claudeenv use profile2
```

## Usage

```
claudeenv use <env>       # Switch to an environment
claudeenv save <env>      # Save current live config as gold for an environment
claudeenv list            # List available environments (* = active)
claudeenv current         # Print the active environment name
```

## What it swaps

On `claudeenv use <env>`:

1. Replaces `~/.claude/` from the gold snapshot
2. Replaces `~/.claude.json` from the gold snapshot
3. Sources `~/.claudeenv/envs/<env>/env.sh` if present (for env vars, aliases, etc.)
4. Records the active environment in `~/.claudeenv/current`

On `claudeenv save <env>`:

1. Copies `~/.claude/` to the gold snapshot
2. Copies `~/.claude.json` to the gold snapshot

## Per-environment hooks

Each environment can have an optional `env.sh` hook that runs on `claudeenv use`. Use this to set or unset environment variables, define aliases, or run any setup needed for that profile.

Example `~/.claudeenv/envs/profile1/env.sh`:

```bash
export ANTHROPIC_API_KEY="sk-ant-..."
```

Example `~/.claudeenv/envs/profile2/env.sh`:

```bash
unset ANTHROPIC_API_KEY
export SOME_OTHER_AUTH_TOKEN="..."
```

## Global config

`~/.claudeenv/config` is sourced on shell startup. Use it for shared secrets, aliases, or variables referenced by `env.sh` hooks.

Example `~/.claudeenv/config`:

```bash
CLAUDEENV_API_KEY_PROFILE1="sk-ant-..."
alias claude='/opt/homebrew/bin/claude'
```

## Directory layout

Tool source and runtime data are separated (like tfenv):

```
~/claudeenv/                      # Tool (source-controlled)
├── claudeenv.sh                  # Shell function (sourced by .zshrc)
├── .gitignore
└── README.md

~/.claudeenv/                     # Runtime data (not source-controlled)
├── config                        # Global config (secrets, aliases)
├── current                       # Active environment name
└── envs/
    ├── profile1/
    │   ├── claude.json           # Gold ~/.claude.json
    │   ├── claude/               # Gold ~/.claude/ directory
    │   │   ├── agents/
    │   │   ├── commands/
    │   │   └── ...
    │   └── env.sh                # Hook sourced on `use` (optional)
    └── profile2/
        ├── claude.json
        ├── claude/
        └── env.sh
```

## Adding a new environment

1. Create the directory: `mkdir -p ~/.claudeenv/envs/<name>/claude`
2. Set up Claude Code with the desired configuration.
3. Run `claudeenv save <name>`.
4. Optionally create `~/.claudeenv/envs/<name>/env.sh` for env var management.

## Notes

- Do NOT run `claudeenv use` while Claude Code is running — it will corrupt the active session.
- Secrets belong in `~/.claudeenv/config` or per-env `env.sh` files, not in the repo.
- Gold snapshots live in `~/.claudeenv/` to keep secrets and session data out of source control.
