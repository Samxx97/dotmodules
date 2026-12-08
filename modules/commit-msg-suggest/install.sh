#!/bin/sh
set -eu

REPO_RAW="https://raw.githubusercontent.com/Samxx97/dotmodules/main"
MOD_DIR="$REPO_RAW/modules/commit-msg-suggest"

TARGET_REPO="${1:-.}"
HOOKS_DIR="$TARGET_REPO/.git/hooks"

if [ ! -d "$HOOKS_DIR" ]; then
  echo "Not a git repository (missing .git/hooks): $TARGET_REPO" >&2
  exit 1
fi

mkdir -p "$HOOKS_DIR"
curl -LSsf "$MOD_DIR/prepare-commit-message" -o "$HOOKS_DIR/prepare-commit-message"
chmod +x "$HOOKS_DIR/prepare-commit-message"

echo "Installed prepare-commit-msg into $HOOK_DIR"
