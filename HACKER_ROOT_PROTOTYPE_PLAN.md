# HACKER ROOT — Prototype Plan

**Purpose:** Turn the current command-line campaign into a small, polished, single-player game prototype that demonstrates the core promise: explore a cyberpunk world, learn practical cybersecurity concepts by doing, and see the simulated systems respond to the player's actions.

**Product vision source:** `HACKER_ROOT_FULL_FUNCTIONALITY.txt`  
**Current prototype:** `game/README.md` and the Node.js campaign under `game/`  
**Target platform:** Windows PC first, with Steam as the intended distribution channel. Linux support can follow once the Windows build and input/UI behavior are stable.

## 1. Product direction

HACKER ROOT is envisioned as an open-world cybersecurity RPG with a virtual Linux workstation, network simulator, story missions, fictional security labs, and eventually social and career systems. The full specification is a long-term vision, not the scope of the first playable build.

For the first prototype, use a **small, district-based open world** rather than attempting a huge seamless city. The player can move around a compact cyberpunk hub, talk to a few characters, accept a mission, and use the workstation/network lab to complete it. Districts can be added as separate scenes and loaded when entered.

The prototype is single-player and offline. Keep mission outcomes deterministic and all offensive cybersecurity activities confined to fictional simulated targets.

## 2. Prototype goals

The prototype is successful when a new player can:

1. Start a new campaign and understand the controls and premise.
2. Explore a compact hub and find the workstation or mission contact.
3. Accept and complete a short story mission.
4. Use a simulated Linux terminal and virtual files without executing host commands.
5. Inspect a small simulated network and capture/inspect generated packets.
6. Receive clear feedback explaining what their actions did and why.
7. Save, quit, and resume campaign progress.

## 3. First playable scope

### World and story

- One compact cyberpunk hub district with a few connected interiors.
- Player movement, camera, collision, interaction prompts, and basic accessibility settings.
- A small cast of characters: a mentor, a mission contact, and one local technician.
- One introductory story arc spanning five short missions inspired by the existing Days 1–5 campaign.
- Mission briefings, objectives, hints, completion feedback, and short debriefs.

### Virtual workstation

- Desktop-style workstation screen with terminal, file browser, and basic system/network panels.
- Safe simulated shell for the current curriculum: identity/navigation, file operations, permissions, basic network inspection, and packet capture.
- Virtual filesystem, users, ownership, and permissions.
- Useful command help and understandable errors.
- No shelling out to the host OS and no access to public targets.

### Network lab

- A small predefined topology: player workstation, gateway, and fictional target/server.
- Show device/interface state, IP/MAC details, DNS names, routes, and listening services.
- Simulate ping and traceroute from the in-game workstation.
- Capture simulated packets and inspect derived headers.
- A simple visual topology view. Full drag-and-drop editing is a later milestone.

### Campaign and saves

- Data-driven mission definitions with stable IDs, learning objectives, prerequisites, tasks, hints, and validation.
- Track progress from actual simulated state/results, not command text alone.
- Automatically unlock the next mission after validation.
- Versioned local save data for campaign progress and virtual workstation state.

## 4. Explicitly deferred

Do not include these in the first prototype unless the core loop is already polished:

- Online accounts, multiplayer, chat, organizations, matchmaking, and tournaments.
- Massive seamless world, procedural city, day/night/weather simulation, or NPC memory systems.
- Full Packet Tracer parity, a large device catalog, full Cisco-style CLI, or advanced routing protocols.
- Live internet browsing, real target scanning, arbitrary code execution, or real malware.
- Red/Blue competitive matches, SOC platform, forensics, cloud labs, and user-generated labs.
- Certifications, job marketplace, economy/marketplace, recruiter tools, and public profiles.
- AI-generated missions or AI-controlled rewards.

These systems need separate design, security, and operational planning after the prototype proves the gameplay loop.

## 5. Recommended technology stack

### Game client

- **Engine:** Godot 4.x, pinned to a specific stable minor release for the project.
- **Primary language:** GDScript for scenes, gameplay, UI, and simulation integration. It keeps iteration quick and avoids introducing a second language while the project is being built through AI-assisted coding.
- **Rendering/world:** Godot 3D for the open-world hub if the chosen art style is 3D; build the environment from compact districts/scenes and stream/load them as needed. If the art direction becomes isometric/pixel art, the same engine supports 2D instead; decide before producing large amounts of art.
- **UI:** Native Godot Control nodes and theme resources for menus, workstation, terminal, inventory, mission panels, and topology view.
- **Input:** Godot Input Map actions for keyboard/mouse first, with controller bindings designed into the action map.

### Game and simulation architecture

- Keep the Linux and network simulators as deterministic game logic modules. They may be implemented in GDScript for the prototype or ported from the existing Node.js logic after behavior is documented.
- Expose simulator operations through narrow APIs/signals, for example `execute_command`, `get_filesystem_snapshot`, `send_ping`, `start_capture`, and `inspect_packet`.
- Keep UI code separate from mission rules and simulation state.
- Store mission content as versioned Godot Resources or JSON data with schema validation. Use the same structure across missions.
- Treat all player-facing hacking as simulated commands against game-owned fictional targets. Never call the operating system shell or public network from the game terminal.

### Persistence

