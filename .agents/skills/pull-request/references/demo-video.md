# PR demo videos

Use these rules when the user opts in to recording, adding, or updating demo video(s) for a pull request.

## Repo-local tooling first

Check whether the repository has its own demo-recording skill, script, or UI-capture guide (for example, a repo-local web recording skill or a desktop capture harness). Follow it for app startup and recording mechanics while keeping the PR presentation constraints below.

## Recording requirements

- **Choosing which videos to record:**
  - **Bug fixes and pure changes to existing features:** Record **Before** and **After** videos (2 videos) showing the old/broken behavior and the fixed/changed behavior.
  - **New features (even if existing behavior also changed along the way):** 1 video focusing on the new functionality is enough—unless the PR covers multiple distinct new flows that are clearer as separate short clips (or the user asks for more). Do not force unrelated flows into 1 cramped clip.
  - When including more than 1 video, give each its own short `### <Label>` subheading (such as `### Before` / `### After` or `### <Flow>`).
- **PR description intro:** Directly above each embedded video in the PR body (not as an intro card or text inside the video), write 1–2 short sentences stating the **initial state** and the **outcome** shown in that recording (the bug/prior behavior for a `Before` clip, or the goal achieved for an `After` / new-feature clip).
- **Length and focus:** Keep each clip short (typically 10–45 seconds, under GitHub's 10 MB upload limit per file), silent, and focused on 1 main end-to-end flow—not every edge case.
- **Burned-in captions:** Include brief **burned-in on-screen captions** explaining what is happening at each step (GitHub's inline video player does not load external subtitle files). Update each caption right as its action starts—1 short caption per action rather than bundling multiple steps. Keep captions high-contrast, positioned clear of active UI, and visible long enough to read (for example, via a temporary overlay injected during browser recording or burned in during post-processing).
- **Visible cursor:** Show a visible mouse cursor that moves smoothly to controls with subtle click feedback. For headless browser recordings (such as Playwright, which hides the OS pointer), inject a temporary SVG cursor overlay that tracks pointer events; for native desktop or mobile captures, ensure pointer visibility and click feedback through the platform capture setup.
- **Trim and inspect:** Trim any blank initial load and visually check each video (or sampled milestone frames) before attaching: clear captions, visible cursor, no blank flashes, and file size under 10 MB.

## Transcoding and attaching

- When `ffmpeg` is available, transcode raw or `.webm` recordings to H.264 `.mp4` (`-c:v libx264 -pix_fmt yuv420p -movflags +faststart`) for smaller size, sharper UI text, and broad browser playback.
- If `ffmpeg` is missing, upload `.webm` directly without stopping and suggest installing `ffmpeg` in your final reply.
- Reference each new local video in `--body-file` as `![](./demo.mp4)` (or `![](./demo.webm)`) and attach each via `gh pr create --attach` or `gh pr edit --attach` **without** `#alt` text. When adding videos to an existing PR, keep existing `user-attachments` video URLs intact unless replacing or removing them.
- Keep temporary recording scripts and raw/rendered media outside tracked repository files; never commit them to git.
