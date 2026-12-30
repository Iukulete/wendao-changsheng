"""Remove zero-area faces from a single static gltfpack -noq primitive."""
import argparse
import json
from pathlib import Path
import struct

from mesh import audit, require


def clean(source, target):
    before = audit(source)
    require(before["primitives"] == 1 and before["degenerate"], "expected one primitive with degenerates")
    data = source.read_bytes()
    length = struct.unpack_from("<I", data, 12)[0]
    doc = json.loads(data[20:20+length])
    buffer = data[28+length:]
    primitive = doc["meshes"][0]["primitives"][0]
    index = doc["accessors"][primitive["indices"]]
    pos = doc["accessors"][primitive["attributes"]["POSITION"]]
    iv = doc["bufferViews"][index["bufferView"]]
    pv = doc["bufferViews"][pos["bufferView"]]
    code = {5123: "H", 5125: "I"}[index["componentType"]]
    face = struct.Struct("<" + code*3)
    start = iv.get("byteOffset", 0)
    require(not index.get("byteOffset") and not iv.get("byteStride") and
            start+iv["byteLength"] <= len(buffer) <= start+iv["byteLength"]+3 and
            iv["byteLength"] == face.size*before["triangles"], "index block must be last and compact")
    offset = pv.get("byteOffset", 0) + pos.get("byteOffset", 0)
    points = [struct.unpack_from("<3f", buffer, offset+i*pv.get("byteStride", 12)) for i in range(pos["count"])]
    out = bytearray()
    for i, j, k in face.iter_unpack(buffer[start:start+iv["byteLength"]]):
        a, b, c = points[i], points[j], points[k]
        x, y, z = (b[n]-a[n] for n in range(3))
        u, v, w = (c[n]-a[n] for n in range(3))
        if y*w != z*v or x*w != z*u or x*v != y*u:
            out.extend(face.pack(i, j, k))
    index["count"] = 3*(len(out)//face.size)
    index.pop("min", None)
    index.pop("max", None)
    iv["byteLength"] = len(out)
    doc["buffers"][0]["byteLength"] = start+len(out)
    payload = buffer[:start] + out + bytes(-len(out) % 4)
    meta = json.dumps(doc, separators=(",", ":")).encode()
    meta += b" "*(-len(meta) % 4)
    with target.open("xb") as f:
        f.write(struct.pack("<4sIII4s", b"glTF", 2, 28+len(meta)+len(payload), len(meta), b"JSON"))
        f.write(meta)
        f.write(struct.pack("<I4s", len(payload), b"BIN\0"))
        f.write(payload)
    after = audit(target)
    require(after["triangles"] == before["triangles"]-before["degenerate"] and not after["degenerate"]
            and after["materials"] == before["materials"], "cleanup verification failed")
    print(json.dumps(after, indent=2))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("target", type=Path)
    args = parser.parse_args()
    clean(args.source, args.target)
