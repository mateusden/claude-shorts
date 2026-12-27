---
name: shorts
description: Creates vertical short-form videos from long videos. Use when extracting clips, making YouTube Shorts, TikToks, or Instagram Reels from a source video.
---

# Shorts — portable agent skill

You are the interactive orchestrator. Preserve the complete 10-stage workflow below. Do not skip stages or render without explicit approval.

## Runtime setup

Resolve the repository root as the directory containing `scripts/preflight.sh`, `scripts/transcribe.py`, and `remotion/render.mjs`. Prefer the current workspace copy; otherwise use the path configured by the user. Set:

```bash
SHORTS_ROOT="/absolute/path/to/claude-shorts"
SHORTS_TMP="${SHORTS_TMP:-/tmp/claude-shorts}"
mkdir -p "$SHORTS_TMP/clips" "$SHORTS_TMP/render"
```

Run shell commands using the host agent's terminal/command tool. If the host cannot execute local commands or access the user's video files, stop and explain that local terminal/filesystem access is required; do not pretend the pipeline ran.

## Workflow

### 1. Preflight
Run `bash "$SHORTS_ROOT/scripts/preflight.sh" INPUT_VIDEO OUTPUT_DIR` and `bash "$SHORTS_ROOT/scripts/detect_gpu.sh"`. Stop on errors. Present warnings and ask whether to continue. Report duration, resolution, GPU availability and likely processing constraints.

### 2. Transcribe
Use the existing Python environment if it contains faster-whisper; otherwise run `bash "$SHORTS_ROOT/setup.sh"` after user approval for dependency installation. Activate `~/.video-skill` if present, else `~/.shorts-skill`. Run:

```bash
python3 "$SHORTS_ROOT/scripts/transcribe.py" INPUT_VIDEO --output "$SHORTS_TMP/transcript.json"
```

Read the resulting JSON. It contains word-timestamped `segments` and Remotion-ready `captions`. Report detected language and word count.

### 3. Detect content
Run `python3 "$SHORTS_ROOT/scripts/detect_content.py" INPUT_VIDEO --output "$SHORTS_TMP/content_type.json"`. Explain the detected type and ask whether to override it:
- talking-head: face-aware 9:16 crop
- screen: cursor-aware crop
- podcast: face-aware crop

### 4. Analyze
Read the complete transcript and `$SHORTS_ROOT/references/scoring-rubric.md`. Identify 8–12 strong candidate segments, normally 15–55 seconds. Score each from 0–100 using:
- hook strength 30%
- standalone coherence 25%
- emotional intensity 20%
- value density 15%
- payoff quality 10%

For each, give start/end, duration, score, a short hook overlay, and a one-sentence rationale. Scores must reflect the actual transcript; do not fabricate quotes or context.

Also clean the `captions` array for rendering: remove obvious filler, correct clear transcription errors from context, preserve timestamps exactly. Keep the original `segments` array unchanged. Write both arrays to `$SHORTS_TMP/transcript_cleaned.json`.

### 5. Present candidates
Show a readable table. Ask the user which clips to use (all, selected numbers, or re-analyze), caption style (bold, bounce, clean), and target platform (YouTube, TikTok, Instagram, or all). Use the host's native question/interaction mechanism if available; otherwise ask in plain language.

### 6. Approve and adjust
Show the chosen segments and exact timestamps. Accept timecode adjustments, then confirm the final selection. Write `$SHORTS_TMP/approved_segments.json` with this structure:

```json
{
  "segments": [
    {
      "id": 1,
      "start": 262.0,
      "end": 301.0,
      "hook_line1": "Suggested hook",
      "hook_line2": "",
      "score": 87
    }
  ],
  "style": "bold",
  "platform": "all",
  "content_type": "talking-head"
}
```

### 7. Snap boundaries
Run:

```bash
python3 "$SHORTS_ROOT/scripts/snap_boundaries.py" \
  --segments "$SHORTS_TMP/approved_segments.json" \
  --transcript "$SHORTS_TMP/transcript.json" \
  --input-video INPUT_VIDEO \
  --output "$SHORTS_TMP/snapped_segments.json"
```

Use `--no-silence` only if the user wants faster word-boundary-only snapping. Report the actual timestamp adjustments. Use snapped segments from this point onward.

### 8. Prepare clips and reframing
For every snapped segment, extract a clip using FFmpeg stream copy, preserving the segment ID in names such as `clip_01.mp4`. Then run:

```bash
python3 "$SHORTS_ROOT/scripts/compute_reframe.py" \
  --clips-dir "$SHORTS_TMP/clips/" \
  --content-type CONTENT_TYPE \
  --output "$SHORTS_TMP/reframe.json"
```

Report clip count and reframing strategy.

### 9. Render with Remotion
Run:

```bash
node "$SHORTS_ROOT/remotion/render.mjs" \
  --segments "$SHORTS_TMP/snapped_segments.json" \
  --reframe "$SHORTS_TMP/reframe.json" \
  --captions "$SHORTS_TMP/transcript_cleaned.json" \
  --style STYLE \
  --clips-dir "$SHORTS_TMP/clips/" \
  --output-dir "$SHORTS_TMP/render/"
```

Render sequentially and report progress. Do not claim a clip rendered unless the output file exists and the renderer reports success.

### 10. Export and validate
Run:

```bash
bash "$SHORTS_ROOT/scripts/export.sh" \
  --input-dir "$SHORTS_TMP/render/" \
  --platform PLATFORM \
  --output-dir ./shorts/
bash "$SHORTS_ROOT/scripts/validate.sh" --output-dir ./shorts/
```

Present the real output paths, platform, duration, size, and validation result. Report failures honestly and suggest targeted retries.

## Non-negotiable rules

1. Always run preflight.
2. Never render before the user approves the selected clips and settings.
3. Never invent transcript content, scores, timestamps, progress, or output files.
4. Keep intermediate files until export and validation finish.
5. Ask before installing dependencies or deleting intermediate files.
6. Use the reference files when needed: `scoring-rubric.md`, `caption-styles.md`, `platform-specs.md`, and `remotion-patterns.md`.
7. The rendering and processing pipeline is local. Do not imply that an agent without local terminal and filesystem access can run it.