- Local save files under Godot's `user://` path, with a save schema version and migration strategy.
- Save campaign progress, mission state, player options, and virtual computer state.
- Use SQLite only if local data becomes relational/large enough to justify it; do not add a database server for an offline single-player prototype.

### Online services (later)

- No backend is required for the offline prototype.
- If multiplayer/accounts are approved for a later release, choose a dedicated authoritative server architecture before adding online progression or valuable rewards.
- Keep client save data distinct from any future server-authoritative account/progression data.
- Select backend language, database, hosting, and networking library after multiplayer scope, budget, and expected concurrency are confirmed. Do not lock these prematurely.

### Source control and Steam

- **Version control:** Git, with a private GitHub repository as remote backup/collaboration when configured. Use small commits and separate branches or clearly coordinated ownership for concurrent edits.
- **Distribution:** Export Windows builds from Godot and upload them through Steamworks SteamPipe when the game is ready. Steamworks publishing is a distribution step, not a runtime dependency.
- Keep Steam-specific features (achievements, cloud saves, overlay) behind a small adapter so the prototype can run without Steam during development.

## 6. Architecture overview

```text
Godot Client
├── World scenes and player controller
├── Interaction and dialogue systems
├── Mission/campaign coordinator
├── Workstation UI
│   ├── Terminal view ──> Safe command simulator
│   ├── File browser ───> Virtual filesystem
│   └── Network lab ───> Deterministic network simulator
├── Save/load service
└── Steam adapter (optional, later)
```

The mission coordinator requests actions from the simulation and validates resulting state. The UI displays the results; it does not directly grant mission completion or rewards.

## 7. Implementation phases

### Phase 0 — Decisions and project foundation

- Confirm 2D vs 3D visual direction, Windows-first target, and single-player prototype scope.
- Create a Godot project and Git repository; preserve the Node.js prototype as a reference until the port is verified.
- Define folder conventions, naming, save schema version, and how mission/simulator APIs are called.
- Create a tiny graybox test scene before producing final art.

**Exit check:** The project opens and runs from the Godot editor and exports a basic Windows build.

### Phase 1 — Core game feel

- Implement player movement, camera, collision, interaction prompts, and a compact graybox hub.
- Add pause/settings menu and a simple new-game flow.
- Add temporary audio/visual feedback for interactions.

**Exit check:** The player can move around the hub, interact with the workstation, and return to the world.

### Phase 2 — Workstation slice

- Build the workstation screen and terminal panel.
- Port/connect the safe virtual filesystem and the essential Days 1–2 commands.
- Add command history, help, validation, and useful error messages.
- Persist and restore workstation state locally.

**Exit check:** File/permission tasks change virtual state correctly and still work after save/load.

### Phase 3 — Network and packet slice

- Add the predefined fictional network topology and network inspection view.
- Implement deterministic DNS, IP/interface display, ping, traceroute, and packet capture.
- Render packet details from simulator events.

**Exit check:** Player-generated simulated traffic appears in capture and packet inspection matches the simulation state.

### Phase 4 — Campaign vertical slice

- Convert Days 1–5 into short mission data with briefings, hints, validation, and debriefs.
- Add mission board/contact interaction in the hub.
- Add mission unlocking and campaign saves.
- Tune task order and onboarding based on a first-time player walkthrough.

**Exit check:** A player can complete the introductory arc from a new save without developer instructions.

### Phase 5 — Polish and Steam-ready prototype

- Replace graybox art where practical, improve sound and feedback, add accessibility basics, and profile performance.
- Handle corrupted/older save data with recovery or migration behavior.
- Test clean Windows exports on a machine without the editor installed.
- Prepare store assets and Steamworks setup only when the build and scope are ready.

**Exit check:** The prototype launches, saves, resumes, and completes its vertical slice reliably in a packaged Windows build.

## 8. Acceptance criteria

- The game runs without Node.js installed on the player's computer.
- The virtual terminal cannot execute host shell commands or reach real external systems.
- Supported commands validate syntax and modify simulated state where appropriate.
- Filesystem ownership and owner/group/other permissions are applied consistently.
- Mission completion requires the expected simulated result and cannot be triggered by a UI click alone.
- Packet details are generated from captured simulated events.
- Campaign and workstation progress survive a normal quit/relaunch.
- UI remains usable at common PC resolutions and supports keyboard navigation for core menus.
- The first-time player can understand the goal and finish the five-mission slice without external instructions.

## 9. Current project status

- The existing `game/` directory is a Node.js terminal prototype, not yet a Godot game.
- It contains a virtual filesystem, command engine, basic simulated network, packet capture, and five campaign days.
- Mission matching/progression and several filesystem/permission behaviors have received initial implementation work.
- The full visual workstation, open-world movement, Godot project, save system, and Steam integration remain to be built.
- Cursor's visual interface work should be treated as a design/prototype contribution until it is integrated into the chosen Godot client architecture.

## 10. Open decisions before building the full game

1. Is the intended art direction 2D/isometric, stylized 3D, or another format?
2. Is the first Steam release strictly single-player, or is online multiplayer required at launch?
3. Which Windows hardware range should the open-world prototype target?
4. Should the initial Linux/network simulation be ported to GDScript, or kept as a local development service during transition?
5. Which city district and mission make the strongest first playable vertical slice?

**Recommended default:** stylized 3D compact hub, Windows-first, single-player offline, Godot 4 + GDScript, local versioned saves, and purely simulated cybersecurity systems.
