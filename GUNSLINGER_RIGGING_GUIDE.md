# HACKER ROOT — Gunslinger 3D Rigging & Catwalk Animation Guide

This guide walks you through rigging the `waifu023.glb` gunslinger model in Blender for a proper **catwalk walk cycle** with hip sway, shoulder counter-rotation, spine bob, and weight shift — then exporting to Godot 4.

---

## Part 1: Blender Setup

### 1.1 Import the Model
1. Open Blender 4.x
2. Delete the default cube (select → X → Delete)
3. File → Import → glTF 2.0 → select `waifu023.glb`
4. The model appears at world origin. Select the armature if one exists; if not, you'll create one.

### 1.2 Check Model Pivot
- Select the gunslinger mesh → look at the orange pivot dot
- If pivot is at the **feet**, set `model_vertical_offset ≈ 0.0` in Godot
- If pivot is at the **center/hips**, set `model_vertical_offset ≈ 0.9` (× scale 1.7 = ~1.53)
- If pivot is at the **head**, set negative offset

---

## Part 2: Armature & Rigging

### 2.1 Create Armature
1. Select the gunslinger mesh
2. Shift+A → Armature → Single Bone
3. Rename bone: `Hips`
4. Enter Edit Mode (Tab)
5. Extrude (E) bones to build this hierarchy:

```
Hips
├── Spine
│   └── Chest
│       ├── LeftShoulder
│   │   │   └── LeftArm
│   │   │       └── LeftForearm
│   │   │           └── LeftHand
│   │   └── RightShoulder
│   │       └── RightArm
│   │           └── RightForearm
│   │               └── RightHand
│   ├── LeftUpLeg
│   │   └── LeftLeg
│   │       └── LeftFoot
│   └── RightUpLeg
│       └── RightLeg
│           └── RightFoot
└── Neck
    └── Head
```

### 2.2 Bone Naming (must match CyberCharacter `_configure_mechanics_bones`)
Use these exact names so Godot procedural mechanics work:

| Bone Name | Purpose |
|-----------|---------|
| `Hips` | Hip sway (left-right translation) |
| `Spine` | Spine bob (vertical + slight Z) |
| `Chest` | Chest movement |
| `LeftShoulder` | Counter-rotation Z |
| `RightShoulder` | Counter-rotation Z (opposite) |

### 2.2 Parent Armature to Mesh
1. Select mesh first, then armature (shift-click)
2. Ctrl+P → **With Automatic Weights**
3. Blender creates vertex groups and binds mesh to bones

### 2.3 Weight Painting (Critical for Clean Deformation)
1. Select mesh → Weight Paint mode
2. Select each bone in the armature dropdown
3. Paint weights so:
   - `Hips` influences pelvis/upper thighs
   - `LeftUpLeg`/`LeftLeg` influence left leg only
   - `RightUpLeg`/`RightLeg` influence right leg only
   - `Spine`/`Chest` influence torso
   - `LeftShoulder`/`RightShoulder` influence arms only
4. Use **Smooth** brush to blend transitions between leg/torso
5. Check for mesh tearing at hips — adjust `Hips` vs `LeftUpLeg`/`RightUpLeg` weights

---

## Part 3: Catwalk Walk Cycle Animation

### 3.1 Set Up Timeline
1. Switch to Animation workspace
2. Set end frame to **48** (2 seconds at 24fps for one full walk cycle: left foot forward + right foot forward)
3. Set fps to **24**

### 3.2 Catwalk Pose Reference
A catwalk walk has:
- **Hip sway**: Hips move left/right ~6cm as weight shifts
- **Shoulder counter-rotation**: Shoulders rotate opposite to hips
- **Spine bob**: Torso bobs up/down ~3cm each step
- **Foot planting**: One foot always on ground, other swings through
- **Arms swing**: Opposite arm to leg (left arm forward when right leg forward)

### 3.3 Keyframe the Walk Cycle (48 frames)

| Frame | Pose |
|-------|------|
| 1 | Left foot forward, right foot back. Weight on left leg. Hips shifted left. |
| 7 | Both feet near center. Weight shifting. Hips centered. |
| 13 | Right foot forward, left foot back. Weight on right leg. Hips shifted right. |
| 19 | Both feet near center. |
| 25 | Left foot forward again (cycle repeats). |

### 3.4 Animate Key Bones

#### Hips (y-translation + z-rotation)
- Frame 1: `location.y = -0.06` (left shift), `rotation.z = 0.02`
- Frame 13: `location.y = 0.06` (right shift), `rotation.z = -0.02`
- Insert Location + Rotation keyframes on frames 1, 7, 13, 19, 25
- Set interpolation to **Linear** for all hip keys

#### Spine (z-rotation + y-location)
- Frame 1: `rotation.x = -0.03` (slight forward lean), `location.y = 0.015` (up)
- Frame 13: `rotation.x = 0.03`, `location.y = -0.015` (down)
- Insert Location + Rotation keys frames 1, 7, 13, 19, 25

#### Chest (y-location + z-rotation)
- Frame 1: `location.y = 0.01`, `rotation.z = 0.02` (counter to hips)
- Frame 13: `location.y = -0.01`, `rotation.z = -0.02`

#### LeftShoulder / RightShoulder (z-rotation counter-phase)
- Frame 1: LeftShoulder `rot.z = 0.04`, RightShoulder `rot.z = -0.04`
- Frame 13: LeftShoulder `rot.z = -0.04`, RightShoulder `rot.z = 0.04`

