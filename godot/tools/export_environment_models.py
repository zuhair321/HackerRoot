"""Convert supplied OBJ prop packs to GLB for Godot.

Run with Blender's Python:
  blender --background --python godot/tools/export_environment_models.py

The source ZIP archives remain untouched. GLBs include their material images.
"""

from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile
import bpy


PROJECT_ROOT = Path(__file__).resolve().parents[2]
OUTPUT_DIR = PROJECT_ROOT / "godot" / "assets" / "models" / "environment"
MODELS = {
    "desktop-computer-set-obj.zip": ("desktop-computer-set.obj", "desktop-workstation.glb"),
    "server-rack-obj.zip": ("server-rack.obj", "server-rack.glb"),
    "rack-server-obj.zip": ("rack-server.obj", "rack-server.glb"),
    "network-switch-obj.zip": ("network-switch.obj", "network-switch.glb"),
    "room-air-conditioner-obj.zip": ("room-air-conditioner.obj", "room-air-conditioner.glb"),
    "gaming-pc-obj.zip": ("gaming-pc.obj", "gaming-pc.glb"),
    "dual-monitor-setup-obj.zip": ("dual-monitor-setup.obj", "dual-monitor-setup.glb"),
}


def export_model(archive_name: str, obj_name: str, output_name: str, work_dir: Path) -> None:
    extract_dir = work_dir / Path(archive_name).stem
    extract_dir.mkdir(parents=True, exist_ok=True)
    with ZipFile(PROJECT_ROOT / "3d models" / archive_name) as archive:
        archive.extractall(extract_dir)

    obj_path = extract_dir / obj_name
    if not obj_path.is_file():
        raise FileNotFoundError(obj_path)

    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.wm.obj_import(
        filepath=str(obj_path),
        forward_axis="NEGATIVE_Z",
        up_axis="Y",
        use_split_objects=True,
        use_split_groups=False,
        validate_meshes=True,
    )
    imported = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    if not imported:
        raise RuntimeError(f"No mesh objects imported from {archive_name}")
    bpy.ops.object.select_all(action="DESELECT")
    for obj in imported:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = imported[0]

    output_path = OUTPUT_DIR / output_name
    output_path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=str(output_path),
        export_format="GLB",
        use_selection=True,
        export_skins=False,
        export_animations=False,
        export_apply=False,
        export_yup=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
    )
    print(f"EXPORTED {archive_name} -> {output_path} ({output_path.stat().st_size:,} bytes)")


with TemporaryDirectory(prefix="hackerroot-props-") as temporary:
    work_dir = Path(temporary)
    for archive, (obj, output) in MODELS.items():
        export_model(archive, obj, output, work_dir)
