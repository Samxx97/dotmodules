#!/usr/bin/env bash
set -euo pipefail

COMMIT_MSG_FILE="$1"
COMMIT_SOURCE="${2:-}"

# Skip if amending, merging, squashing, or using a template/message file
case "$COMMIT_SOURCE" in
  message|template|merge|squash|commit)
    exit 0
    ;;
esac

# Skip if the message file already has non-comment content
if grep -qvE '^\s*(#|$)' "$COMMIT_MSG_FILE" 2>/dev/null; then
  exit 0
fi

DIFF="$(git diff --cached --no-color)"
if [ -z "$DIFF" ]; then
  exit 0
fi

# Truncate very large diffs so small/local models don't choke
MAX_CHARS=24000
if [ "${#DIFF}" -gt "$MAX_CHARS" ]; then
  DIFF="${DIFF:0:MAX_CHARS}
... [diff truncated at ${MAX_CHARS} chars] ..."
fi

PROMPT='You are a git commit assistant. Analyze the staged git diff and suggest 4 distinct, concise commit message options following Conventional Commits (feat, fix, refactor, chore, docs, test, perf, build).
Rules:
- Give 4 options numbered 1) to 4), varying in conciseness or focus (e.g., concise one-liner, scoped conventional commit, slightly more descriptive).
- Use imperative mood and keep subject lines clear and under 72 characters.
- Do not wrap the whole response in markdown code fences or add filler intros/outros.'

TMP_DIFF="$(mktemp /tmp/git-staged-diff.XXXXXX)"
trap 'rm -f "$TMP_DIFF"' EXIT
printf '%s\n' "$DIFF" > "$TMP_DIFF"

SUGGESTIONS=""

# Primary: OpenCode CLI (uses your configured free/local model in opencode)
if command -v opencode >/dev/null 2>&1; then
  SUGGESTIONS="$(opencode run -f "$TMP_DIFF" "$PROMPT" 2>/dev/null || true)"
fi

# Fallback: Local Ollama server if opencode returned nothing
if [ -z "$SUGGESTIONS" ] && command -v curl >/dev/null 2>&1; then
  OLLAMA_MODEL="${GIT_COMMIT_OLLAMA_MODEL:-qwen2.5:7b-instruct}"
  PAYLOAD="$(jq -nc --arg model "$OLLAMA_MODEL" --arg prompt "$PROMPT" --arg diff "$DIFF" '{
    model: $model,
    stream: false,
    prompt: ($prompt + "\n\nStaged diff:\n" + $diff)
  }' 2>/dev/null || true)"

  if [ -n "$PAYLOAD" ]; then
    SUGGESTIONS="$(curl -sf http://localhost:11434/api/generate -d "$PAYLOAD" | jq -r '.response // empty' 2>/dev/null || true)"
  fi
fi

if [ -n "$SUGGESTIONS" ] && [ -e /dev/tty ]; then
  {
    printf '\n=== Suggested Commit Messages ===\n'
    printf '%s\n' "$SUGGESTIONS"
    printf '=================================\n\n'
  } > /dev/tty
fi

exit 0