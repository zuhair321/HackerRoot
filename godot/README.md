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
5. The desk opens **Kali VM**. Download the official prebuilt QEMU image once, then boot directly into its desktop inside the game.
6. Sign in with the image’s default `kali` / `kali` credentials. The VM requires QEMU, 7-Zip, and about 2 GB of host RAM while running.
7. The story missions still offer a separate **Training Shell** and simulated Files/Network/Packets apps. Press **Esc** or choose **Return to Hub** to move again.

The five-day campaign teaches Linux navigation and files, permissions, network inspection, diagnostics, and packet capture through its Training Shell. Each day shifts the city lighting palette. The district uses a raised server terrace and stairs, dimensional home and transit buildings, low-poly trees and clustered hedges, worn paths, soft shadows, and neon cyberpunk details. The Training Shell remains simulated; Kali runs as a QEMU guest on a separate restricted lab network.

## Full Kali Linux workstation

The **Kali VM** app downloads Kali's official 2026.3 prebuilt QEMU archive (about 3.9 GB), verifies the published SHA-256, extracts its ready-to-run QCOW2 disk, and saves it under Godot's per-user data directory in `kali_vm/`. The archive is not bundled in the repository or game build. QEMU and 7-Zip are host prerequisites. There is no OS installer step. Keyboard and mouse input and the guest framebuffer are bridged through a local RFB connection. The image's default login is `kali` / `kali`.

Kali receives a QEMU user-mode adapter on a private `10.77.0.0/24` network. QEMU's `restrict=on` blocks host-LAN and public-internet routing; explicit guest-forward rules expose only game-owned services: Halden Academy at `10.77.0.60` (SSH/HTTP) and Archive Node at `10.77.0.61` (HTTP). The VM can ping its private gateway at `10.77.0.1`. The game’s Training Shell continues to simulate ping and scans across the wider fictional topology. The VM does not share host folders. QEMU/KVM acceleration is used when available, with software emulation as fallback. The multi-gigabyte download and first extraction are performed when the player chooses **Download Kali VM**; they are not bundled in the game build.

## Local save

The character profile, suit and accent colors, outfit and headwear, 3D position, campaign day, completed mission tasks, virtual files/permissions, and simulated packet events are stored at `user://hacker_root_save.json` using Godot's per-user application data directory. Older saves are moved to the new district starting point while keeping their campaign progress. **Continue Campaign** resumes the local save. Starting a new operator replaces the active campaign data.

## Current scope

- Angled third-person 3D district with grassy borders, textured paths, trees, flowers, a stepped raised terrace, safehouse, server vault with visible rack details, transit station, interactive street kiosk, James, and colored neon lighting.
- Free-roaming 3D movement, sprinting and jumping, plus character build options for callsign, three field kits, three head styles, six suit colors, and four signal accents.
- In-game desktop with a QEMU-backed full Kali VM panel, plus separate Training Shell, Mission, Files, Network, and Packets panels.
- Five deterministic introductory Linux/network learning missions with saved task progress.

Multiplayer, a large seamless city, complete Linux command support, advanced network simulation, and production animation/art assets remain future work. The current city and operator use hand-built low-poly meshes as a gameplay prototype, following the angled outdoor exploration style shown in the local reference images while keeping HackerRoot's original cyberpunk setting.
