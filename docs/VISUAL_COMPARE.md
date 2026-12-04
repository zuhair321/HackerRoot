# 3D visual iteration notes

The comparison uses the supplied HackerRoot showcase collage and the supplied
mission update plaza image for city mood, perspective, neon contrast, ground
reflection, and HUD placement. All game assets are original. Each round records
the five most visible weaknesses in each requested capture.

## Round 1

| Capture | Five biggest weaknesses |
| --- | --- |
| [Title](screenshots/3d_round1/title.png) | 1. Operator was missing from the composition. 2. Skyline lacked height and depth. 3. Academy read as a blank slab. 4. Lighting was flat and grey. 5. Menu covered most of the scene. |
| [Plaza](screenshots/3d_round1/plaza.png) | 1. Operator was too small. 2. Paving had little material detail. 3. Entrance had no strong focal sign. 4. Props were isolated blocks. 5. Warm light overwhelmed the cyan and magenta palette. |
| [Stairs](screenshots/3d_round1/stairs.png) | 1. Stair run was hard to read. 2. Terrace edge blended into the ground. 3. Planters looked like simple blobs. 4. Frame missed useful building context. 5. No clear wet reflection cues. |
| [Run](screenshots/3d_round1/run.png) | 1. Sprint pose was difficult to read. 2. Player silhouette was blocky. 3. Route lacked depth cues. 4. Ground repeated visibly. 5. City atmosphere lacked neon bloom. |

## Round 2

| Capture | Five biggest weaknesses |
| --- | --- |
| [Title](screenshots/3d_round2/title.png) | 1. Operator was clipped by the frame. 2. Skyline remained mostly hidden. 3. Tower faces felt repetitive. 4. Sky stayed too bright. 5. Main sign competed with the menu. |
| [Plaza](screenshots/3d_round2/plaza.png) | 1. Pavers repeated as a hard grid. 2. NPCs had toy-like silhouettes. 3. Blank walls dominated the frame. 4. Puddle highlights looked like flat decals. 5. The billboard text was difficult to read. |
| [Stairs](screenshots/3d_round2/stairs.png) | 1. Billboard obscured the stair approach. 2. Step faces were too dark. 3. Terrace had little edge detail. 4. NPC pose was static. 5. HUD competed with the stair landmark. |
| [Run](screenshots/3d_round2/run.png) | 1. Character still looked assembled from primitives. 2. Camera placed the player too low. 3. Motion was not obvious in a still. 4. Wet ground looked uniform. 5. Distant buildings lacked scale variation. |

## Round 3

| Capture | Five biggest weaknesses |
| --- | --- |
| [Title](screenshots/3d_round3/title.png) | 1. Player framing was still poor. 2. Skyline silhouette was weak. 3. Bright background washed out the night mood. 4. Repeated windows made the tower feel procedural. 5. Small signs were not legible. |
| [Plaza](screenshots/3d_round3/plaza.png) | 1. Floor pattern was too dense. 2. Characters needed smoother forms. 3. HQ frontage lacked secondary windows. 4. Reflection accents remained artificial. 5. Scene lighting lacked saturated color pools. |
| [Stairs](screenshots/3d_round3/stairs.png) | 1. Planter blocked part of the stair flight. 2. Billboard crowded the approach. 3. Steps lacked strong light and shadow separation. 4. Terrace geometry remained simple. 5. Character pose was idle. |
| [Run](screenshots/3d_round3/run.png) | 1. The still did not communicate a clear stride. 2. Player gear lacked surface detail. 3. Plaza grid dominated the foreground. 4. Skyline detail was sparse. 5. Reflections were too few and too sharp. |

## Final pass

Changes made after the three review rounds:

- Added a deeper violet night grade and a small screen-space glow pass that runs
  with the Mobile renderer.
- Added a distant tower line with varied heights, lit windows, rooftop aerials,
  and a large moon behind the title composition.
- Added warm lobby windows and the Halden Logistics academy identity.
- Increased cyan and magenta pools around the kiosk, entrance, and terrace.
- Rounded the large character forms and raised detail in the player/NPC meshes.
- Moved the title view to show the skyline and updated the sprint capture to
  force a readable running animation pose.

The final captures still have five major limitations: the characters are
procedural stylized models rather than authored rigged assets; the building
silhouettes and furniture remain simple geometry; the floor repeats a visible
paver pattern; the puddles do not use true screen-space reflections; and the
capture host rendered through llvmpipe at about 2.3 FPS on Mobile. These
captures verify composition and style direction, not performance on a hardware
GPU.

## Final captures

- [Title](screenshots/3d_final/title.png)
- [Plaza](screenshots/3d_final/plaza.png)
- [Stairs](screenshots/3d_final/stairs.png)
- [Run](screenshots/3d_final/run.png)

## User-provided 3D models

The gunslinger model is placed as a night-market contact. The stoic statue is
mounted on a cyan-lit plinth beside the main plaza route. Both appear in the
[updated plaza capture](screenshots/3d_models_integrated/plaza.png).
