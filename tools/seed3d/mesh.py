"""Offline checks for embedded, static Seed3D GLB files, plus gltfpack reduction."""
import argparse
import io
import json
import math
import os
from pathlib import Path
import struct
import subprocess
import tempfile

from PIL import Image

PACK = Path.home() / "GuizhouHarbor/tools/meshoptimizer-0.24/gltfpack"


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def audit(path):
    require(0 < path.stat().st_size <= 512 * 1024**2, "GLB size")
    raw = memoryview(path.read_bytes())
    magic, ver, size, n, kind = struct.unpack_from("<4sIII4s", raw)
    require((magic, ver, size, kind) == (b"glTF", 2, len(raw), b"JSON"), "GLB 2 header")
    doc = json.loads(bytes(raw[20:20+n]))
    length, kind = struct.unpack_from("<I4s", raw, 20+n)
    binary = raw[28+n:]
    require(kind == b"BIN\0" and length == len(binary), "BIN chunk")
    require(len(doc["buffers"]) == 1 and "uri" not in doc["buffers"][0]
            and doc["buffers"][0]["byteLength"] <= length, "requires self-contained GLB")
    require(not doc.get("skins") and not doc.get("animations"), "static props only")

    def view(idx):
        require(0 <= idx < len(doc["bufferViews"]), "invalid bufferView")
        v = doc["bufferViews"][idx]
        start, size = v.get("byteOffset", 0), v["byteLength"]
        require(v["buffer"] == 0 and 0 <= start < start+size <= length, "bufferView bounds")
        return binary[start:start+size], v.get("byteStride")

    def values(idx, vector):
        a = doc["accessors"][idx]
        require("sparse" not in a and a["type"] == ("VEC3" if vector else "SCALAR"), "accessor layout")
        fmt = ({5126: "fff"} if vector else {5121: "B", 5123: "H", 5125: "I"})[a["componentType"]]
        data, stride = view(a["bufferView"])
        codec = struct.Struct("<" + fmt)
        stride = stride or codec.size
        at, count = a.get("byteOffset", 0), a["count"]
        require(0 < count <= 12_000_000 and stride >= codec.size and at >= 0
                and at + (count-1)*stride + codec.size <= len(data), "accessor bounds")
        for i in range(count):
            yield codec.unpack_from(data, at + stride*i)

    info = dict(triangles=0, vertices=0, primitives=0, degenerate=0, textures=[],
                materials=[], missing_normals=0, missing_uv=0, unassigned=0)
    for item in doc.get("images", []):
        require("uri" not in item, "external image")
        with Image.open(io.BytesIO(view(item["bufferView"])[0])) as im:
            require(im.width * im.height <= 8192**2, "texture size")
            info["textures"].append([im.format, im.width, im.height])
            im.verify()
    for mat in doc.get("materials", []):
        pbr = mat.get("pbrMetallicRoughness", {})
        maps = {}
        for part in [pbr, mat]:
            for name in ("baseColorTexture", "metallicRoughnessTexture", "normalTexture",
                         "emissiveTexture", "occlusionTexture"):
                if name in part:
                    texture = doc["textures"][part[name]["index"]]
                    source = texture["source"]
                    require(0 <= source < len(info["textures"]), "texture source")
                    maps[name] = source
        info["materials"].append(dict(maps=maps, metallic=pbr.get("metallicFactor", 1),
                                      roughness=pbr.get("roughnessFactor", 1)))
    for mesh in doc["meshes"]:
        for prim in mesh["primitives"]:
            require(prim.get("mode", 4) == 4 and not prim.get("targets"), "static triangles only")
            info["primitives"] += 1
            attrs = prim["attributes"]
            info["missing_normals"] += int("NORMAL" not in attrs)
            info["missing_uv"] += int("TEXCOORD_0" not in attrs)
            info["unassigned"] += int("material" not in prim)
            if "material" in prim:
                require(0 <= prim["material"] < len(info["materials"]), "invalid material")
            pos = list(values(attrs["POSITION"], True))
            require(all(all(map(math.isfinite, p)) for p in pos), "non-finite vertex")
            info["vertices"] += len(pos)
            ids = (v[0] for v in values(prim["indices"], False)) if "indices" in prim else iter(range(len(pos)))
            for i in ids:
                j, k = next(ids, None), next(ids, None)
                require(k is not None and max(i, j, k) < len(pos), "index bounds or incomplete triangle")
                a, b, c = pos[i], pos[j], pos[k]
                x, y, z = b[0]-a[0], b[1]-a[1], b[2]-a[2]
                u, v, w = c[0]-a[0], c[1]-a[1], c[2]-a[2]
                if y*w == z*v and z*u == x*w and x*v == y*u:
                    info["degenerate"] += 1
                info["triangles"] += 1
    require(info["triangles"] > info["degenerate"], "empty mesh")
    return info


def optimize(source, output, budget):
    require(source.resolve() != output.resolve() and not output.exists(), "provide a new output path")
    require(output.suffix == ".glb" and budget > 0, "invalid target")
    before = audit(source)
    ratio = min(1, budget / before["triangles"])
    with tempfile.TemporaryDirectory(dir=output.parent) as temp:
        target = Path(temp) / "reduced.glb"
        subprocess.run([str(PACK), "-i", str(source), "-o", str(target), "-si", str(ratio),
                        "-se", "0.01", "-kn", "-km", "-noq"], check=True, timeout=180,
                       env={"PATH": os.defpath})
        after = audit(target)
        for name in ["missing_normals", "missing_uv", "unassigned", "degenerate"]:
            require(after[name] <= before[name], "regression: " + name)
        def maps(report):
            return {k for material in report["materials"] for k in material["maps"]}
        require(maps(before) <= maps(after), "lost PBR maps")
        require(after["triangles"] <= before["triangles"], "triangle count increased")
        os.link(target, output)
    return {"before": before, "after": after, "budget": budget,
            "within_budget": after["triangles"] <= budget}


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--budget", type=int)
    args = parser.parse_args()
    if (args.output is None) != (args.budget is None):
        parser.error("supply --budget and --output together")
    report = optimize(args.source, args.output, args.budget) if args.output else audit(args.source)
    print(json.dumps(report, indent=2))
    if not report.get("within_budget", True):
        raise SystemExit("高于目标面数，保留候选模型供检查，暂不导入。")
