#!/usr/bin/env python3
"""Convert KHR_mesh_quantization POSITION accessors to core glTF floats.

Godot 4.3 does not import KHR_mesh_quantization. The conversion preserves the
vertex coordinates and all existing node transforms, textures, normals, and
indices while changing only quantized POSITION storage to FLOAT VEC3.
"""

from __future__ import annotations

import json
import struct
import sys
from pathlib import Path


def convert(source: Path, destination: Path) -> int:
    raw = source.read_bytes()
    magic, version, total_length = struct.unpack_from("<4sII", raw, 0)
    if magic != b"glTF" or version != 2 or total_length != len(raw):
        raise ValueError(f"Not a valid GLB 2 file: {source}")

    json_length, json_type = struct.unpack_from("<II", raw, 12)
    if json_type != 0x4E4F534A:
        raise ValueError("GLB JSON chunk is missing")
    document = json.loads(raw[20 : 20 + json_length].decode("utf-8").rstrip(" \0"))
    binary_header = 20 + json_length
    binary_length, binary_type = struct.unpack_from("<II", raw, binary_header)
    if binary_type != 0x004E4942:
        raise ValueError("GLB binary chunk is missing")
    binary = raw[binary_header + 8 : binary_header + 8 + binary_length]

    position_ids = {
        primitive.get("attributes", {}).get("POSITION")
        for mesh in document.get("meshes", [])
        for primitive in mesh.get("primitives", [])
    }
    position_ids.discard(None)
    convert_ids = {
        index
        for index in position_ids
        if document["accessors"][index].get("componentType") == 5123
    }
    if not convert_ids:
        destination.write_bytes(raw)
        print(f"No quantized positions found; copied {source} unchanged")
        return 0

    replacements: dict[int, bytes] = {}
    for accessor_id in convert_ids:
        accessor = document["accessors"][accessor_id]
        if accessor.get("type") != "VEC3" or accessor.get("normalized"):
            raise ValueError(f"Unsupported quantized POSITION accessor {accessor_id}")
        view = document["bufferViews"][accessor["bufferView"]]
        stride = view.get("byteStride", 6)
        start = view.get("byteOffset", 0) + accessor.get("byteOffset", 0)
        vertices = bytearray()
        for index in range(accessor["count"]):
            x, y, z = struct.unpack_from("<3H", binary, start + index * stride)
            vertices.extend(struct.pack("<3f", float(x), float(y), float(z)))
        replacements[accessor["bufferView"]] = bytes(vertices)
        accessor["componentType"] = 5126
        accessor.pop("normalized", None)
        accessor["byteOffset"] = 0
        accessor["min"] = [float(v) for v in accessor["min"]]
        accessor["max"] = [float(v) for v in accessor["max"]]

    chunks: list[bytes] = []
    new_offset = 0
    for view_id, view in enumerate(document["bufferViews"]):
        old_offset = view.get("byteOffset", 0)
        old_length = view["byteLength"]
        if view_id in replacements:
            piece = replacements[view_id]
            view["byteStride"] = 12
        else:
            piece = binary[old_offset : old_offset + old_length]
        padding = (-new_offset) % 4
        if padding:
            chunks.append(b"\0" * padding)
            new_offset += padding
        view["byteOffset"] = new_offset
        view["byteLength"] = len(piece)
        chunks.append(piece)
        new_offset += len(piece)
    new_binary = b"".join(chunks)
    document["buffers"][0]["byteLength"] = len(new_binary)
    document["extensionsUsed"] = [x for x in document.get("extensionsUsed", []) if x != "KHR_mesh_quantization"]
    document["extensionsRequired"] = [x for x in document.get("extensionsRequired", []) if x != "KHR_mesh_quantization"]
    if not document["extensionsRequired"]:
        document.pop("extensionsRequired", None)

    json_chunk = json.dumps(document, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    json_chunk += b" " * ((-len(json_chunk)) % 4)
    new_binary += b"\0" * ((-len(new_binary)) % 4)
    output_length = 12 + 8 + len(json_chunk) + 8 + len(new_binary)
    result = (
        struct.pack("<4sII", b"glTF", 2, output_length)
        + struct.pack("<II", len(json_chunk), 0x4E4F534A)
        + json_chunk
        + struct.pack("<II", len(new_binary), 0x004E4942)
        + new_binary
    )
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_bytes(result)
    print(f"Converted {len(convert_ids)} quantized POSITION accessor(s): {source} -> {destination}")
    return 0


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("usage: convert_quantized_glb.py SOURCE.glb DESTINATION.glb")
    raise SystemExit(convert(Path(sys.argv[1]), Path(sys.argv[2])))
