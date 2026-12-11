# HACKER ROOT — Godot playable slice

This is the first native game-client prototype. It is separate from the Node.js browser workstation under `../game/`.

## Run

Open this folder as a project in Godot 4.3 or newer, then press **F6/F5** or run:

```bash
godot --path .
```

## Play

1. Choose **New Operator**.
2. Choose a callsign, field kit, headwear, suit tone, and signal accent.
3. Explore the angled 3D district. Use **WASD** or the arrow keys to walk, **Shift** to sprint, and **Space** to jump. The camera follows from above and behind while keeping the operator low in frame and the path ahead visible.
4. Talk to Mara for the story missions, or walk to the desk and press **E** to open the workstation.
5. The desk opens the Kali terminal, mission brief, and read-only PC information. On Windows with Kali WSL installed, basic shell and file commands run in WSL inside `~/HackerRootGame`. Network tools use the private game lab simulator.
6. Type `help` to see supported commands. On Windows, install Kali WSL with `wsl --install kali-linux` if the game reports that it is missing. Use **Esc** or **Return to Hub** to leave the workstation.

The ten-day campaign progresses from Linux navigation and file permissions through network discovery, packet analysis, and web investigation. Players must explore the district to find the current day's field notes; each page gives the full command sequence and explains what to look for. Notes unlock in order, and the terminal blocks mission steps until the current page is read and earlier steps are complete. Each case closes with a debrief; successful steps award saved learning XP and rank progress. On Windows, common shell and filesystem commands execute in a dedicated WSL home folder; other platforms retain the built-in training simulation. Network commands always return simulated results from the game's private `10.77.0.0/24` lab and cannot send traffic to public internet targets. The Nexus test server is `nexus.local` (`10.77.0.62`); its services are presented through the campaign's fictional lab rather than real external targets. PC Info reads host specifications without changing the host machine. Each day shifts the city lighting palette. The district uses a raised server terrace and stairs, dimensional home and transit buildings, low-poly trees and clustered hedges, worn paths, soft shadows, and neon cyberpunk details.

## Local save

The character profile, suit and accent colors, outfit and headwear, 3D position, campaign day, completed mission tasks, virtual files/permissions, and simulated packet events are stored at `user://hacker_root_save.json` using Godot's per-user application data directory. Older saves are moved to the new district starting point while keeping their campaign progress. **Continue Campaign** resumes the local save. Starting a new operator replaces the active campaign data.

## Current scope

- Angled third-person 3D district with grassy borders, textured paths, trees, flowers, a stepped raised terrace, safehouse, server vault with visible rack details, transit station, interactive street kiosk, James, and colored neon lighting.
- Rear network campus with a detailed server room and rack, overhead color-coded backbone cabling, a modular cable exhibit, and a globe/projector display that visualizes UDP datagrams and internet routes. Download sources and license notes are in `../3d models/Downloaded_Free_Assets/README.md`.
- Free-roaming 3D movement, sprinting and jumping, plus character build options for callsign, three field kits, three head styles, six suit colors, and four signal accents.
- In-game Kali terminal, Mission panel, and read-only PC Info panel; Windows builds use an installed Kali WSL distro for basic shell and file commands, while network tools stay in the private lab simulator.
- Ten progressive Linux/network missions with physical field notes, ordered command steps, case debriefs, saved learning XP/ranks, and command-driven completion. Day 1 is a 30-command shell fundamentals lesson covering identity, navigation, listings, files, text inspection, and cleanup.

Multiplayer, a large seamless city, complete Linux command support, advanced network simulation, and production animation/art assets remain future work. The current city and operator use hand-built low-poly meshes as a gameplay prototype, following the angled outdoor exploration style shown in the local reference images while keeping HackerRoot's original cyberpunk setting.
