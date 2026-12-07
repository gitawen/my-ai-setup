#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  bash scripts/install.sh [options]

Options:
  -t, --target <target>   Target tool(s): all (default), antigravity, claude, agents.
                          May be repeated or comma-separated (e.g. --target antigravity,claude).
  -p, --project <dir>     Install into a specific project directory instead of $HOME.
      --copy              Copy files instead of creating a symlink.
      --force             Replace existing destinations that differ from the source.
      --uninstall         Remove installed myaisetup skill from the selected targets.
      --dry-run           Show planned actions without modifying the filesystem.
  -h, --help              Show this help message and exit.

Target paths:
  Global (default):
    antigravity  -> $HOME/.gemini/config/skills/myaisetup
    claude       -> $HOME/.claude/skills/myaisetup
    agents       -> $HOME/.agents/skills/myaisetup

  Project-local (--project <dir>):
    antigravity  -> <dir>/.agents/skills/myaisetup
    claude       -> <dir>/.claude/skills/myaisetup
    agents       -> <dir>/.agents/skills/myaisetup

Examples:
  bash scripts/install.sh
  bash scripts/install.sh --target antigravity,claude
  bash scripts/install.sh --project /path/to/project --target antigravity
  bash scripts/install.sh --copy --force
  bash scripts/install.sh --uninstall
EOF
}

