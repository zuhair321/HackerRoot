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
4. Press **E** near James to hear the mission introduction, or walk to the desk and press **E** to open the workstation.
5. Read the mission brief, then use the terminal to complete each listed command.
6. Open Files, Network, and Packets from the desktop sidebar. Use **Up/Down** in the terminal to recall commands. Press **Esc** or choose **Return to Hub** to move again.

The five-day campaign teaches Linux navigation and files, permissions, network inspection, diagnostics, and packet capture. Each day shifts the city lighting palette. The district uses a raised server terrace and stairs, dimensional home and transit buildings, low-poly trees and clustered hedges, worn paths, soft shadows, and neon cyberpunk details. Supported commands are simulated in GDScript; the game never invokes a host shell or real network target.

## Local save

The character profile, suit and accent colors, outfit and headwear, 3D position, campaign day, completed mission tasks, virtual files/permissions, and simulated packet events are stored at `user://hacker_root_save.json` using Godot's per-user application data directory. Older saves are moved to the new district starting point while keeping their campaign progress. **Continue Campaign** resumes the local save. Starting a new operator replaces the active campaign data.

## Current scope

- Angled third-person 3D district with grassy borders, textured paths, trees, flowers, a stepped raised terrace, safehouse, server vault with visible rack details, transit station, interactive street kiosk, James, and colored neon lighting.
- Free-roaming 3D movement, sprinting and jumping, plus character build options for callsign, three field kits, three head styles, six suit colors, and four signal accents.
- In-game desktop with Mission, Terminal, Files, Network, and Packets panels.
- Five deterministic introductory Linux/network learning missions with saved task progress.

Multiplayer, a large seamless city, complete Linux command support, advanced network simulation, and production animation/art assets remain future work. The current city and operator use hand-built low-poly meshes as a gameplay prototype, following the angled outdoor exploration style shown in the local reference images while keeping HackerRoot's original cyberpunk setting.
