#!/usr/bin/env zsh
# claudeenv - Claude Code environment manager
# Usage: claudeenv use <env> | save <env> | list | current

CLAUDEENV_DIR="${CLAUDEENV_DIR:-$HOME/.claudeenv}"

# Load global config
if [[ -f "$CLAUDEENV_DIR/config" ]]; then
  source "$CLAUDEENV_DIR/config"
fi

claudeenv() {
  local cmd="$1"
  local env="$2"

  case "$cmd" in
    use)
      if [[ -z "$env" ]]; then
        echo "Usage: claudeenv use <env>"
        echo "Available: $(ls "$CLAUDEENV_DIR/envs/" 2>/dev/null | tr '\n' ' ')"
        return 1
      fi
      if [[ ! -d "$CLAUDEENV_DIR/envs/$env" ]]; then
        echo "Unknown environment: $env"
        echo "Available: $(ls "$CLAUDEENV_DIR/envs/" 2>/dev/null | tr '\n' ' ')"
        return 1
      fi

      # Swap ~/.claude directory
      rm -rf ~/.claude
      cp -a "$CLAUDEENV_DIR/envs/$env/claude" ~/.claude

      # Swap ~/.claude.json
      cp -f "$CLAUDEENV_DIR/envs/$env/claude.json" ~/.claude.json

      # Source per-env hook if present
      if [[ -f "$CLAUDEENV_DIR/envs/$env/env.sh" ]]; then
        source "$CLAUDEENV_DIR/envs/$env/env.sh"
      fi

      # Record active environment
      echo "$env" > "$CLAUDEENV_DIR/current"

      echo "Switched to $env"
      ;;

    save)
      if [[ -z "$env" ]]; then
        echo "Usage: claudeenv save <env>"
        return 1
      fi
      if [[ ! -d "$CLAUDEENV_DIR/envs/$env" ]]; then
        echo "Unknown environment: $env"
        return 1
      fi

      rm -rf "$CLAUDEENV_DIR/envs/$env/claude"
      cp -a ~/.claude "$CLAUDEENV_DIR/envs/$env/claude"
      cp -f ~/.claude.json "$CLAUDEENV_DIR/envs/$env/claude.json"

      echo "Saved current config as $env gold"
      ;;

    list)
      local cur="$(claudeenv current 2>/dev/null)"
      echo "Available environments:"
      for e in "$CLAUDEENV_DIR"/envs/*/; do
        local name="$(basename "$e")"
        if [[ "$name" == "$cur" ]]; then
          echo "  * $name"
        else
          echo "    $name"
        fi
      done
      ;;

    current)
      if [[ -f "$CLAUDEENV_DIR/current" ]]; then
        cat "$CLAUDEENV_DIR/current"
      else
        echo "(unknown)"
      fi
      ;;

    *)
      echo "claudeenv - Claude Code environment manager"
      echo ""
      echo "Usage: claudeenv <command> [env]"
      echo ""
      echo "Commands:"
      echo "  use <env>    Switch to an environment"
      echo "  save <env>   Save current config as gold for an environment"
      echo "  list         List available environments"
      echo "  current      Show active environment"
      ;;
  esac
}