#### LeftUpLeg / RightUpLeg (walk swing)
- Frame 1: LeftUpLeg `rot.x = -0.3` (forward), RightUpLeg `rot.x = 0.3` (back)
- Frame 13: LeftUpLeg `rot.x = 0.3`, RightUpLeg `rot.x = -0.3`
- Frame 25: Same as frame 1

#### LeftLeg / RightLeg (knee bend)
- Frame 1: LeftLeg `rot.x = 0.2` (slight bend), RightLeg `rot.x = 0.05` (straight)
- Frame 7: LeftLeg `rot.x = 0.05`, RightLeg `rot.x = 0.2`
- Frame 13: LeftLeg `rot.x = 0.05`, RightLeg `rot.x = 0.2`

#### LeftFoot / RightFoot (floor contact)
- Frame 1: LeftFoot `location.z = 0` (planted), RightFoot `location.z = 0.05` (lifted)
- Frame 7: LeftFoot `location.z = 0.05`, RightFoot `location.z = 0`
- Frame 13: LeftFoot `location.z = 0`, RightFoot `location.z = 0.05`
- Keep planted foot's z at 0 throughout its stance phase

### 3.5 Set Interpolation
- Select all keyframes in Dope Sheet → **T** → **Linear**
- This prevents Blender's default Bezier easing from making movement floaty

---

## Part 4: Export to Godot

### 4.1 Export Settings
1. File → Export → glTF 2.0
2. Choose `waifu023_rigged.glb`
3. Settings:
   - **Include: Selected Objects** (select armature + mesh)
   - **Transform: Apply Modifiers** ✓
   - **Transform: +Y Up** (Godot convention)
   - **Armature: Only Deform Bones** ✗ (keep all bones for mechanics)
   - **Animations: All Actions** ✓
   - **Armature: GLTF+** (blender extensions)
   - **Sample Animations** ✓ (bake to frames)
   - **Sample Animations FPS: 24**

### 4.2 Verify in Blender
1. Play animation (Space) — hips should sway, shoulders counter-rotate, feet plant cleanly
2. Scrub through frames — no mesh tearing at hips/knees

---

## Part 5: Godot Integration

### 5.1 Replace the GLB
Replace `res://assets/models/gunslinger/source/waifu023.glb` with your rigged version.

### 5.2 Godot Import Settings
After Godot re-imports, click `waifu023.glb.import` and set:
```
meshes/ensure_tangents=true
meshes/generate_lods=false
skins/use_named_skins=true
animation/import=true
animation/fps=24
animation/trimming=false
```

### 5.3 Animation Names in CyberCharacter
The `CyberCharacter` script looks for these names (with fallbacks):
- Idle: `Idle`, `Idle_Neutral`, `idle`, `Idle_Cycle`, `Idle_Loop`
- Walk: `Walk`, `walk`, `Walk_Cycle`, `Walk_Fwd`, `locomotion_walk`
- Run: `Run`, `run`, `Run_Cycle`, `Run_Fwd`, `locomotion_run`

Name your Blender actions accordingly (e.g., `Walk`, `Run`, `Idle`).

### 5.4 Inspector Tuning (Gunslinger3D node)
After export, adjust in Godot Inspector:

| Parameter | Start Value | What It Does |
|-----------|-------------|--------------|
| Model Scale | 1.7 | Character size |
| Model Vertical Offset | 1.2 | Lifts feet to ground |
| Anim Speed Multiplier | 1.0 | Overall animation speed |
| Hip Sway Amount | 0.06 | Left-right hip movement |
| Shoulder Counter Amount | 0.04 | Opposite shoulder rotation |
| Spine Bob Amount | 0.03 | Torso up/down bob |
| Body Mechanics Speed | 14.0 | Speed of procedural sway |

---

## Part 5: Troubleshooting

| Problem | Fix |
|---------|-----|
| Mesh tears at hips | Repaint weights: reduce `Hips` influence on thigh, increase `LeftUpLeg`/`RightUpLeg` |
| Feet slide while walking | Increase `Anim Speed Multiplier` or bake animation at matching speed |
| Character sinks into ground | Increase `Model Vertical Offset` (0.2 increments) |
| Character floats | Decrease `Model Vertical Offset` |
| Shoulders don't counter-rotate | Check `_find_bone` found `LeftShoulder`/`RightShoulder` (check bone names match) |
| Animation plays once then stops | Ensure AnimationTree `loop_mode = LOOP_LINEAR` on all clips |

---

## Part 6: Quick Godot Checklist

```
[ ] Model imported at correct scale (1.7)
[ ] Feet at ground level (adjust Model Vertical Offset)
[ ] Walk animation loops seamlessly
[ ] Hips sway left-right as weight shifts
[ ] Shoulders counter-rotate opposite hips
[ ] AnimationTree blend idle→walk→run smooth
[ ] Mara (stoic statue) same scale 1.7, feet on ground
```

---

## Summary

The Godot side is now set up with:
- **AnimationTree** blend tree (idle ↔ walk → run)
- **Procedural catwalk mechanics** (hip sway, shoulder counter-rotation, spine bob)
- **Exported tunables** for scale, offset, anim speed, sway amounts

You just need to **rig and animate in Blender** following Part 2 & 3, export as GLB, replace the file, and tune the Inspector values.
