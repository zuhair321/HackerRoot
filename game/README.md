# HACKER ROOT — Campaign Prototype (Days 1–5)

A captivating, single-player cybersecurity learning RPG prototype. Play in your browser — no multiplayer, no real network access, everything is simulated.

## What's Built & Working

### Web Desktop UI (`game/ui/desktop/`)
- **Boot sequence** — simulated kernel boot with `[ OK ]` messages on launch
- **Story intro** — narrative welcome on first campaign start
- **7 draggable/resizable windows**: Terminal, Files, Editor, System Monitor, Network Topology, Mission, Packets
- **Terminal** — command history (up/down arrows), output coloring, prompt showing `user@hostname:cwd`
- **File manager** — directory listing, new file/folder, open, delete, navigate up
- **Editor** — read/write simulated files
- **System Monitor** — interfaces, routes, CPU/memory gauges
- **Network Topology** — drag devices, cable them, mark links up/down, ping from inspector
- **Mission panel** — day objectives, task checklist, progress tracking, day-complete ceremony
- **Packets** — capture status, packet table with source/dest/protocol/size
- **Save flash** — "Saved" indicator pulses after each command
- **Day-complete modal** — ceremony when each day's missions finish

### Simulation Engine (`game/simulation/`)
- **VirtualComputer** — filesystem, users/groups, permissions (chmod/chown/sudo), save/load state
- **CommandEngine** — 40+ commands: whoami, pwd, ls, cd, mkdir, touch, cat, head, tail, find, grep, wc, chmod, chown, sudo, apt, dpkg, ps, top, kill, systemctl, df, du, free, ip, ping, ss, hostnamectl, traceroute, capture, packets, inspect, tcpdump, echo, clear, nano, man, history, journalctl
- **NetworkEngine** — interfaces (eth0, lo, wlan0), IP/MAC/DNS, routing table, ARP cache, listening services, ping/traceroute simulation
- **PacketEngine** — packet capture, listing, inspection with Ethernet/IP/transport headers, encapsulation display
- **DesktopSession** — bridges UI to simulation, save/load to `~/.hackerroot/campaign-v1.json`

### Campaign (`game/campaign/missions/MissionLoader.js`)
- **Day 1 — First Contact**: whoami, pwd, ls, mkdir, touch, cat
- **Day 2 — System Explorer**: touch, chmod, ls, sudo chown (permissions & ownership)
- **Day 3 — The Network**: ip addr, hostnamectl, ss, ping (IP/MAC/DNS/ports)
- **Day 4 — Network Tools**: ip, ss, traceroute, ping
- **Day 5 — Packet Hunter**: capture start/stop, ping, packets, inspect, tcpdump

Mission completion validates **actual simulated state** (not just command text), per the prototype plan.

### Server (`game/ui/desktop/server.js`)
- Express server on `http://localhost:8070`
- API routes: `/api/session`, `/api/new-campaign`, `/api/command`, `/api/files`, `/api/file`, `/api/topology`, `/api/health`
- Serves the web desktop UI

## Run

```bash
cd /home/zuhair/Projects/HackerRoot/game
node ui/desktop/server.js
```
Then open `http://localhost:8070` in a browser.

## Save Location
`~/.hackerroot/campaign-v1.json` — versioned local save (day, missions, filesystem, network, topology).

## Design Decisions (per prototype plan)
- **Single-player only** — no multiplayer, chat, organizations, or online features
- **Safe simulation** — no host shell access, no real network targets, fictional domains only
- **Godot port is Phase 0+** — this web desktop is the playable prototype; the full game will be ported to Godot 4/GDScript per `HACKER_ROOT_PROTOTYPE_PLAN.md`
