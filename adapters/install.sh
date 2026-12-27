#!/usr/bin/env bash
# Install one shared Agent Skill for OpenCode and Antigravity.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$ROOT/portable/shorts"
TARGET="$HOME/.agents/skills/shorts"

[[ -f "$SOURCE/SKILL.md" ]] || { echo "Missing portable/shorts/SKILL.md" >&2; exit 1; }

mkdir -p "$TARGET"/{references,scripts,remotion}
cp "$SOURCE/SKILL.md" "$TARGET/SKILL.md"
cp "$ROOT"/references/*.md "$TARGET/references/"
cp "$ROOT"/scripts/*.sh "$ROOT"/scripts/*.py "$TARGET/scripts/"
cp "$ROOT/setup.sh" "$TARGET/setup.sh"
cp "$ROOT"/remotion/package.json "$ROOT"/remotion/package-lock.json "$ROOT"/remotion/remotion.config.ts "$ROOT"/remotion/tsconfig.json "$ROOT"/remotion/render.mjs "$TARGET/remotion/"
cp -R "$ROOT/remotion/src" "$TARGET/remotion/"
if [[ -d "$ROOT/remotion/public" ]]; then
  cp -R "$ROOT/remotion/public" "$TARGET/remotion/"
fi
chmod +x "$TARGET"/scripts/*.sh "$TARGET"/scripts/*.py "$TARGET/setup.sh"

echo "Installed shared skill: $TARGET"
echo "OpenCode discovers ~/.agents/skills automatically."
echo "Antigravity discovers ~/.agents/skills automatically."
echo "Restart/reload both apps or start a new agent session."
echo "Run dependencies setup once when ready: bash '$TARGET/setup.sh'"
