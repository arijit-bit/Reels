# Workspace Rules & Channel Identity

## Channel Branding (Always Remember)
- **Channel Handle:** `@etrellyoutube`
- Always use `@etrellyoutube` (exact lowercase casing) in all video CTAs, outro cards, watermarks, credits, captions, or branding placeholders across every video project in this workspace.
- Never use placeholder handles like `@YOURCHANNEL` or `@YOUR_CHANNEL`.
- When adding `@etrellyoutube` inside uppercase-styled elements (e.g. CSS `text-transform: uppercase`), explicitly preserve its exact lowercase casing (`text-transform: none`) for the handle itself.

## Workspace Folder Structure
- **`1 First gen/`** (`e:\Reels\1 First gen\`): Archive of Generation 1 videos:
  - `1 First gen/Projects/`: `video1` through `video24`.
  - `1 First gen/Final Videos/`: Exported `.mp4` renders for videos `6` through `24`.
- **`assets/`**: Shared images, 3D assets, and audio.
- **`thumbnails/`**: Generated thumbnail assets.

## Final Video Output & Naming Convention
- **Output Directory:** `Final Videos/` at the workspace root (`e:\Reels\Final Videos\`) for new videos going forward (or inside the active generation's `Final Videos/` folder if working in a generation subfolder).
- **Filename Format:** `<Number> - <Description>.mp4`
  - `<Number>` matches the project folder number (e.g., `25` for `video25`).
  - `<Description>` is a clear, concise human-readable description of the video's topic (e.g., `25 - Topic Explainer.mp4`).
- Existing First Gen projects (`1 First gen/Projects/video1` through `video24`) are intentionally archived as-is unless explicitly requested later.
