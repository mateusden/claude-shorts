# Agent adapters

The processing engine remains the original `scripts/` + `remotion/` pipeline. The portable instructions live in `portable/shorts/SKILL.md`.

## Compatibility

| Host | Skill format / location | Execution requirements |
|---|---|---|
| Claude Code | Existing root `SKILL.md` and `.claude-plugin/` | Local Bash, Python, Node.js and filesystem |
| OpenCode | `.opencode/skills/shorts/SKILL.md` | Local terminal and filesystem tools |
| Google Antigravity | `.agents/skills/shorts/SKILL.md` | Local terminal and filesystem tools |
| Claude Desktop | Upload ZIP of `portable/shorts/` as a custom skill | Code execution enabled; local media access may require a local MCP filesystem/command bridge |

OpenCode and Antigravity use the same Agent Skills-style directory package, but are installed in different discovery locations. Claude Desktop accepts a packaged custom skill; that does not automatically grant access to arbitrary files on the user's computer. For local video processing, Claude Desktop must be connected to a trusted local MCP server that exposes the required filesystem and command execution capabilities.

The portable skill intentionally avoids Claude Code-only tools such as `AskUserQuestion`. Each host uses its own interaction mechanism while following the same pipeline.

## Install

From the repository root:

```bash
bash adapters/install.sh
```

This installs the skill into the user's global OpenCode and Antigravity skill directories and creates `dist/claude-desktop-shorts.zip` for upload to Claude Desktop. It does not install dependencies or configure MCP access.

For the processing dependencies, run `bash setup.sh` once. See the main README for FFmpeg, Python, Node.js, and GPU requirements.
