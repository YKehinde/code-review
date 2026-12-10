#!/usr/bin/env bash
# Install the code-review skill for Claude Code, Codex and/or Kiro.
#
# Usage:
#   ./install.sh [--target claude|codex|kiro|all] [--global] [--link] [--dest DIR]
#
# Defaults: --target all, project scope (installs into DIR, default: current directory).
# --global  installs into your home directory instead.
# --link    symlinks instead of copying, so edits in this repo apply immediately.

set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills/code-review"
TARGET="all"
SCOPE="project"
MODE="copy"
DEST="$PWD"

while [ $# -gt 0 ]; do
  case "$1" in
    --target) TARGET="${2:?--target needs a value}"; shift 2 ;;
    --global) SCOPE="global"; shift ;;
    --link)   MODE="link"; shift ;;
    --dest)   DEST="${2:?--dest needs a value}"; shift 2 ;;
    -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

case "$TARGET" in claude|codex|kiro|all) ;; *) echo "Bad --target: $TARGET" >&2; exit 1 ;; esac
[ -f "$SRC/SKILL.md" ] || { echo "Cannot find $SRC/SKILL.md" >&2; exit 1; }

if [ "$SCOPE" = "global" ]; then ROOT="$HOME"; else ROOT="$DEST"; fi

install_into() {
  local dir="$1/code-review"
  mkdir -p "$1"
  if [ -e "$dir" ] || [ -L "$dir" ]; then
    echo "Skipped (already exists, delete it to reinstall): $dir" >&2
    return 0
  fi
  if [ "$MODE" = "link" ]; then ln -s "$SRC" "$dir"; else cp -R "$SRC" "$dir"; fi
  echo "Installed: $dir"
}

[ "$TARGET" = "claude" ] || [ "$TARGET" = "all" ] && install_into "$ROOT/.claude/skills"
[ "$TARGET" = "codex" ]  || [ "$TARGET" = "all" ] && install_into "$ROOT/.agents/skills"
[ "$TARGET" = "kiro" ]   || [ "$TARGET" = "all" ] && install_into "$ROOT/.kiro/skills"
exit 0