resolve_link_target() {
  local link_path="$1"
  local raw_target
  raw_target="$(readlink "$link_path")" || return 1
  if [[ "$raw_target" != /* ]]; then
    raw_target="$(dirname -- "$link_path")/$raw_target"
  fi
  if [[ -d "$raw_target" ]]; then
    (cd -P -- "$raw_target" && pwd -P)
  else
    printf '%s\n' "${raw_target%/}"
  fi
}

remove_existing_target() {
  local path="$1"
  if [[ -L "$path" ]]; then
    rm -f -- "$path"
  elif [[ -d "$path" ]]; then
    rm -rf -- "$path"
  elif [[ -e "$path" ]]; then
    rm -f -- "$path"
  fi
}

RAW_TARGETS=()
PROJECT_INPUT=""
COPY_MODE=0
FORCE=0
UNINSTALL=0
DRY_RUN=0

while (($# > 0)); do
  case "$1" in
    -t|--target)
      (($# >= 2)) || { echo "Error: $1 requires an argument" >&2; exit 1; }
      RAW_TARGETS+=("$2")
      shift 2
      ;;
    --target=*)
      RAW_TARGETS+=("${1#*=}")
      shift
      ;;
    -p|--project)
      (($# >= 2)) || { echo "Error: $1 requires an argument" >&2; exit 1; }
      PROJECT_INPUT="$2"
      shift 2
      ;;
    --project=*)
      PROJECT_INPUT="${1#*=}"
      shift
      ;;
    --copy)
      COPY_MODE=1
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    --uninstall)
      UNINSTALL=1
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown option '$1'" >&2
      echo "Run with --help for usage." >&2
      exit 1
      ;;
  esac
done

if ((${#RAW_TARGETS[@]} == 0)); then
  RAW_TARGETS=("all")
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
SOURCE_DIR="$REPO_ROOT/skills/myaisetup"

if [[ ! -d "$SOURCE_DIR" || ! -f "$SOURCE_DIR/SKILL.md" ]]; then
  echo "Error: skill source directory not found or missing SKILL.md: $SOURCE_DIR" >&2
  exit 1
fi
SOURCE_CANON="$(cd -P -- "$SOURCE_DIR" && pwd -P)"

EXPANDED_TARGETS=()
for entry in "${RAW_TARGETS[@]}"; do
  IFS=',' read -r -a parts <<< "$entry"
  for part in "${parts[@]}"; do
    part="${part//[[:space:]]/}"
    [[ -n "$part" ]] || continue
    case "$part" in
      all)
        EXPANDED_TARGETS+=("antigravity" "claude" "agents")
        ;;
      antigravity|claude|agents)
        EXPANDED_TARGETS+=("$part")
        ;;
      *)
        echo "Error: unknown target '$part'. Valid targets: all, antigravity, claude, agents." >&2
        exit 1
        ;;
    esac
  done
done

if ((${#EXPANDED_TARGETS[@]} == 0)); then
  echo "Error: no valid targets specified. Valid targets: all, antigravity, claude, agents." >&2
  exit 1
fi

PROJECT_DIR=""
if [[ -n "$PROJECT_INPUT" ]]; then
  if [[ ! -d "$PROJECT_INPUT" ]]; then
    echo "Error: project directory does not exist: $PROJECT_INPUT" >&2
    exit 1
  fi
  PROJECT_DIR="$(cd -- "$PROJECT_INPUT" && pwd)"
fi

DESTINATIONS=()
add_destination() {
  local candidate="$1" existing
  for existing in "${DESTINATIONS[@]+"${DESTINATIONS[@]}"}"; do
    if [[ "$existing" == "$candidate" ]]; then
      return 0
    fi
  done
  DESTINATIONS+=("$candidate")
}

for target_name in "${EXPANDED_TARGETS[@]}"; do
  if [[ -n "$PROJECT_DIR" ]]; then
    case "$target_name" in
      antigravity|agents) add_destination "$PROJECT_DIR/.agents/skills/myaisetup" ;;
      claude)             add_destination "$PROJECT_DIR/.claude/skills/myaisetup" ;;
    esac
  else
    case "$target_name" in
      antigravity) add_destination "$HOME/.gemini/config/skills/myaisetup" ;;
      claude)      add_destination "$HOME/.claude/skills/myaisetup" ;;
      agents)      add_destination "$HOME/.agents/skills/myaisetup" ;;
    esac
  fi
done

had_skipped=0
installed_any=0

for dest in "${DESTINATIONS[@]}"; do
  if ((UNINSTALL)); then
    if [[ ! -L "$dest" && ! -e "$dest" ]]; then
      printf 'not installed: %s\n' "$dest"
      continue
    fi
    if ((DRY_RUN)); then
      printf '[dry-run] would remove: %s\n' "$dest"
      continue
    fi
    remove_existing_target "$dest"
    printf 'removed: %s\n' "$dest"
    continue
  fi

  if [[ -L "$dest" || -e "$dest" ]]; then
    if ((COPY_MODE == 0)) && [[ -L "$dest" ]]; then
      current_target="$(resolve_link_target "$dest" || true)"
      if [[ -n "$current_target" && ( "$current_target" == "$SOURCE_DIR" || "$current_target" == "$SOURCE_CANON" ) ]]; then
        printf 'already linked: %s -> %s\n' "$dest" "$SOURCE_DIR"
        installed_any=1
        continue
      fi
    fi

    if ((FORCE == 0)); then
      printf 'warning: skipped (already exists; re-run with --force to replace): %s\n' "$dest" >&2
      had_skipped=1
      continue
    fi

    if ((DRY_RUN)); then
      printf '[dry-run] would replace: %s\n' "$dest"
    else
      remove_existing_target "$dest"
    fi
  fi

  parent_dir="$(dirname -- "$dest")"
  if ((DRY_RUN)); then
    if ((COPY_MODE)); then
      printf '[dry-run] would copy: %s -> %s\n' "$SOURCE_DIR" "$dest"
    else
      printf '[dry-run] would link: %s -> %s\n' "$dest" "$SOURCE_DIR"
    fi
    continue
  fi

  mkdir -p -- "$parent_dir"
  if ((COPY_MODE)); then
    cp -R -- "$SOURCE_DIR" "$dest"
    printf 'copied: %s -> %s\n' "$SOURCE_DIR" "$dest"
    installed_any=1
  else
    ln -s -- "$SOURCE_DIR" "$dest"
    printf 'linked: %s -> %s\n' "$dest" "$SOURCE_DIR"
    installed_any=1
  fi
done

if ((UNINSTALL == 0 && DRY_RUN == 0 && installed_any == 1)); then
  printf '\nNext: start a new agent session in your target project and tell the agent: "Run the myaisetup skill to configure this project."\n'
fi

if ((had_skipped)); then
  printf 'Some destinations were skipped because they already exist. Re-run with --force to replace them.\n'
fi
