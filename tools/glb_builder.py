#!/usr/bin/env python3
"""Spec-compliant binary glTF 2.0 (.glb) writer with embedded PNG textures, smooth normals, skinning, and skeletal keyframe animations."""

import json
import math
import struct


def v_sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def v_cross(a, b):
    return (
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0],
    )


def v_norm(a):
    l = math.sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2])
    if l < 1e-8:
        return (0.0, 1.0, 0.0)
    return (a[0] / l, a[1] / l, a[2] / l)


def euler_deg_to_quat(rx: float, ry: float, rz: float):
    cx, sx = math.cos(math.radians(rx) * 0.5), math.sin(math.radians(rx) * 0.5)
    cy, sy = math.cos(math.radians(ry) * 0.5), math.sin(math.radians(ry) * 0.5)
    cz, sz = math.cos(math.radians(rz) * 0.5), math.sin(math.radians(rz) * 0.5)
    w = cx * cy * cz + sx * sy * sz
    x = sx * cy * cz - cx * sy * sz
    y = cx * sy * cz + sx * cy * sz
    z = cx * cy * sz - sx * sy * cz
    return (x, y, z, w)


class MeshPart:
    def __init__(self, material_idx: int = 0):
        self.material_idx = material_idx
        self.positions = []
        self.normals = []
        self.uvs = []
        self.joints = []
        self.weights = []
        self.indices = []

    def add_vertex(self, pos, normal, uv=(0.0, 0.0), joint=(0, 0, 0, 0), weight=(1.0, 0.0, 0.0, 0.0)):
        idx = len(self.positions)
        self.positions.append(pos)
        self.normals.append(normal)
        self.uvs.append(uv)
        self.joints.append(joint)
        self.weights.append(weight)
        return idx

    def add_tri(self, a: int, b: int, c: int):
        self.indices.extend((a, b, c))

    def add_quad(self, a: int, b: int, c: int, d: int):
        self.indices.extend((a, b, c, a, c, d))

    def recompute_smooth_normals(self):
        acc = [[0.0, 0.0, 0.0] for _ in self.positions]
        for i in range(0, len(self.indices), 3):
            ia, ib, ic = self.indices[i], self.indices[i + 1], self.indices[i + 2]
            pa, pb, pc = self.positions[ia], self.positions[ib], self.positions[ic]
            n = v_cross(v_sub(pb, pa), v_sub(pc, pa))
            for k in (ia, ib, ic):
                acc[k][0] += n[0]
                acc[k][1] += n[1]
                acc[k][2] += n[2]
        self.normals = [v_norm(tuple(v)) for v in acc]


def append_loft(part: MeshPart, rings, joint_ids=None, close_caps=True, smooth=True, uv_scale=(1.0, 1.0)):
    segs = len(rings[0]["pts"])
    start_v = len(part.positions)
    ring_starts = []
    for r_idx, ring in enumerate(rings):
        ring_starts.append(len(part.positions))
        j = joint_ids[r_idx] if joint_ids else (0, 0, 0, 0)
        w = (1.0, 0.0, 0.0, 0.0)
        v_coord = ring.get("v", float(r_idx) / max(1, len(rings) - 1)) * uv_scale[1]
        for s_idx, pt in enumerate(ring["pts"]):
            u = (float(s_idx) / float(segs)) * uv_scale[0]
            part.add_vertex(pt, (0.0, 1.0, 0.0), (u, v_coord), j, w)

    for r_idx in range(len(rings) - 1):
        r0 = ring_starts[r_idx]
        r1 = ring_starts[r_idx + 1]
        for s in range(segs):
            sn = (s + 1) % segs
            part.add_quad(r0 + s, r0 + sn, r1 + sn, r1 + s)

    if close_caps and len(rings) >= 2:
        bot_pts = rings[0]["pts"]
        bc = tuple(sum(p[k] for p in bot_pts) / segs for k in range(3))
        jb = joint_ids[0] if joint_ids else (0, 0, 0, 0)
        b_idx = part.add_vertex(bc, (0.0, -1.0, 0.0), (0.5, 0.0), jb, (1.0, 0.0, 0.0, 0.0))
        r0 = ring_starts[0]
        for s in range(segs):
            sn = (s + 1) % segs
            part.add_tri(b_idx, r0 + sn, r0 + s)

        top_pts = rings[-1]["pts"]
        tc = tuple(sum(p[k] for p in top_pts) / segs for k in range(3))
        jt = joint_ids[-1] if joint_ids else (0, 0, 0, 0)
        t_idx = part.add_vertex(tc, (0.0, 1.0, 0.0), (0.5, 1.0), jt, (1.0, 0.0, 0.0, 0.0))
        rl = ring_starts[-1]
        for s in range(segs):
            sn = (s + 1) % segs
            part.add_tri(t_idx, rl + s, rl + sn)

    if smooth:
        part.recompute_smooth_normals()
    return start_v


