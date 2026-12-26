---
name: demo-video
description: Record, prepare, and validate short demo videos across web, desktop native, and mobile apps using platform-specific capture guides, planned burned-in captions, input-method interaction cues, and H.264 MP4 compatibility checks.
---

# Demo video

Record, prepare, and validate short demo video(s) across web, desktop native, and mobile apps.

## Repo-local tooling and platform guides

1. **Repo-local tooling first:** Check whether the repository has its own demo-recording skill, script, or UI-capture guide. Follow it for launching, interacting with, and recording the app while keeping the presentation, encoding, and validation rules below.
2. **Platform references:** Read the matching platform reference document(s) for standardized capture tips:
   - [Web](references/web.md) — browser and web apps
   - [Desktop native](references/desktop.md) — native desktop apps (Windows, macOS, Linux)
   - [Mobile](references/mobile.md) — iOS and Android apps (simulators, emulators, devices)
3. **Hybrid / mixed apps:** If an app spans multiple platforms (such as a desktop shell hosting web UI, or a flow crossing web and desktop), read the relevant reference(s) for capture tips, but record unified flow(s) per the clip-selection rules below—do not create separate duplicate videos per platform unless the change introduces distinct platform-only behavior.

## Recording and presentation

- **Clip selection:**
  - **Bug fixes and pure changes to existing features:** Record **Before** and **After** videos (2 videos) showing the same scenario where possible. If the prior behavior cannot be faithfully reproduced, provide **After** only and note why—never fabricate a **Before** clip or skip it for convenience.
  - **New features (even if existing behavior also changed along the way):** 1 video focusing on the new functionality is enough—unless the change covers multiple distinct new flows that are clearer as separate short clips (or the user asks for more). Do not force unrelated flows into 1 cramped clip.
  - When producing more than 1 video, give each a clear label (such as `Before` / `After` or `<Flow>`).
- **No intro cards:** Start directly on the flow rather than baking an intro title card into the video (context belongs in the surrounding message or document).
- **Length, size, and audio:** Keep each clip short (typically 10–45 seconds), under 10 MB for compatibility, focused on 1 main end-to-end flow, and **silent by default**. Include audio only when audio itself demonstrates the change (excluding incidental audio and never relying on audio alone).
- **Burned-in captions (plan pre-recording):** Plan step captions before recording so pacing leaves each caption visible long enough to read. Burn in **1 short caption per meaningful step** (updated as the step starts, rather than captioning every click/keystroke or bundling multiple steps), high-contrast and positioned clear of active UI, whether added during capture or in post-processing.
- **Visible interaction feedback:** Show observable feedback for meaningful user interactions appropriate to the input method—pointer movement and clicks, tap/gesture indicators, or clear keyboard focus and input cues. Accept clear native cues (such as visible pressed, focus, or selection states, or a timed shortcut caption) when easy to follow in playback; enable missing cues or add unobtrusive temporary cues only when the action or target is otherwise unclear.

## Encoding and compatibility

- **Check actual codec and pixel format:** Inspect exports with `ffprobe` rather than trusting the file extension—`.mp4` and `.mov` containers can carry `hevc` (H.265) or non-`yuv420p` streams that fail in many browsers.
- **Prefer H.264 (`yuv420p`) `.mp4` with `faststart`:**
  - **Reuse suitable exports directly:** Never unnecessarily re-encode an already-suitable H.264 `yuv420p` `.mp4` under 10 MB (re-encoding never sharpens UI text and can both soften text and inflate compact files).
  - **Stream-copy when only remuxing or stripping audio:** On an already-sized H.264 `yuv420p` stream (including `.mov` → `.mp4`), use `ffmpeg -i input -c:v copy -an -movflags +faststart demo.mp4` (omit `-an` when keeping intentional audio) for zero quality loss.
  - **Transcode only when needed:** When converting HEVC/VP8/high-bitrate captures, burning in captions, trimming, or reducing file size, encode with `ffmpeg -i input -c:v libx264 -pix_fmt yuv420p -movflags +faststart -an demo.mp4` (omit `-an` when keeping intentional audio; use `-crf 18`–`20` if small UI text needs extra headroom while staying under 10 MB).
- **Temp files:** Keep temporary recording scripts and raw/rendered media outside tracked repository files; never commit them to git.

## Post-recording validation

Do not modify the user's OS/system settings (such as disabling system notifications) before recording; verify the exported clip instead:

- **Trim and framing:** Trim irrelevant startup/idle footage (preserving intentional startup or blank states when they demonstrate a bug) and confirm relevant controls and outcomes stay in frame and readable at inline playback size.
- **Quality and safety check (all exports):** Review full playback (including audio) at inline size and check file size directly; when video playback is unavailable, inspect sampled milestone frames for readability, captions, interaction feedback, and unintended blank flashes, and verify file size (<10 MB), codec/pixel format, and audio streams via `ffprobe`. Verify no unrelated windows, private notifications, sensitive data, or unintended mic/system audio appear—withhold the clip if privacy or audio safety remains uncertain.
