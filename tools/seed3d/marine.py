"""Offline two-tier static ship hardware. No credentials or network access."""
import argparse
import io
import json
import os
from pathlib import Path
import struct
import subprocess
import tempfile

from PIL import Image
from mesh import audit, require, PACK
from clean_static import clean


def load_mesh(path):
    raw = path.read_bytes()
    length = struct.unpack_from("<I", raw, 12)[0]
    doc = json.loads(raw[20:20+length])
    payload = memoryview(raw)[28+length:]
    prim = doc["meshes"][0]["primitives"][0]
    require(len(doc["meshes"]) == 1 and len(doc["meshes"][0]["primitives"]) == 1, "expected a single primitive")
    return doc, prim, payload


def rows(doc, payload, index):
    a = doc["accessors"][index]
    v = doc["bufferViews"][a["bufferView"]]
    fmt = struct.Struct("<" + {5126:"f",5123:"H",5125:"I",5121:"B"}[a["componentType"]]
                        * {"VEC2":2,"SCALAR":1,"VEC3":3,"VEC4":4}[a["type"]])
    stride = v.get("byteStride", fmt.size)
    start = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    return [fmt.unpack_from(payload, start+k*stride) for k in range(a["count"])]


def uv_quality(path):
    doc, prim, payload = load_mesh(path)
    uv = rows(doc, payload, prim["attributes"]["TEXCOORD_0"])
    ids = [i[0] for i in rows(doc, payload, prim["indices"])]
    suspect = large = 0
    for k in range(0, len(ids), 3):
        a,b,c = (uv[j] for j in ids[k:k+3])
        span = max(max(a[t],b[t],c[t])-min(a[t],b[t],c[t]) for t in (0,1))
        suspect += span > .10
        large += span > .30
    return [suspect, large]


def save_mesh(doc, payload, dest):
    meta = json.dumps(doc, separators=(",", ":")).encode("utf8")
    meta += b" "*(-len(meta)%4)
    payload += bytes(-len(payload)%4)
    with dest.open("xb") as f:
        f.write(struct.pack("<4sIII4s",b"glTF",2,28+len(meta)+len(payload),len(meta),b"JSON"))
        f.write(meta)
        f.write(struct.pack("<I4s",len(payload),b"BIN\0"))
        f.write(payload)


def bake_colors(path, dest):
    # Aggressive reduction may connect unrelated UV islands. Sample *each vertex*
    # and discard UVs before rendering. No interpolation across an atlas seam.
    doc, prim, raw = load_mesh(path)
    attrib = prim["attributes"]
    uv = rows(doc, raw, attrib["TEXCOORD_0"])
    src = doc["materials"][prim["material"]]["pbrMetallicRoughness"]["baseColorTexture"]["index"]
    view = doc["bufferViews"][doc["images"][doc["textures"][src]["source"]]["bufferView"]]
    start = view.get("byteOffset", 0)
    texture = Image.open(io.BytesIO(raw[start:start+view["byteLength"]])).convert("RGB")
    w,h = texture.size
    def linear(c):
        v = c/255.
        return round(255.*(v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4))
    lut = [linear(i) for i in range(256)]
    colors=[]
    for u,v in uv:
        x,y = round((w-1)*u),round((h-1)*v)
        samples=[texture.getpixel((min(w-1,max(0,x+i)),min(h-1,max(0,y+j))))
                 for i,j in ((0,0),(1,0),(-1,0),(0,1),(0,-1))]
        colors.append(tuple(lut[sorted(channel)[2]] for channel in zip(*samples))+(255,))
    require(len(set(colors))>32,"sampled colors missing")
    target={k:doc[k] for k in ("asset","scenes","scene","nodes","meshes") if k in doc}
    target["materials"]=[{"pbrMetallicRoughness":{"metallicFactor":.14,"roughnessFactor":.71}}]
    target["bufferViews"]=[]
    target["accessors"]=[]
    packed=bytearray()
    def put(values,kind,code,fmt):
        packed.extend(bytes(-len(packed)%4))
        index = len(target["accessors"])
        offset = len(packed)
        codec = struct.Struct("<"+fmt)
        for value in values:
            packed.extend(codec.pack(*value))
        target["bufferViews"].append({"buffer":0,"byteOffset":offset,"byteLength":len(packed)-offset})
        acc={"bufferView":index,"componentType":code,"count":len(values),"type":kind}
        if index==0:
            acc.update(min=[min(col) for col in zip(*values)],max=[max(col) for col in zip(*values)])
        if code==5121:
            acc["normalized"]=True
        target["accessors"].append(acc)
        return index
    pos=rows(doc,raw,attrib["POSITION"])
    normals=rows(doc,raw,attrib["NORMAL"])
    indices=rows(doc,raw,prim["indices"])
    require(len(pos)==len(colors)==len(normals)<65535,"proxy vertex budget")
    prim.clear()
    prim.update(attributes={"POSITION":put(pos,"VEC3",5126,"fff"),
                            "NORMAL":put(normals,"VEC3",5126,"fff"),
                            "COLOR_0":put(colors,"VEC4",5121,"BBBB")},
                indices=put(indices,"SCALAR",5123,"H"),material=0)
    target["buffers"]=[{"byteLength":len(packed)}]
    save_mesh(target,packed,dest)


def reduce(source, work, ratio, light, tolerance=.022):
    intermediate=work/("light.glb" if light else "close.glb")
    options=["-si",str(ratio),"-se",str(tolerance),"-kn","-km","-noq","-sv"]
    if light:
        options.append("-sa")
    subprocess.run([str(PACK),"-i",str(source),"-o",str(intermediate),*options],
                   env={"PATH":os.defpath},check=True,timeout=180)
    if audit(intermediate)["degenerate"]:
        out=work/("clean-"+intermediate.name)
        clean(intermediate,out)
        return out
    return intermediate


def prepare(folder, name):
    source=folder/"source.glb"
    final=folder/"marine"
    require(not final.exists(),"existing build, review report before changing")
    info=audit(source)
    require(info["primitives"]==1 and not info["missing_uv"],"material split requires review")
    with tempfile.TemporaryDirectory(dir=folder) as tmp:
        work=Path(tmp)
        result=work/"art"
        result.mkdir()
        close=reduce(source,work,.034 if name=="tide_beacon" else .021,False,
                     {"oil_engine":.0035, "hand_winch":.003, "tide_beacon":.022}[name])
        details=audit(close)
        tex=uv_quality(close)
        require(details["materials"]==info["materials"] and details["textures"]==info["textures"],"lost material")
        require(tex[1]==0 and tex[0]<details["triangles"]*.01,"atlas quality")
        require(details["triangles"]<105000,"close mesh exceeds budget")
        proxy=reduce(source,work,.0075 if name=="tide_beacon" else .0054,True)
        light=result/(name+"_light.glb")
        bake_colors(proxy,light)
        lite=audit(light)
        require(lite["triangles"]<8500 and lite["missing_uv"]==1 and not lite["textures"],"light budget")
        for report in [details,lite]:
            require(not any(report[key] for key in ("degenerate","missing_normals","unassigned")),"mesh errors")
        os.replace(close,result/(name+".glb"))
        report={"source":info,"close":details,"uv_spans":tex,"light":lite}
        (result/"check.json").write_text(json.dumps(report,indent=2))
        os.rename(result,final)
        print("MESH PASS",name,info["triangles"],details["triangles"],tex,lite["triangles"])


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("folder",type=Path)
    parser.add_argument("name",choices=["tide_beacon","hand_winch","oil_engine"])
    opts=parser.parse_args()
    prepare(opts.folder,opts.name)
