# Web demo video capture

Platform-specific capture tips for browser and web apps. Follow [SKILL.md](../SKILL.md) for clip selection, caption planning, encoding, and post-recording validation.

## Capture and sharpness

- **Match recording size to viewport (critical anti-blur rule):** When recording with Playwright `recordVideo`, always set `recordVideo.size` explicitly to the full viewport (for example, `{ width: 1280, height: 720 }`). Omitting `recordVideo.size` silently downscales to `800×450`, severely blurring UI text in ways post-processing cannot recover.
- **Viewport sizing:** Choose a clean desktop viewport (such as `1280×720` or `1440×900`, or a mobile viewport for responsive/mobile-web changes) so text and controls remain crisp at inline player size.

## Interaction cues

- **Headless browser cursor:** Headless captures (such as Playwright) hide the OS pointer by default. For pointer-driven flows, inject a temporary SVG cursor overlay that tracks pointer events smoothly with subtle click feedback.
- **Keyboard-driven flows:** Rely on clearly visible focus rings, selection/input state, or a timed shortcut caption rather than a fake mouse cursor.

## Captions and post-processing

- **Captions:** Either inject a temporary high-contrast DOM caption overlay positioned clear of active UI (updated right as each planned step starts) or burn captions in during `ffmpeg` post-processing.
- **Transcoding `.webm` to H.264 `.mp4`:** Playwright emits VP8 `.webm` and often includes a brief blank initial load. Trim irrelevant startup frames and transcode once to H.264 `yuv420p` `.mp4` (`-c:v libx264 -pix_fmt yuv420p -movflags +faststart -an`). Avoid extra re-encode passes—`yuv420p` already softens saturated small colored text and 1px colored borders slightly.
