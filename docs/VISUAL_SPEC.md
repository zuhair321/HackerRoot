# HackerRoot 3D Visual Specification

## Halden Academy at night

The user supplied the HackerRoot showcase collage and Neon Hacker Academy
mission screenshot as the primary visual target. Build a cinematic, third-person
cyberpunk city scene with the same composition cues: a large operator in the
foreground, neon academy entrance, mentor and drone ahead, reflective paving,
rain, a mission HUD, and a city skyline behind the title menu.

All characters, geometry, textures, signage, and interface art remain original
HackerRoot assets. The attached master directive is project context; the direct
request for this phase changes the world to fully 3D.

## Visual language

- **Palette:** midnight navy and violet architecture, electric cyan and blue
  signage, magenta accents, and warm amber light at doors and windows. Keep
  neutral surfaces cool and reserve saturated orange for the operator's jacket.
- **Ground:** rain-dark PBR pavers with a tile relief normal map, varied
  roughness, broken puddle reflections, concrete plaza panels, metal grates,
  cable trenches, and painted inlays. Avoid flat square reflection decals.
- **Architecture:** layered 3D academy frontage and tower with glass entrance,
  office windows, visible server racks, roof antennae, security hardware, large
  emissive signs, and supporting city towers.
- **Props:** modeled 3D kiosk, vending counter, crates, bench, lamps, drone,
  holographic screen, and a few flowering planters. Keep the movement route open.
- **Characters:** modeled 3D operator, Mara, and security staff with different
  silhouettes, detailed clothing and gear, cyan accessories, and idle/run motion.
- **Lighting:** moonlit violet city fill, localized cyan/amber/magenta pools,
  restrained bloom, distant haze, rain streaks, and small floating data lights.
- **HUD:** portrait, level, health and energy bars at upper left; quest and round
  minimap at upper right; short mission banner and functional keyboard prompts.
- **Title:** left-aligned menu over the 3D skyline with the operator idling in
  the foreground.

## Camera and movement

Use a smooth over-the-shoulder perspective camera, mouse yaw/pitch, wheel zoom,
raycast collision avoidance, normalized eight-direction WASD movement, Shift
sprint, Space jump, and acceleration/deceleration. Show the operator at a clear
foreground scale while keeping the academy door, mentor, and terrace route ahead.

## Renderer

The current project selects Godot 4 Forward Mobile because the capture machine
exposes llvmpipe software Vulkan only. Forward+ also opened on this machine but
measured slower. Use MSAA 4x, 1280×720, canvas item stretch, and nearest canvas
texture filtering; PBR 3D surfaces use linear mipmapped filtering. The scene
adds a canvas shader grade and compact screen-space glow to restore the night
palette on the Mobile renderer. Wet reflections remain authored into the PBR
maps and local puddle accents; there is no full screen reflection pass.

## Phase 2 scene

Build Halden Academy plaza with a glowing entry, server lobby, terrace and wide
steps, network kiosk, Mara, security guards, hovering inspection drone,
hologram advertisement, lamps, wet pavers, rain, skyline, and a few flowering
planters.
