# Workspace Rules & Channel Identity

## Channel Branding (Always Remember)
- **Channel Handle:** `@etrellyoutube`
- Always use `@etrellyoutube` (exact lowercase casing) in all video CTAs, outro cards, watermarks, credits, captions, or branding placeholders across every video project in this workspace.
- Never use placeholder handles like `@YOURCHANNEL` or `@YOUR_CHANNEL`.
- When adding `@etrellyoutube` inside uppercase-styled elements (e.g. CSS `text-transform: uppercase`), explicitly preserve its exact lowercase casing (`text-transform: none`) for the handle itself.

## Workspace Folder Structure
### Tracked in GitHub (tools, engine, context, and active/archived projects)
- **`AGENTS.md`**: Workspace rules, tool inventory, video creation workflow, and GitHub sync rules.
- **`.agents/skills/tideframe/`**: Antigravity workspace skill (MIT, Tideframe v1.0.2) for 100% free local vertical 3D fact Shorts (Three.js procedural stage + 48 kHz synthesized SFX/score + auto-versioned render/check driver + fact/pacing guides + `MY_STYLE.md`).
- **`package.json` / `package-lock.json`**: Shared Three.js, React Three Fiber, Drei, Remotion, and 3D asset CLI definitions.
- **`tools/`**: Shared scripts and utilities needed across videos:
  - `tools/setup.ps1`: Cross-device Windows bootstrap script (checks machine tools, installs root `npm ci`, `tools/puppets/studio` `esbuild`, and verifies Tideframe's `.runtime` `three@0.186.0` SHA-256 hashes; pass `-RunDoctor` to also test WebGL 2).
  - `tools/kie-cli.mjs`: Official zero-dependency Kie AI CLI & local stdio MCP server (`https://kie.ai/cli/kie-cli.mjs`).
  - `tools/checks/`: Automated Python/Blender QA checks (MIT, from `WinkLore/ricksclips-style-shorts`; keep `LICENSE`): `still_frame.py`, `smooth_camera.py`, `side_by_side.py`, `compare.py`, `ground_colour.py`, `held_pose.py`, `pass_through.py`.
  - `tools/puppets/`: Code-generated 2D stickman/cartoon puppet engines (MIT, from `WinkLore/ricksclips-style-shorts`; keep `LICENSE`):
    - `tools/puppets/studio/`: Vertical 9:16 SVG→PNG puppet card generator for Blender/video workflows (set `STUDIO_CHROME` to existing Chrome/Edge to avoid downloading headless Chrome; requires `esbuild` when first running `make.mjs`).
    - `tools/puppets/what-if/`: Horizontal 16:9 canvas/Three.js puppet engine (uses `three` from `package.json`).
  - Future reusable C++ previs/post-production renderers belong under `tools/cpp/` (keep renderer source files for reuse across videos).
- **Video project folders** (e.g., `video25/`, or `1 First gen/Projects/video1`–`video24` when present): Keep old video projects stored until the user explicitly asks to remove them.

### Local-only (gitignored — do NOT commit to GitHub)
- **`assets/`**: Local shared images, 3D assets, reference trailers, and audio.
- **`thumbnails/`**: Local generated thumbnail assets.
- **`Final Videos/`**: Exported `.mp4` renders (`e:\Reels\Final Videos\`).
- **`node_modules/`**: Installed JS packages (per-machine only — never commit to GitHub, and exclude from Google Drive Desktop sync if possible). Run `tools/setup.ps1` on any fresh machine.
- **`.env`**: Local API keys (e.g., `ELEVENLABS_API_KEY`, `KIE_API_KEY`). **Never commit `.env` and never ask the user to paste API keys into chat.**
- **`.agents/skills/tideframe/.runtime/`**, **`exports/`**, **`study-local/`**, **`voice.wav`**: Tideframe's local `three@0.186.0` runtime (exact SHA-256 verified pair; separate from root `package.json`'s `three@^0.187.0`), rendered test/draft outputs, reference study sheets, and private voice tracks.
- **`.tmp.driveupload/` / `.tmp.drivedownload/`**: Google Drive Desktop sync temp folders.

## Installed Tools & Engines
| Tool | Purpose | Location / Usage |
|---|---|---|
| **Zig (`zig c++`)** | Modern C++20 compiler for Step 1 (3D previs) and Step 3 (post-production edits) | `0.17.1` installed at `%LOCALAPPDATA%\Programs\Zig\zig-x86_64-windows-0.17.1` (on User `PATH`). **Use `zig c++`, NOT legacy MinGW `g++` 6.3.0.** |
| **FFmpeg & FFprobe** | Frame extraction, video slicing, audio/video muxing | `9.1-full_build-www.gyan.dev` (on `PATH`). |
| **Node.js / npm** | Runtime for `tools/kie-cli.mjs`, Remotion, and Three.js | `node v24.8.0` / `npm 11.6.0` (on `PATH`). |
| **Python 3.12** | Runs automated QA checks in `tools/checks/` | `Python 3.12.10` with `numpy 2.2.6` and `opencv-python` (`cv2 4.13.0`) already installed. |
| **QA Checks (`tools/checks/`)** | Catches calm/static stretches, shaky camera, bad ground color casts, frozen poses, mesh pass-through, and builds side-by-side sheets | Run with `python tools/checks/<script>.py` (or `blender -b <file.blend> --python tools/checks/pass_through.py -- ...`). |
| **Puppet Engines (`tools/puppets/`)** | Code-generated 2D stickman/cartoon characters (no character 3D downloads needed) | `studio/` (9:16 SVG→PNG cards; pass `STUDIO_CHROME="C:\Program Files\Google\Chrome\Application\chrome.exe"`), `what-if/` (16:9 Three.js puppets). |
| **Tideframe Skill (`.agents/skills/tideframe/`)** | 100% free local vertical 3D fact Shorts (Three.js + WebGL 2 in headless Chrome + synthesized audio + auto-versioned `exports/vN/` + rig/loudness checks + `MY_STYLE.md`) | `node scripts/make.mjs doctor`, `test`, `draft`, `final`, and `node scripts/study.mjs <clip>` / `clear` (run inside `.agents/skills/tideframe/`; uses local `.runtime/` `three@0.186.0`). |
| **Blender** | Alternative 3D previs / headless Cycles render tool | `Blender 5.3.1` (`blender` on `PATH`). |
| **Three.js / Remotion** | Alternative JS/3D previs & programmatic video engine | Declared in `package.json` (`three ^0.187.0`, `@react-three/fiber`, `@react-three/drei`, `remotion 4.0.549`). |
| **Kie AI CLI** | Primary pay-as-you-go provider for HappyWan, Kling, and Suno (`ai-music-api/*`) | `node --env-file=.env tools/kie-cli.mjs <cmd>` (reads `process.env.KIE_API_KEY` only — always pass `--env-file=.env` or export it). Supports `price`, `balance`, `doc`, `run --max-credits N`, `status`, and `mcp`. **Note:** `kie-cli.mjs` currently filters out `seedance` / `bytedance/v1-(pro|lite)`; use **fal** or the Kie web UI for Seedance. |
| **Kling AI MCP** | 2D animation / image-to-video & image generation | Installed as the `kling-ai` MCP plugin in Antigravity. |
| **fal MCP (optional backup)** | Backup video provider when Kie AI is busy (incl. Seedance) | `https://mcp.fal.ai/mcp-relay` (Streamable HTTP + browser OAuth; no API key required). Configure manually if needed. |

## Video Output Options (Pick the Best Pipeline for Each Video)
| Option | Best For | Tools Used | Cost |
|---|---|---|---|
| **A. Cinematic AI + C++ (`Absolute Cinema`)** | Photoreal cinematic shots, sci-fi/action, VFX edits | `zig c++` previs → stills → HappyWan / Seedance / Kling → `zig c++` + FFmpeg post | Paid per second (approval required) |
| **B. Local 3D Fact Shorts (`Tideframe`)** | Surprising science/history/fact vertical 9:16 Shorts with procedural 3D, live water, captions & synthesized audio | `.agents/skills/tideframe/` (`stage.mjs`, `sound.mjs`, `make.mjs`, `study.mjs`, `MY_STYLE.md`) | Free (100% local) |
| **C. 2D Stickman / Cartoon in 3D (`Ricks Clips` tools)** | Story/explainer cartoons with drawn 2D characters in lit 3D worlds | `tools/puppets/studio/` (9:16 Blender Cycles) or `tools/puppets/what-if/` (16:9 Three.js/Remotion) | Free (100% local) |
| **Shared QA Layer** | Check motion, camera smoothness, lighting casts, frozen poses, clipping, and side-by-side sheets | `tools/checks/*.py` + Tideframe's `check.json` / `study.mjs` | Free (100% local) |

## How to Proceed Making a Video (3-Step Absolute Cinema Workflow)
Follow this order to keep quality high and avoid paying to regenerate broken shots:

### 1. Pre-production (free, local)
- Turn the raw idea into timed beats (`0-2 sec | ...`, `2-5 sec | ...`, etc.) so every shot has **one clear main action** and total duration matches the target length.
- Build a **storyboard** or a **colour-blocked 3D previs** using **C++ (`zig c++`)** by default (or **Three.js / Remotion** / **Blender** when better suited):
  - Simple 3D shapes, distinct colour per object (so anything can be referenced and edited later), real front-to-back depth, and cinematic camera movement.
  - Show **one preview frame per shot** and get the user's OK **before** rendering the full previs.
  - Do **not** call any paid video model during pre-production.
  - Keep reusable C++ renderer source files under `tools/cpp/` for future videos.
  - Fix timing, framing, and movement issues here before moving to Step 2.
  - Run QA checks on previs renders where applicable: `python tools/checks/smooth_camera.py <video>`, `python tools/checks/still_frame.py <video>`, and `pass_through.py` (for Blender scenes).

### 2. Production (paid by the second — explicit approval required)
- Take the best frame from each previs shot and create cinematic reference stills (same framing, positions, and colours; real materials, lighting, and detail; no unintended text/logos). Show stills side-by-side with previs frames for approval.
- Choose the right video model:
  - **HappyWan / Seedance 2.5**: Cinematic shots that follow the previs video reference + reference stills.
  - **Kling 4.5 / 4.0**: 2D animation / image-driven shots.
- **Mandatory cost & safety gate before EVERY paid generation:**
  1. Tell the user the exact **model**, **length**, **quality/resolution**, and **estimated price** (check with `node --env-file=.env tools/kie-cli.mjs price <model>` when using Kie AI, and use `--max-credits N`).
  2. Wait for the user's explicit OK.
  3. **Run once only.** If a job looks stuck or fails, **do NOT retry automatically** — report it and wait for user approval so credits are not charged twice.
- Optional music: Generate an instrumental track with **Suno** (`ai-music-api/generate` via Kie AI) after inspecting shot timing — always report price and get OK first, then mix under existing audio with FFmpeg.
- Compare the finished video side-by-side with the previs (`python tools/checks/side_by_side.py ...` for keyframe sheets) and flag anything that doesn't match.

### 3. Post-production (free, local)
- Apply targeted fixes directly on top of the finished video using **C++ (`zig c++`) + FFmpeg** — do **not** regenerate the whole video for:
  - VFX overlays, colour changes on specific objects, shot extensions, or fixing misspelled text/logos.
  - *(Only go back to Step 1 + Step 2 if the whole camera movement or action timing is wrong.)*
- Always keep an untouched copy of the original generated video.
- Render a short test clip (e.g., 1–5 seconds) first and show before/after side-by-side before processing the full clip.
- Apply `@etrellyoutube` branding (exact lowercase) where appropriate.

## Final Video Output & Naming Convention
- **Output Directory:** `Final Videos/` at the workspace root (`e:\Reels\Final Videos\`) for new videos going forward (or inside the active generation's `Final Videos/` folder if working in a generation subfolder).
- **Filename Format:** `<Number> - <Description>.mp4`
  - `<Number>` matches the project folder number (e.g., `25` for `video25`).
  - `<Description>` is a clear, concise human-readable description of the video's topic (e.g., `25 - Topic Explainer.mp4`).

## Git & GitHub Sync Policy (Mandatory)
- **Remote:** `origin` (`https://github.com/arijit-bit/Reels.git`), branch `main`.
- **What belongs in GitHub:** Only **tools** (`tools/`), **engine/dependency manifests** (`package.json`, `package-lock.json`, `.gitignore`), **context** (`AGENTS.md`), and **video project folders**. Never commit `assets/`, `thumbnails/`, `Final Videos/`, `node_modules/`, `.env`, or `*.onnx`.
- **Keep old video projects until told to remove:** Never delete or prune existing video project folders on your own. Keep them stored locally and on GitHub until the user explicitly requests removal.
- **Automatic GitHub reflection (do this without needing a separate reminder):**
  - **New features / tools / workflow updates** needed for future videos → commit and push to `origin/main`.
  - **Project created or updated** → commit the new/updated project files and push to `origin/main`.
  - **Project explicitly deleted** (at the user's request) → remove it from the repo (`git rm` / `git add -A`), commit the deletion, and push to `origin/main` so GitHub stays in exact sync.
- **Safety check before every commit/push:** Run `git status` and verify no secrets (`.env`), media (`assets/`, `thumbnails/`, `Final Videos/`), or `node_modules/` are staged.
