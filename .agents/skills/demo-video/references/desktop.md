# Desktop native demo video capture

Platform-specific capture tips for native desktop apps (Windows, macOS, Linux). Follow [SKILL.md](../SKILL.md) for clip selection, caption planning, encoding, and post-recording validation.

## Capture and framing

- **Target window or tight region:** Capture the target application window or a tight region around the active flow rather than an entire multi-monitor or 4K desktop, so UI controls stay legible at inline playback size and unrelated windows stay out of frame. If a flow genuinely spans multiple windows, frame only the needed area.
- **Native capture tooling:**
  - **macOS:** `screencapture -v` / QuickTime writes `.mov` (often high-bitrate VideoToolbox H.264 or HEVC).
  - **Windows / Linux:** OS recorders or `ffmpeg` (`gdigrab`/`ddagrab` on Windows, `x11grab`/`wf-recorder` on Linux) typically emit `.mp4` or `.mkv`.
- **Audio hygiene:** Desktop recorders frequently enable microphone or system audio by default. Keep clips silent unless audio demonstrates the change, and strip accidental audio tracks with `-an`.

## Interaction cues

- **Pointer and keyboard cues:** Prefer the native OS pointer and visible pressed/focus states when clearly readable in playback. If the capture tool hides the cursor or clicks are hard to spot, enable cursor/click highlights in the recorder or add unobtrusive temporary cues; for keyboard-driven or TUI/CLI flows, rely on clear focus/selection/typed input or timed shortcut captions.

## Captions and encoding

- **Captions:** Plan step captions pre-recording and burn them in during post-processing (for example, via `ffmpeg` subtitles or `drawtext`) positioned clear of title bars, menus, and active UI.
- **Inspect before transcoding:** Check `codec_name`, `pix_fmt`, bitrate, and audio streams with `ffprobe`:
  - If already H.264 `yuv420p` and reasonably sized (<10 MB) with no filtering needed, stream-copy losslessly (`-c:v copy -an -movflags +faststart`) to remux `.mov` → `.mp4` or strip audio.
  - If HEVC, non-`yuv420p`, or high-bitrate (such as multi-MB/s VideoToolbox `.mov`), transcode to H.264 `yuv420p` `.mp4` (downscaling Retina/4K captures if needed to stay under 10 MB; avoid bitrate-starved hardware encodes, which visibly block UI text).
