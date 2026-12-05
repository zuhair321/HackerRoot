# HackerRoot Art Asset Origins

Assets authored for HackerRoot are identified as original below. Imported model
origins are recorded separately; the supplied model archives do not all include
license metadata, so those rows do not make license claims. Current 3D surface
maps and the minimap are drawn by `godot/tools/generate_cyberpunk_art.py` with
Pillow. The earlier pixel sheets and tiles are retained as unused legacy assets.

| Asset | Origin |
| --- | --- |
| `godot/assets/sprites/operator_sheet.png` | Original 32×48-per-frame cyberpunk analyst pixel art; 4 facings × 4 walk + 2 idle frames. |
| `godot/assets/sprites/mara_sheet.png` | Original 32×48-per-frame mentor sprite with a long signal coat; 4 facings × 4 walk + 2 idle frames. |
| `godot/assets/sprites/security_sheet.png` | Original 32×48-per-frame access guard sprite with an armored helmet; 4 facings × 4 walk + 2 idle frames. |
| `godot/assets/tiles/asphalt_16.png` | Original seeded 16×16 asphalt tile. |
| `godot/assets/tiles/asphalt_variant_16.png` | Original seeded 16×16 wet-asphalt variation. |
| `godot/assets/tiles/concrete_plaza_16.png` | Original seeded 16×16 concrete plaza tile. |
| `godot/assets/tiles/concrete_variant_16.png` | Original seeded 16×16 concrete variation. |
| `godot/assets/tiles/metal_grate_16.png` | Original seeded 16×16 service-grating texture. |
| `godot/assets/tiles/facade_16.png` | Original 16×16 pixel facade module with dark glass and lit window pixels. |
| `godot/assets/tiles/dirt_grass_16.png` | Original seeded 16×16 soil tile with grass patches. |
| `godot/assets/tiles/edge_grass_dirt_16.png` | Original 16×16 dithered grass-to-dirt transition. |
| `godot/assets/tiles/edge_grass_concrete_16.png` | Original 16×16 dithered grass-to-concrete transition. |
| `godot/assets/foliage/bush_billboard_32.png` | Original 32×32 transparent, layered pixel-art bush billboard. |
| `godot/assets/puddle_decal_32.png` | Original 32×32 transparent pixel puddle with cyan and magenta reflections. |
| `godot/assets/billboard_screen_64x48.png` | Original 64×48 hologram, kiosk, and SOC display artwork. |
| `godot/assets/rain_streak_4x16.png` | Original 4×16 transparent rain-streak texture. |
| `godot/assets/textures/wet_pavers_albedo.png` | Original tileable wet-paver albedo with inset stones and broken neon glints. |
| `godot/assets/textures/wet_pavers_roughness.png` | Original roughness map for wet stone and shallow pools. |
| `godot/assets/textures/wet_pavers_normal.png` | Original normal map derived from generated paver relief. |
| `godot/assets/textures/academy_facade_albedo.png` | Original repeating academy facade with varied office windows. |
| `godot/assets/textures/academy_facade_roughness.png` | Original facade roughness map. |
| `godot/assets/textures/academy_facade_normal.png` | Original normal map for facade panel relief. |
| `godot/assets/textures/hologram_screen.png` | Original holographic terminal and billboard screen texture. |
| `godot/assets/ui/plaza_minimap.png` | Original circular overhead minimap illustration. |
| `godot/assets/fonts/NotoSansMono-Regular.ttf` | Noto Sans Mono by Google, licensed under SIL Open Font License 1.1; license text is included at `godot/assets/fonts/OFL-1.1-Noto.txt`. |
| `godot/scripts/world/cyber_character.gd` | Original procedural 3D operator, mentor, and security models built from Godot meshes. |
| `godot/scripts/world/cyberpunk_world.gd` | Original procedural 3D Halden Academy plaza, buildings, props, and lighting. |
| `godot/scripts/ui/neon_grade.gdshader` | Original screen-space night grade and compact glow treatment for the Mobile renderer. |
| `godot/assets/models/cyborg/cyborg-rigged.glb` and its texture files | User-provided rigged cyborg model copied from `3d models/cyborg-rigged.glb`; no license metadata was available alongside the source file. |
| `godot/assets/models/mara/mara-rigged.glb` | Exported from user-provided `3d models/Blend/Freya.blend`, extracted from `3d models/Blend.rar`; the archive contained no license or attribution file. The Unity humanoid rig and skinned meshes are included in the GLB. |
| `godot/assets/models/cyber_kit/Character/Character.gltf` | User-provided animated character model from `3d models/Character-20261203T194421Z-1-001.zip`; the archive contains no license or attribution file. |
| `godot/assets/models/gunslinger/source/waifu023.glb` and its texture files | User-provided gunslinger model extracted from `3d models/leather-corset-gunslinger-png-to-stl-supavoxel.zip`; no license metadata was included in the archive. |
| `godot/assets/models/stoic_statue/source/model_godot43.glb` and its texture files | User-provided statue extracted from `3d models/statue-of-a-stoic-stance.zip`; vertex positions were mechanically converted from `KHR_mesh_quantization` to float storage for Godot 4.3. No license metadata was included in the archive. |
| `godot/assets/models/environment/desktop-workstation.glb` | “Desktop Computer Set” by vinish.dev, CC BY 4.0, converted from the user-provided OBJ archive. [Source](https://vinish.dev/free-3d-models/computers#desktop-computer-set). |
| `godot/assets/models/environment/dual-monitor-setup.glb` | “Dual Monitor Setup” by vinish.dev, CC BY 4.0, converted from the user-provided OBJ archive. [Source](https://vinish.dev/free-3d-models/monitors-and-tvs#dual-monitor-setup). |
| `godot/assets/models/environment/gaming-pc.glb` | “Gaming PC” by vinish.dev, CC BY 4.0, converted from the user-provided OBJ archive. [Source](https://vinish.dev/free-3d-models/computers#gaming-pc). |
| `godot/assets/models/environment/server-rack.glb`, `rack-server.glb`, `network-switch.glb`, `room-air-conditioner.glb` | “Server Rack”, “Rack Server”, “Network Switch”, and “Room Air Conditioner” by vinish.dev, CC BY 4.0, converted from the user-provided OBJ archives. [Server-room assets](https://vinish.dev/free-3d-models/server-room). |
| `godot/tools/convert_quantized_glb.py` | Original utility that makes the user-provided quantized GLB importable in Godot 4.3 while preserving its geometry and materials. |
