---
name: farming-process-video
description: Recreate a supplied vertical, stylized 3D farming or engineering explainer as a Blender animation, matched to a supplied voice-over WAV. Use when the user wants a shot-by-shot recreation, breakdown, render, or iteration of the Farming / Engineering / TechReels reference.
argument-hint: "[reference-video] [voiceover-wav]"
---

# Farming Process Video Skill

Create a real, editable Blender animation from the user's reference and render
it to MP4. Claude is the planner and scripting operator; Blender renders the 3D
scene and FFmpeg inspects/encodes the video. Never imply Claude alone can render
3D without those local tools.

## Project-specific references

Read these files before working:

- `docs/REFERENCE_VIDEO_ANALYSIS.md` — measured source properties, art
  direction, approximate timeline, and environment/package status.
- `docs/CLAUDE_VIDEO_MASTER_PROMPT.md` — ready-to-run master instructions,
  storyboard, format requirements, and delivery checklist.

The inspected source currently lives at:

`/home/zuhair/Downloads/#Reels #Farming #Engineering #TechReels.mp4`

Treat it as read-only. The separate replacement voice-over WAV supplied by the
user is authoritative. Do not reuse the reference audio, invent dialogue, or
change the voice pitch/speed. If no voice-over file is supplied, continue with
a silent preview when useful and clearly report the missing input.

## Reference look

Match a vertical 9:16, 720×1280, 30 fps low-poly engineering explainer: dark
teal grid backdrop, white/gray farm machinery, steel barn frames, brown
collection material, a green tractor and crops, white digester tanks, and
subtle cyan/amber process details. Use elevated isometric/three-quarter camera
views, close-up inserts, simple cutaways, flat or gently shaded surfaces, and
clear shadows. Bold outlined captions sit in the upper-middle safe area. Coral
text carries emphatic lines, amber carries process callouts, and white carries
numeric or payoff captions. This is an editorial observer camera, not a game
HUD or first-person view.

Build the manure collection → tractor/conveyor → crust/agitator → biodigester
cutaway/gas → crop/farm → homes progression. Use the detailed reference shot
map and verify unclear small labels against the actual video before using them.

## Required workflow

1. Inspect the video and WAV with `ffprobe`; confirm frame properties, audio
   properties, and duration before choosing timing.
2. Confirm Blender and FFmpeg are executable. Use Blender's bundled Python API
   (`bpy`) and EEVEE for fast iteration. Do not install a `bpy` pip package.
   If Blender is missing, do not fake a render; report the required install.
3. Use a separate `farming_reel_recreation/` output directory. Keep the source
   video and supplied WAV untouched.
4. Build a deterministic named Blender scene, animate the machinery and camera,
   and keep captions/timing in one easy-to-edit table or data structure.
5. Preview at low resolution, create a contact sheet, compare matched
   timestamps against the source, then make at least three revision passes.
   Check camera composition, object readability, shot pacing, caption text,
   text safe areas, and transitions.
6. Render a 720×1280 30 fps image sequence; encode H.264 MP4 (`yuv420p`,
   BT.709) and mux only the supplied WAV as AAC stereo 44.1 kHz. Preserve the
   whole narration. Do not add unrequested music or sound effects.
7. Verify the delivered file with `ffprobe`; inspect a contact sheet and several
   full-size frames. A render is not done until it opens, includes the complete
   voice-over, and matches the agreed output format.
8. Deliver `scene.blend`, scripts, `renders/final.mp4`, a preview/contact sheet,
   and short notes containing the commands run, output metadata, iteration
   changes, and remaining visual differences.

## Tooling

Minimum: Blender 5.2 LTS or another working supported Blender release, with
EEVEE/`bpy`; FFmpeg and `ffprobe`. The first pass needs no pip packages. Python
standard library is sufficient for helper scripts. Pillow and NumPy are
optional; Whisper.cpp/local ASR is optional only when the user cannot provide a
transcript and exact caption timing depends on it. DaVinci Resolve is optional,
not required.

The current inspected machine has FFmpeg 9.0.2, ffprobe, Python 3.14.10,
Pillow 13.0.0, and NumPy 2.4.6. Blender was not on `PATH` at inspection time.

## Accuracy and honesty

Treat the supplied video as the visual source, but do not promise pixel-perfect
identity from an MP4. Exact original meshes, animation curves, camera data,
and the replacement WAV transcript may be unavailable. Compare rendered frames
with the source, improve the biggest visible mismatches, and state remaining
differences plainly.
