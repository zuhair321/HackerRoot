# Reference Video Analysis — Farming / Engineering Reel

## Source inspected

- File: `/home/zuhair/Downloads/#Reels #Farming #Engineering #TechReels.mp4`
- Duration: **107.567 s** (video), about **107.668 s** (audio stream)
- Frame: **720 × 1280**, portrait **9:16**, square pixels
- Frame rate: **30 fps**, progressive, **3,227 frames**
- Video: H.264 High, 8-bit `yuv420p`, BT.709
- Audio: HE-AAC, stereo, 44.1 kHz
- Container: MP4

The audio stream is part of the reference file, but this recreation is intended
to use the user's separately supplied WAV voice-over. Treat the reference audio
as non-authoritative and do not reuse it.

## What is on screen

This is a stylized 3D process explainer about farm waste being collected,
processed in an anaerobic digester, and turned into useful energy/materials for
farms and homes. It appears to depict a large livestock barn with repeated
automated milking or handling stalls, a manure-scraping/collection process, a
green tractor, a slurry tank with an agitator, a biodigester, and a small farm
with houses and crop rows. The exact farm equipment is stylized and simplified.

The visual language is deliberately graphic, simple, and readable:

- Low-poly, hard-edged geometry with flat or gently shaded faces.
- White/off-white equipment and tanks, charcoal panels, light gray steel frames,
  brown waste/slurry, a bright green tractor and crop rows, and small cyan or
  amber technical accents.
- A very dark blue-green/teal empty background with a fine, dim floor grid.
- Clear directional lighting and long, simple shadows; little surface texture.
- Isometric and elevated three-quarter views, symmetrical barn flyovers,
  close-up inserts, and one or more circular/round cutaway views into tanks.
- The camera is an editorial observer, not a first-person player camera. It
  alternates between steady framed views, short dolly/orbit moves, and cuts.
- No game HUD, interface panels, or photorealistic city/neon styling.

## Type and labels

Large captions are bold, heavy sans-serif, mostly lowercase, and placed in the
upper half or center of frame. They have a dark outline/shadow for contrast.
Humorous/emphatic lines are coral/pink; process words and callouts are amber;
large numeric claims are white. Small technical labels use cyan or amber with
thin leader lines and dot endpoints. Keep all text inside portrait-safe margins.

Clearly readable caption beats in the reference include:

- `50 kg` on an early close-up of a waste pile.
- `15 tons of crap daily`
- `impossible to sweep by hand`
- `driving the tractor all day`
- `piles up`
- `rock-hard crust`
- `the agitator`
- `the biodigester`
- A small `CH` callout at the digester; visually it may be a cropped/incomplete
  methane notation, so verify against the actual frame before final delivery.
- A small `BIOFER...` callout near the crop/tractor shot; its label is partly
  obscured in the supplied video.
- `15 tons of crap`
- `dozens of homes`
- `absolutely`

Use these phrases only if the user's voice-over script supports them. If the
provided narration differs, preserve the reference's caption style and timing
logic, but caption the supplied narration accurately rather than inventing
claims.

## Approximate shot map

Timecodes are rounded to the nearest second from a visual sample. Use them as
the editing blueprint, then retime each beat to the supplied voice-over.

