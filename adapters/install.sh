#!/usr/bin/env bash
# Install the portable Shorts skill for OpenCode and Antigravity,
# and package a complete skill folder for Claude Desktop upload.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$ROOT/portable/shorts"
[[ -f "$SOURCE/SKILL.md" ]] || { echo "Missing portable/shorts/SKILL.md" >&2; exit 1; }

install_skill() {
  local target="$1"
  mkdir -p "$target"/{references,scripts,remotion}
  cp "$SOURCE/SKILL.md" "$target/SKILL.md"
  cp "$ROOT"/references/*.md "$target/references/"
  cp "$ROOT"/scripts/*.sh "$ROOT"/scripts/*.py "$target/scripts/"
  cp "$ROOT"/remotion/package.json "$ROOT"/remotion/package-lock.json "$ROOT"/remotion/remotion.config.ts "$ROOT"/remotion/tsconfig.json "$ROOT"/remotion/render.mjs "$target/remotion/"
  cp -R "$ROOT/remotion/src" "$ROOT/remotion/public" "$target/remotion/"
  chmod +x "$target"/scripts/*.sh "$target"/scripts/*.py
}

install_skill "$HOME/.opencode/skills/shorts"
install_skill "$HOME/.agents/skills/shorts"

mkdir -p "$ROOT/dist"
STAGING="$(mktemp -d)"
trap 'rm -rf "$STAGING"' EXIT
install_skill "$STAGING/shorts"
if command -v zip >/dev/null 2>&1; then
  (cd "$STAGING" && zip -qr "$ROOT/dist/claude-desktop-shorts.zip" shorts)
else
  echo "The 'zip' utility is required to package the Claude Desktop skill." >&2
  exit 1
fi

echo "Installed OpenCode skill: $HOME/.opencode/skills/shorts"
echo "Installed Antigravity skill: $HOME/.agents/skills/shorts"
echo "Claude Desktop package: $ROOT/dist/claude-desktop-shorts.zip"
echo "IMPORTANT: uploading the skill does not grant local shell/filesystem access."
echo "Claude Desktop still needs a trusted local MCP bridge for local video processing."
