#!/usr/bin/env bash
# Install the portable Shorts skill for OpenCode and Antigravity,
# and package it for upload as a Claude Desktop custom skill.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$ROOT/portable/shorts"
[[ -f "$SOURCE/SKILL.md" ]] || { echo "Missing portable/shorts/SKILL.md" >&2; exit 1; }

install_skill() {
  local target="$1"
  mkdir -p "$target"
  cp "$SOURCE/SKILL.md" "$target/SKILL.md"
  mkdir -p "$target/references" "$target/scripts" "$target/remotion"
  cp "$ROOT"/references/*.md "$target/references/"
  cp "$ROOT"/scripts/*.sh "$ROOT"/scripts/*.py "$target/scripts/"
  cp "$ROOT"/remotion/package.json "$ROOT"/remotion/package-lock.json "$ROOT"/remotion/*.mjs "$ROOT"/remotion/*.ts "$target/remotion/" 2>/dev/null || true
  cp -R "$ROOT/remotion/src" "$target/remotion/"
  cp -R "$ROOT/remotion/public" "$target/remotion/"
}

install_skill "$HOME/.opencode/skills/shorts"
install_skill "$HOME/.agents/skills/shorts"

mkdir -p "$ROOT/dist"
if command -v zip >/dev/null 2>&1; then
  (cd "$ROOT/portable" && zip -qr "$ROOT/dist/claude-desktop-shorts.zip" shorts)
else
  echo "The 'zip' utility is required to package the Claude Desktop skill." >&2
  exit 1
fi

echo "Installed OpenCode skill: $HOME/.opencode/skills/shorts"
echo "Installed Antigravity skill: $HOME/.agents/skills/shorts"
echo "Claude Desktop package: $ROOT/dist/claude-desktop-shorts.zip"
echo "Note: local execution/filesystem access in Claude Desktop requires a suitable local MCP connection."