| Time | Visible action / framing | Caption or callout |
| --- | --- | --- |
| 00:00–00:06 | Close view of a repeated barn stall/robot unit; a brown waste pile appears below it; move to a closer scale shot. | Small `50 kg` marker on the pile. |
| 00:06–00:12 | Pull back / move down the long symmetrical barn aisle beneath repeating roof trusses and rows of machinery. | `15 tons of crap daily` (white). |
| 00:12–00:18 | Stall-row details and a manual-tool/cleanup insert; shift toward the wider barn machinery. | `impossible to sweep by hand` (coral/pink). |
| 00:18–00:24 | Introduce a small green tractor inside or beside the barn collection area. | `driving the tractor all day` (coral/pink, on a quieter background beat). |
| 00:24–00:36 | Alternate wide and closer views of repeated stalls, rails and the collection path; show material accumulating. | `piles up` (coral/pink). |
| 00:36–00:45 | Show the collection conveyor/hopper with large red-brown piles, then transition to a clean round tank view. | Let the equipment read clearly; keep text sparse. |
| 00:45–00:54 | Close side/top views of a round digester/slurry tank with a hardened upper crust. | `rock-hard crust` (coral/pink). |
| 00:54–01:03 | Overhead or circular cutaway; a central agitator rotates through the material. | `the agitator` (amber) plus small `AGITA...` equipment label. |
| 01:03–01:15 | Exterior of a large domed tank, then a circular cutaway with moving arm, liquid and gas bubbles. | `the biodigester` (amber); small cyan `CH` callout. |
| 01:15–01:30 | Wide facility shot, curved pipes, close pump/mechanical insert, tank exterior and cutaway. | Technical callouts only when helpful. |
| 01:30–01:39 | Green tractor moves beside crop rows and a tank; imply useful residual fertilizer/product. | Small amber `BIOFER...` leader label. |
| 01:39–01:45 | Recap composition with barn, pipes, digester and scale; then show several small homes near the facility. | `15 tons of crap`, then `dozens of homes` (white). |
| 01:45–01:47.567 | Return to the barn machine/waste close-up for the punchline and a loop-friendly ending. | `absolutely` (white). |

## Best practical recreation stack

| Tool | Use | Required? |
| --- | --- | --- |
| Claude Code or another Claude agent with local file/terminal access | Read the reference, write Blender Python, run renders, inspect frames and iterate. Claude is the director/technical operator, not a renderer. | Required for the user's “from Claude” workflow. |
| Blender **5.2 LTS** with EEVEE and bundled `bpy` | Build the scene, animate props/camera/captions, render image sequences. The `bpy` API ships with Blender; do not install it with pip. | Required. |
| FFmpeg plus `ffprobe` | Inspect the input and WAV, make contact sheets/previews, mux voice-over, encode final MP4, verify the export. | Required. |
| Python standard library | Small orchestration and file-management helpers. | Required only to run standalone helper scripts; Blender scripting itself uses bundled Python. |
| Pillow (`PIL`) | Optional contact sheets, image crops, palette and frame comparisons. | Optional; already installed in the inspected environment. |
| NumPy | Optional numerical analysis or procedural arrays. | Optional; already installed in the inspected environment. |
| Whisper.cpp or another local ASR tool | Optional transcript/timestamp extraction if no voice-over transcript is supplied. | Optional. |
| DaVinci Resolve | Optional manual finishing, sound mix, and color review. | Not required; FFmpeg can finish the video. |

### Environment check performed

On this machine, `ffmpeg`, `ffprobe`, Python **3.14.10**, Pillow **13.0.0**,
and NumPy **2.4.6** are available. FFmpeg reports version **9.0.2**. Blender
was not found on `PATH` when checked, so Blender still needs to be installed or
made available to Claude Code before it can render the 3D scenes. No other
Python packages are needed for the recommended first pass.

For Linux, install Blender 5.2 LTS and FFmpeg using the package manager for the
current distribution (for example, `sudo pacman -S blender ffmpeg` on Arch-based
systems or `sudo apt install blender ffmpeg` on Debian/Ubuntu). Check `blender
--version`, `ffmpeg -version`, `ffprobe -version`, and confirm that FFmpeg has
`libx264` and AAC encoders before rendering.

## Fidelity limits

The dimensions, frame rate, broad shot sequence, palette, text treatment, and
camera style are measurable. Pixel-identical reconstruction cannot be promised
from an MP4 alone: the original Blender/animation scene, exact source models,
camera curves, caption timings, and user's WAV transcript are not included.
The workflow should therefore compare rendered frames against the reference,
make multiple revisions, and report any remaining differences honestly.
