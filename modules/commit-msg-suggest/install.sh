#!/bin/sh
set -eu

for dir in "$HOME/usr/bin" "$HOME/.opencode/bin"; do
  case ":$PATH:" in 
    *":$dir:"*) ;;
    *) PATH="$dir:$PATH" ;;
  esac 
done

export PATH

install_opencode() {
  if command -v opencode >/dev/null 2>&1; then
    return 0
  fi
  curl -fsSL https://opencode.ai/v2/install | sh
}

install_opencode

REPO_RAW="https://raw.githubusercontent.com/Samxx97/dotmodules/main"
MOD_DIR="$REPO_RAW/modules/commit-msg-suggest"

TARGET_REPO="${1:-.}"
HOOKS_DIR="$TARGET_REPO/.git/hooks"

if [ ! -d "$HOOKS_DIR" ]; then
  echo "Not a git repository (missing .git/hooks): $TARGET_REPO" >&2
  exit 1
fi

mkdir -p "$HOOKS_DIR"

echo "Fetching from $MOD_DIR.."
curl -LSsf "$MOD_DIR/prepare-commit-message.sh" -o "$HOOKS_DIR/prepare-commit-message.sh"
chmod +x "$HOOKS_DIR/prepare-commit-message.sh"

echo "Installed prepare-commit-msg into $HOOK_DIR"