def make_ellipse_ring(cx, cy, cz, rx, rz, segs=12, tilt_z_deg=0.0, noise_amp=0.0, seed=0):
    pts = []
    rad_t = math.radians(tilt_z_deg)
    ct, st = math.cos(rad_t), math.sin(rad_t)
    for i in range(segs):
        a = float(i) * math.tau / float(segs)
        lx = math.cos(a) * rx
        lz = math.sin(a) * rz
        if noise_amp > 0.0:
            n = math.sin(a * 3.0 + seed) * 0.6 + math.cos(a * 5.0 - seed * 1.7) * 0.4
            lx *= (1.0 + n * noise_amp)
            lz *= (1.0 + n * noise_amp)
        wx = cx + lx * ct
        wy = cy + lx * st
        wz = cz + lz
        pts.append((wx, wy, wz))
    return {"pts": pts}


class GLBDocument:
    def __init__(self):
        self.materials = []
        self.images_bytes = []
        self.meshes = []
        self.nodes = []
        self.skins = []
        self.animations = []
        self.root_nodes = []

    def add_png_texture(self, png_path: str) -> int:
        with open(png_path, "rb") as f:
            self.images_bytes.append(f.read())
        return len(self.images_bytes) - 1

    def add_material(self, name: str, base_color=(0.8, 0.8, 0.8, 1.0), metallic=0.1, roughness=0.7, emissive=(0.0, 0.0, 0.0), double_sided=False, tex_idx: int = -1):
        pbr = {
            "baseColorFactor": list(base_color),
            "metallicFactor": float(metallic),
            "roughnessFactor": float(roughness),
        }
        if tex_idx >= 0:
            pbr["baseColorTexture"] = {"index": tex_idx}
        mat = {
            "name": name,
            "pbrMetallicRoughness": pbr,
            "doubleSided": double_sided,
        }
        if any(c > 0.001 for c in emissive):
            mat["emissiveFactor"] = list(emissive)
        if base_color[3] < 0.999:
            mat["alphaMode"] = "BLEND"
        self.materials.append(mat)
        return len(self.materials) - 1

    def export_glb(self, out_path: str):
        bin_buf = bytearray()
        buffer_views = []
        accessors = []

        def add_view(raw_bytes: bytes, target=None):
            while len(bin_buf) % 4 != 0:
                bin_buf.append(0)
            offset = len(bin_buf)
            bin_buf.extend(raw_bytes)
            bv = {"buffer": 0, "byteOffset": offset, "byteLength": len(raw_bytes)}
            if target is not None:
                bv["target"] = target
            buffer_views.append(bv)
            return len(buffer_views) - 1

        def add_accessor(bv_idx, comp_type, count, acc_type, min_v=None, max_v=None):
            acc = {
                "bufferView": bv_idx,
                "componentType": comp_type,
                "count": count,
                "type": acc_type,
            }
            if min_v is not None:
                acc["min"] = list(min_v)
            if max_v is not None:
                acc["max"] = list(max_v)
            accessors.append(acc)
            return len(accessors) - 1

        gltf_images = []
        gltf_textures = []
        for idx, img_b in enumerate(self.images_bytes):
            bv = add_view(img_b)
            gltf_images.append({"bufferView": bv, "mimeType": "image/png"})
            gltf_textures.append({"sampler": 0, "source": idx})

        gltf_meshes = []
        for mesh_def in self.meshes:
            prims = []
            for part in mesh_def["parts"]:
                if not part.indices:
                    continue
                pos_b = b"".join(struct.pack("<3f", *p) for p in part.positions)
                nrm_b = b"".join(struct.pack("<3f", *n) for n in part.normals)
                uv_b = b"".join(struct.pack("<2f", *u) for u in part.uvs)
                idx_b = b"".join(struct.pack("<I", i) for i in part.indices)

                min_p = tuple(min(p[k] for p in part.positions) for k in range(3))
                max_p = tuple(max(p[k] for p in part.positions) for k in range(3))

                acc_pos = add_accessor(add_view(pos_b, 34962), 5126, len(part.positions), "VEC3", min_p, max_p)
                acc_nrm = add_accessor(add_view(nrm_b, 34962), 5126, len(part.normals), "VEC3")
                acc_uv = add_accessor(add_view(uv_b, 34962), 5126, len(part.uvs), "VEC2")
                acc_idx = add_accessor(add_view(idx_b, 34963), 5125, len(part.indices), "SCALAR")

                attrs = {"POSITION": acc_pos, "NORMAL": acc_nrm, "TEXCOORD_0": acc_uv}
                if mesh_def.get("skinned", False):
                    jnt_b = b"".join(struct.pack("<4B", *j) for j in part.joints)
                    wgt_b = b"".join(struct.pack("<4f", *w) for w in part.weights)
                    attrs["JOINTS_0"] = add_accessor(add_view(jnt_b, 34962), 5121, len(part.joints), "VEC4")
                    attrs["WEIGHTS_0"] = add_accessor(add_view(wgt_b, 34962), 5126, len(part.weights), "VEC4")

                prims.append({
                    "attributes": attrs,
                    "indices": acc_idx,
                    "material": part.material_idx,
                })
            gltf_meshes.append({"name": mesh_def["name"], "primitives": prims})

        gltf_skins = []
        for sk in self.skins:
            ibm_b = bytearray()
            for mat16 in sk["ibms"]:
                ibm_b.extend(struct.pack("<16f", *mat16))
            acc_ibm = add_accessor(add_view(bytes(ibm_b)), 5126, len(sk["joints"]), "MAT4")
            gltf_skins.append({
                "inverseBindMatrices": acc_ibm,
                "joints": sk["joints"],
                "skeleton": sk["skeleton"],
            })

        gltf_anims = []
        for anim in self.animations:
            samplers = []
            channels = []
            for ch in anim["channels"]:
                times = ch["times"]
                vals = ch["values"]
                t_b = b"".join(struct.pack("<f", t) for t in times)
                acc_t = add_accessor(add_view(t_b), 5126, len(times), "SCALAR", [min(times)], [max(times)])
                if ch["path"] == "rotation":
                    v_b = b"".join(struct.pack("<4f", *v) for v in vals)
                    acc_v = add_accessor(add_view(v_b), 5126, len(vals), "VEC4")
                else:
                    v_b = b"".join(struct.pack("<3f", *v) for v in vals)
                    acc_v = add_accessor(add_view(v_b), 5126, len(vals), "VEC3")
                s_idx = len(samplers)
                samplers.append({"input": acc_t, "interpolation": "LINEAR", "output": acc_v})
                channels.append({"sampler": s_idx, "target": {"node": ch["node"], "path": ch["path"]}})
            gltf_anims.append({"name": anim["name"], "samplers": samplers, "channels": channels})

        while len(bin_buf) % 4 != 0:
            bin_buf.append(0)

        gltf = {
            "asset": {"version": "2.0", "generator": "ProjectHorizon-GLBBuilder"},
            "scene": 0,
            "scenes": [{"nodes": self.root_nodes}],
            "nodes": self.nodes,
            "materials": self.materials,
            "meshes": gltf_meshes,
            "accessors": accessors,
            "bufferViews": buffer_views,
            "buffers": [{"byteLength": len(bin_buf)}],
        }
        if gltf_images:
            gltf["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
            gltf["images"] = gltf_images
            gltf["textures"] = gltf_textures
        if gltf_skins:
            gltf["skins"] = gltf_skins
        if gltf_anims:
            gltf["animations"] = gltf_anims

        json_bytes = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
        while len(json_bytes) % 4 != 0:
            json_bytes += b" "

        total_len = 12 + 8 + len(json_bytes) + 8 + len(bin_buf)
        header = struct.pack("<3I", 0x46546C67, 2, total_len)
        chunk0 = struct.pack("<2I", len(json_bytes), 0x4E4F534A) + json_bytes
        chunk1 = struct.pack("<2I", len(bin_buf), 0x004E4942) + bytes(bin_buf)
        with open(out_path, "wb") as f:
            f.write(header + chunk0 + chunk1)
