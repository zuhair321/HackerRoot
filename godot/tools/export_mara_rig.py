"""Export the supplied Freya Blender character and Unity humanoid rig to GLB.

Run with Blender's Python, for example:
  blender --background --python godot/tools/export_mara_rig.py
"""

from pathlib import Path
import bpy

PROJECT_ROOT = Path(__file__).resolve().parents[2]
SOURCE = PROJECT_ROOT / "3d models" / "Blend" / "Freya.blend"
OUTPUT = PROJECT_ROOT / "godot" / "assets" / "models" / "mara" / "mara-rigged.glb"


def include_collections(layer_collection):
    layer_collection.exclude = False
    layer_collection.hide_viewport = False
    for child in layer_collection.children:
        include_collections(child)


bpy.ops.wm.open_mainfile(filepath=str(SOURCE))
include_collections(bpy.context.view_layer.layer_collection)
rig = bpy.data.objects["Unity_Rig"]
meshes = [
    obj for obj in bpy.context.scene.objects
    if obj.type == "MESH"
    and any(mod.type == "ARMATURE" and mod.object == rig for mod in obj.modifiers)
]

for obj in bpy.context.view_layer.objects:
    obj.select_set(False)
rig.select_set(True)
for obj in meshes:
    obj.select_set(True)
bpy.context.view_layer.objects.active = rig

OUTPUT.parent.mkdir(parents=True, exist_ok=True)
print(f"Exporting {len(rig.data.bones)} bones and {len(meshes)} skinned meshes")
bpy.ops.export_scene.gltf(
    filepath=str(OUTPUT),
    export_format="GLB",
    use_selection=True,
    export_skins=True,
    export_animations=True,
    export_apply=False,
    export_yup=True,
    export_materials="EXPORT",
    export_image_format="AUTO",
)
print(f"Wrote {OUTPUT} ({OUTPUT.stat().st_size:,} bytes)")
