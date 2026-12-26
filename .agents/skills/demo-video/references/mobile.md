# Mobile demo video capture

Platform-specific capture tips for iOS and Android apps (simulators, emulators, and devices). Follow [SKILL.md](../SKILL.md) for clip selection, caption planning, encoding, and post-recording validation.

## Capture tools and codec pitfalls

- **iOS Simulator:** Record with `xcrun simctl io booted recordVideo --codec=h264 <file>.mov`—pass `--codec=h264` explicitly. `simctl` defaults to `hevc` (`hvc1`) even when given a `.mp4` filename, producing files that fail in many browsers unless transcoded.
- **Android Emulator / Device:** Record with `adb shell screenrecord /sdcard/demo.mp4` (H.264 `yuv420p`, 3-minute default cap), then `adb pull` locally and remove `/sdcard/demo.mp4` from the device.

## Interaction cues (touch-first)

- **Visible touch feedback:** Mobile apps are touch-driven rather than mouse-driven. Prefer clearly visible native touch/tap/gesture indicators (such as simulator/emulator touch overlays or clear native ripples and scroll/drag motion). When taps, long-presses, or swipes are unclear in playback, enable touch indicators in the simulator/capture setup or add unobtrusive temporary touch cues.
- **Hardware-keyboard flows:** Rely on clear focus, selection, and input feedback when demonstrating keyboard navigation or input.

## Framing, captions, and encoding

- **Portrait framing:** Keep portrait recordings portrait when that best represents the app—do not pad or distort into landscape.
- **Compact captions for narrow screens:** Plan short, concise captions pre-recording so they remain readable at inline playback size without wrapping excessively, and position them clear of status bars, notches/Dynamic Island, bottom navigation bars, home indicators, and on-screen keyboards (usually burned in via post-processing).
- **Inspect before transcoding:** Check `codec_name`, `pix_fmt`, and audio streams with `ffprobe`. Stream-copy losslessly (`-c:v copy -an -movflags +faststart`) when already H.264 `yuv420p` under 10 MB and no caption burn-in or trimming is needed; otherwise transcode to H.264 `yuv420p` `.mp4` (downscaling high-DPI 3× captures if needed to stay under 10 MB).
