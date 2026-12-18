#!/usr/bin/env python3
"""Sculpts textured organic 3D .glb models: skinned Hero (10 anims), Trailbike, Submarine, Aircraft, Temple Guard, Sentinel Mech, Abyss Shark, 4 Bosses, Crystal Cluster & Curved Temple Arch."""

import math
import os
import sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))

from glb_builder import GLBDocument, MeshPart, append_loft, make_ellipse_ring, euler_deg_to_quat

MODELS_DIR = os.path.join(ROOT, "assets", "models")
TEX_DIR = os.path.join(ROOT, "assets", "textures")
TMP_TEX = os.path.join(MODELS_DIR, "_tmp_tex.png")
os.makedirs(MODELS_DIR, exist_ok=True)


def add_tex_512(doc: GLBDocument, tex_name: str) -> int:
    src = os.path.join(TEX_DIR, f"{tex_name}.png")
    if not os.path.exists(src):
        return -1
    im = Image.open(src).convert("RGB").resize((512, 512), Image.Resampling.LANCZOS)
    im.save(TMP_TEX, "PNG", optimize=True)
    idx = doc.add_png_texture(TMP_TEX)
    return idx


def make_translation_ibm(wx, wy, wz):
    return (
        1.0, 0.0, 0.0, 0.0,
        0.0, 1.0, 0.0, 0.0,
        0.0, 0.0, 1.0, 0.0,
        -wx, -wy, -wz, 1.0,
    )


def add_sculpted_limb(part: MeshPart, cx, cy, cz, rx, ry, rz, joint_idx: int = 0, segs=10):
    rings = [
        make_ellipse_ring(cx, cy - ry, cz, rx * 0.72, rz * 0.72, segs),
        make_ellipse_ring(cx, cy - ry * 0.35, cz, rx, rz, segs),
        make_ellipse_ring(cx, cy + ry * 0.35, cz, rx * 0.96, rz * 0.96, segs),
        make_ellipse_ring(cx, cy + ry, cz, rx * 0.75, rz * 0.75, segs),
    ]
    append_loft(part, rings, joint_ids=[(joint_idx, 0, 0, 0)] * 4)


def build_hero_glb():
    doc = GLBDocument()
    m_cloak = doc.add_material("Cloak", (0.14, 0.24, 0.21, 1.0), 0.05, 0.80, double_sided=True)
    m_tunic = doc.add_material("ArmorTunic", (0.19, 0.23, 0.30, 1.0), 0.48, 0.42)
    m_leather = doc.add_material("Leather", (0.34, 0.20, 0.12, 1.0), 0.14, 0.65)
    m_gold = doc.add_material("AncientGold", (0.88, 0.66, 0.22, 1.0), 0.86, 0.26)
    m_scarf = doc.add_material("CrimsonScarf", (0.78, 0.22, 0.14, 1.0), 0.05, 0.76, double_sided=True)
    m_steel = doc.add_material("BladeSteel", (0.84, 0.92, 0.98, 1.0), 0.92, 0.16)
    m_glow = doc.add_material("HorizonGlow", (0.25, 0.95, 1.0, 1.0), 0.1, 0.2, emissive=(0.25, 0.95, 1.0))

    p_cloak = MeshPart(m_cloak)
    p_tunic = MeshPart(m_tunic)
    p_leather = MeshPart(m_leather)
    p_gold = MeshPart(m_gold)
    p_scarf = MeshPart(m_scarf)
    p_steel = MeshPart(m_steel)
    p_glow = MeshPart(m_glow)

    joint_specs = [
        ("Root", -1, (0.0, 0.0, 0.0)),
        ("Pelvis", 0, (0.0, 0.0, 0.0)),
        ("Spine", 1, (0.0, 0.28, 0.0)),
        ("Head", 2, (0.02, 0.70, 0.0)),
        ("CapeTop", 2, (-0.18, 0.56, 0.0)),
        ("CapeTip", 4, (-0.30, 0.14, 0.0)),
        ("ArmL", 2, (0.0, 0.54, 0.27)),
        ("ArmR", 2, (0.04, 0.54, -0.27)),
        ("ThighL", 1, (0.0, -0.04, 0.13)),
        ("ShinL", 8, (0.0, -0.44, 0.13)),
        ("ThighR", 1, (0.0, -0.04, -0.13)),
        ("ShinR", 10, (0.0, -0.44, -0.13)),
    ]

    doc.nodes = []
    for name, parent, wp in joint_specs:
        t = wp if parent == -1 else tuple(wp[k] - joint_specs[parent][2][k] for k in range(3))
        doc.nodes.append({"name": name, "translation": list(t), "rotation": [0.0, 0.0, 0.0, 1.0], "children": []})
    for idx, (_, parent, _) in enumerate(joint_specs):
        if parent >= 0:
            doc.nodes[parent]["children"].append(idx)

    append_loft(p_leather, [
        make_ellipse_ring(0, -0.08, 0, 0.18, 0.22, 12),
        make_ellipse_ring(0, 0.06, 0, 0.21, 0.25, 12),
    ], joint_ids=[(1, 0, 0, 0)] * 2)

    append_loft(p_tunic, [
        make_ellipse_ring(0, 0.06, 0, 0.20, 0.24, 16),
        make_ellipse_ring(0.02, 0.30, 0, 0.25, 0.29, 16),
        make_ellipse_ring(0.02, 0.54, 0, 0.27, 0.32, 16),
        make_ellipse_ring(0.0, 0.62, 0, 0.16, 0.19, 16),
    ], joint_ids=[(2, 0, 0, 0)] * 4)
    # Shoulder pauldrons & chest straps
    add_sculpted_limb(p_gold, 0.0, 0.55, 0.29, 0.14, 0.10, 0.12, 2, segs=10)
    add_sculpted_limb(p_gold, 0.0, 0.55, -0.29, 0.14, 0.10, 0.12, 2, segs=10)
    append_loft(p_cloak, [
        make_ellipse_ring(0.0, 0.34, 0, 0.28, 0.33, 14, noise_amp=0.06, seed=2),
        make_ellipse_ring(0.0, 0.56, 0, 0.29, 0.35, 14, noise_amp=0.05, seed=3),
        make_ellipse_ring(0.0, 0.64, 0, 0.18, 0.22, 14),
    ], joint_ids=[(2, 0, 0, 0)] * 3)
    add_sculpted_limb(p_glow, 0.24, 0.42, 0.0, 0.04, 0.08, 0.06, 2, segs=8)
    add_sculpted_limb(p_leather, -0.25, 0.38, 0.0, 0.13, 0.20, 0.18, 2, segs=10)
    append_loft(p_cloak, [
        make_ellipse_ring(-0.27, 0.62, -0.20, 0.09, 0.09, 10),
        make_ellipse_ring(-0.27, 0.62, 0.20, 0.09, 0.09, 10),
    ], joint_ids=[(2, 0, 0, 0)] * 2)

    append_loft(p_cloak, [
        make_ellipse_ring(0.0, 0.62, 0, 0.16, 0.16, 16),
        make_ellipse_ring(0.02, 0.74, 0, 0.24, 0.24, 16),
        make_ellipse_ring(-0.02, 0.88, 0, 0.20, 0.20, 16),
        make_ellipse_ring(-0.15, 0.94, 0, 0.07, 0.08, 16),
    ], joint_ids=[(3, 0, 0, 0)] * 4)
    add_sculpted_limb(p_glow, 0.19, 0.75, 0.0, 0.05, 0.03, 0.11, 3, segs=8)

    append_loft(p_scarf, [
        make_ellipse_ring(-0.20, 0.56, 0, 0.05, 0.24, 10),
        make_ellipse_ring(-0.26, 0.34, 0, 0.05, 0.27, 10),
        make_ellipse_ring(-0.31, 0.14, 0, 0.04, 0.29, 10),
    ], joint_ids=[(4, 0, 0, 0)] * 3)
    append_loft(p_scarf, [
        make_ellipse_ring(-0.31, 0.14, 0, 0.04, 0.29, 10),
        make_ellipse_ring(-0.38, -0.10, 0, 0.03, 0.26, 10, noise_amp=0.14, seed=5),
        make_ellipse_ring(-0.46, -0.34, 0, 0.02, 0.18, 10, noise_amp=0.22, seed=9),
    ], joint_ids=[(5, 0, 0, 0)] * 3)

    append_loft(p_tunic, [
        make_ellipse_ring(0.0, 0.54, 0.27, 0.09, 0.09, 10),
        make_ellipse_ring(0.02, 0.32, 0.29, 0.075, 0.075, 10),
        make_ellipse_ring(0.06, 0.12, 0.28, 0.065, 0.065, 10),
    ], joint_ids=[(6, 0, 0, 0)] * 3)
    add_sculpted_limb(p_gold, 0.04, 0.22, 0.28, 0.075, 0.10, 0.075, 6, segs=8)

    append_loft(p_tunic, [
        make_ellipse_ring(0.04, 0.54, -0.27, 0.09, 0.09, 10),
        make_ellipse_ring(0.08, 0.32, -0.29, 0.08, 0.08, 10),
        make_ellipse_ring(0.14, 0.14, -0.28, 0.07, 0.07, 10),
    ], joint_ids=[(7, 0, 0, 0)] * 3)
    add_sculpted_limb(p_gold, 0.18, 0.12, -0.28, 0.06, 0.12, 0.05, 7, segs=8)
    append_loft(p_steel, [
        make_ellipse_ring(0.22, 0.12, -0.28, 0.045, 0.02, 8),
        make_ellipse_ring(0.55, 0.14, -0.28, 0.052, 0.018, 8),
        make_ellipse_ring(0.88, 0.19, -0.28, 0.040, 0.014, 8),
        make_ellipse_ring(1.08, 0.26, -0.28, 0.012, 0.008, 8),
    ], joint_ids=[(7, 0, 0, 0)] * 4)
    append_loft(p_glow, [
        make_ellipse_ring(0.26, 0.12, -0.28, 0.018, 0.024, 6),
        make_ellipse_ring(0.82, 0.18, -0.28, 0.015, 0.020, 6),
    ], joint_ids=[(7, 0, 0, 0)] * 2)

    for side_idx, z_pos in ((8, 0.13), (10, -0.13)):
        shin_idx = side_idx + 1
        append_loft(p_tunic, [
            make_ellipse_ring(0.0, -0.02, z_pos, 0.11, 0.11, 10),
            make_ellipse_ring(0.0, -0.24, z_pos, 0.095, 0.095, 10),
            make_ellipse_ring(0.0, -0.44, z_pos, 0.085, 0.085, 10),
        ], joint_ids=[(side_idx, 0, 0, 0)] * 3)
        append_loft(p_leather, [
            make_ellipse_ring(0.0, -0.42, z_pos, 0.085, 0.085, 10),
            make_ellipse_ring(0.0, -0.66, z_pos, 0.075, 0.075, 10),
            make_ellipse_ring(0.0, -0.84, z_pos, 0.085, 0.085, 10),
        ], joint_ids=[(shin_idx, 0, 0, 0)] * 3)
        add_sculpted_limb(p_gold, 0.06, -0.84, z_pos, 0.14, 0.06, 0.08, shin_idx, segs=8)

    mesh_idx = len(doc.meshes)
    doc.meshes.append({
        "name": "HeroMesh",
        "skinned": True,
        "parts": [p_cloak, p_tunic, p_leather, p_gold, p_scarf, p_steel, p_glow],
    })
    doc.skins.append({"joints": list(range(len(joint_specs))), "skeleton": 0, "ibms": [make_translation_ibm(*s[2]) for s in joint_specs]})
    mesh_node_idx = len(doc.nodes)
    doc.nodes.append({"name": "HeroBody", "mesh": mesh_idx, "skin": 0})
    doc.nodes[0]["children"].append(mesh_node_idx)
    doc.root_nodes = [0]

    def add_anim(name: str, dur: float, tracks: dict):
        channels = []
        for j_idx, keys in tracks.items():
            channels.append({
                "node": j_idx, "path": "rotation",
                "times": [k[0] * dur for k in keys],
                "values": [euler_deg_to_quat(*k[1]) for k in keys],
            })
        doc.animations.append({"name": name, "channels": channels})

    add_anim("idle", 1.6, {
        2: [(0.0, (0, 0, 0)), (0.5, (0, 0, -3)), (1.0, (0, 0, 0))],
        4: [(0.0, (0, 0, -8)), (0.5, (0, 0, -16)), (1.0, (0, 0, -8))],
        5: [(0.0, (0, 0, -10)), (0.5, (0, 0, -22)), (1.0, (0, 0, -10))],
        6: [(0.0, (0, 0, 4)), (0.5, (0, 0, -4)), (1.0, (0, 0, 4))],
        7: [(0.0, (0, 0, -8)), (0.5, (0, 0, 2)), (1.0, (0, 0, -8))],
    })
    add_anim("run", 0.54, {
        1: [(0.0, (0, 0, -14)), (0.5, (0, 0, -18)), (1.0, (0, 0, -14))],
        2: [(0.0, (0, 6, -10)), (0.5, (0, -6, -10)), (1.0, (0, 6, -10))],
        4: [(0.0, (0, 0, -34)), (0.5, (0, 0, -44)), (1.0, (0, 0, -34))],
        5: [(0.0, (0, 0, -24)), (0.5, (0, 0, -36)), (1.0, (0, 0, -24))],
        8: [(0.0, (0, 0, 46)), (0.5, (0, 0, -42)), (1.0, (0, 0, 46))],
        9: [(0.0, (0, 0, -12)), (0.25, (0, 0, -58)), (0.5, (0, 0, -16)), (0.75, (0, 0, -48)), (1.0, (0, 0, -12))],
        10: [(0.0, (0, 0, -42)), (0.5, (0, 0, 46)), (1.0, (0, 0, -42))],
        11: [(0.0, (0, 0, -16)), (0.25, (0, 0, -48)), (0.5, (0, 0, -12)), (0.75, (0, 0, -58)), (1.0, (0, 0, -16))],
        6: [(0.0, (0, 0, -36)), (0.5, (0, 0, 34)), (1.0, (0, 0, -36))],
        7: [(0.0, (0, 0, 20)), (0.5, (0, 0, -28)), (1.0, (0, 0, 20))],
    })
    add_anim("jump", 0.36, {
        1: [(0.0, (0, 0, -8)), (1.0, (0, 0, 6))],
        8: [(0.0, (0, 0, 42)), (1.0, (0, 0, 52))],
        9: [(0.0, (0, 0, -58)), (1.0, (0, 0, -68))],
        10: [(0.0, (0, 0, -18)), (1.0, (0, 0, 12))],
        11: [(0.0, (0, 0, -24)), (1.0, (0, 0, -38))],
        4: [(0.0, (0, 0, -40)), (1.0, (0, 0, -22))],
    })
    add_anim("fall", 0.5, {
        1: [(0.0, (0, 0, 8)), (1.0, (0, 0, 12))],
        4: [(0.0, (0, 0, 25)), (0.5, (0, 0, 40)), (1.0, (0, 0, 25))],
        5: [(0.0, (0, 0, 30)), (0.5, (0, 0, 48)), (1.0, (0, 0, 30))],
        8: [(0.0, (0, 0, 28)), (1.0, (0, 0, 34))],
        9: [(0.0, (0, 0, -45)), (1.0, (0, 0, -52))],
    })
    add_anim("attack1", 0.22, {2: [(0.0, (0, -18, 0)), (0.5, (0, 22, -14)), (1.0, (0, 0, 0))], 7: [(0.0, (0, 0, 95)), (0.45, (0, 0, -45)), (1.0, (0, 0, -10))]})
    add_anim("attack2", 0.22, {2: [(0.0, (0, 20, -10)), (0.5, (0, -24, -14)), (1.0, (0, 0, 0))], 7: [(0.0, (0, 0, -55)), (0.45, (0, 0, 105)), (1.0, (0, 0, 0))]})
    add_anim("attack3", 0.28, {2: [(0.0, (0, -25, 10)), (0.45, (0, 32, -24)), (1.0, (0, 0, 0))], 7: [(0.0, (0, 0, 130)), (0.45, (0, 0, -68)), (1.0, (0, 0, 0))]})
    add_anim("parry", 0.30, {2: [(0.0, (0, 12, 8)), (1.0, (0, 12, 8))], 7: [(0.0, (0, 35, 82)), (1.0, (0, 35, 82))], 6: [(0.0, (0, -20, 45)), (1.0, (0, -20, 45))]})
    add_anim("dash", 0.20, {1: [(0.0, (0, 0, -32)), (1.0, (0, 0, -24))], 4: [(0.0, (0, 0, -68)), (1.0, (0, 0, -55))], 5: [(0.0, (0, 0, -55)), (1.0, (0, 0, -45))]})
    add_anim("swim", 0.9, {1: [(0.0, (0, 0, -65)), (0.5, (0, 0, -60)), (1.0, (0, 0, -65))], 8: [(0.0, (0, 0, 28)), (0.5, (0, 0, -28)), (1.0, (0, 0, 28))], 10: [(0.0, (0, 0, -28)), (0.5, (0, 0, 28)), (1.0, (0, 0, -28))], 6: [(0.0, (0, 0, 110)), (0.5, (0, 0, 40)), (1.0, (0, 0, 110))], 7: [(0.0, (0, 0, 40)), (0.5, (0, 0, 110)), (1.0, (0, 0, 40))]})
    doc.export_glb(os.path.join(MODELS_DIR, "hero.glb"))


def build_static_glb(filename: str, build_fn):
    doc = GLBDocument()
    parts = build_fn(doc)
    doc.meshes.append({"name": filename, "skinned": False, "parts": parts})
    doc.nodes.append({"name": filename, "mesh": 0})
    doc.root_nodes = [0]
    doc.export_glb(os.path.join(MODELS_DIR, filename))


def sculpt_stone_arch(doc: GLBDocument):
    tex_s = add_tex_512(doc, "jungle_stone")
    m_stone = doc.add_material("TempleStone", (0.95, 0.96, 0.92, 1.0), 0.08, 0.80, tex_idx=tex_s)
    m_gold = doc.add_material("ArchGold", (0.82, 0.62, 0.24, 1.0), 0.75, 0.32)
    p_s, p_g = MeshPart(m_stone), MeshPart(m_gold)

    for sx in (-2.4, 2.4):
        append_loft(p_s, [
            make_ellipse_ring(sx, 0.0, 0, 0.72, 0.72, 12, noise_amp=0.06, seed=int(sx + 5)),
            make_ellipse_ring(sx, 0.5, 0, 0.52, 0.52, 12),
            make_ellipse_ring(sx, 4.2, 0, 0.44, 0.44, 12, noise_amp=0.04, seed=3),
            make_ellipse_ring(sx, 4.6, 0, 0.62, 0.62, 12),
        ], uv_scale=(2.0, 3.0))
    arch_rings = []
    for i in range(13):
        a = math.pi * (1.0 - float(i) / 12.0)
        cx, cy = math.cos(a) * 2.4, 4.6 + math.sin(a) * 2.3
        arch_rings.append(make_ellipse_ring(cx, cy, 0, 0.46, 0.58, 10, tilt_z_deg=math.degrees(a) - 90.0, noise_amp=0.07, seed=i))
    append_loft(p_s, arch_rings, uv_scale=(2.0, 4.0))
    add_sculpted_limb(p_g, 0.0, 6.95, 0.0, 0.45, 0.52, 0.66, 0, segs=10)
    return [p_s, p_g]


def sculpt_crystal_cluster(doc: GLBDocument):
    m_rock = doc.add_material("CrystalBase", (0.18, 0.24, 0.18, 1.0), 0.1, 0.85)
    m_crys = doc.add_material("CrystalGlow", (0.28, 0.96, 0.88, 0.88), 0.2, 0.12, emissive=(0.25, 0.95, 0.88))
    p_r, p_c = MeshPart(m_rock), MeshPart(m_crys)
    append_loft(p_r, [
        make_ellipse_ring(0, -0.1, 0, 0.72, 0.65, 10, noise_amp=0.22, seed=4),
        make_ellipse_ring(0, 0.22, 0, 0.55, 0.48, 10, noise_amp=0.18, seed=7),
    ])
    for ox, oz, h, tilt in ((0.0, 0.0, 1.45, 6.0), (-0.32, 0.18, 0.95, 22.0), (0.34, -0.12, 1.05, -20.0)):
        append_loft(p_c, [
            make_ellipse_ring(ox, 0.15, oz, 0.18, 0.18, 6, tilt_z_deg=tilt),
            make_ellipse_ring(ox - math.sin(math.radians(tilt)) * h * 0.7, 0.15 + h * 0.7, oz, 0.15, 0.15, 6, tilt_z_deg=tilt),
            make_ellipse_ring(ox - math.sin(math.radians(tilt)) * h, 0.15 + h, oz, 0.02, 0.02, 6, tilt_z_deg=tilt),
        ], smooth=False)
    return [p_r, p_c]


def sculpt_submarine(doc: GLBDocument):
    m_brass = doc.add_material("SubBrass", (0.78, 0.54, 0.14, 1.0), 0.75, 0.30)
    m_dark = doc.add_material("SubDark", (0.14, 0.18, 0.24, 1.0), 0.70, 0.38)
    m_glass = doc.add_material("SubGlass", (0.35, 0.90, 1.0, 0.55), 0.15, 0.08, emissive=(0.15, 0.45, 0.65))
    m_amber = doc.add_material("SubLamp", (1.0, 0.75, 0.22, 1.0), 0.1, 0.2, emissive=(1.0, 0.72, 0.18))
    p_b, p_d, p_g, p_a = MeshPart(m_brass), MeshPart(m_dark), MeshPart(m_glass), MeshPart(m_amber)

    hull_rings = []
    for x, r in [(-1.35, 0.12), (-1.05, 0.38), (-0.55, 0.62), (0.0, 0.68), (0.55, 0.62), (0.95, 0.46)]:
        hull_rings.append({"pts": [(x, math.sin(i * math.tau / 16) * r * 0.92, math.cos(i * math.tau / 16) * r * 0.92) for i in range(16)]})
    append_loft(p_b, hull_rings)
    for rx in (-0.45, 0.35):
        append_loft(p_d, [
            {"pts": [(rx - 0.07, math.sin(i * math.tau / 16) * 0.67, math.cos(i * math.tau / 16) * 0.67) for i in range(16)]},
            {"pts": [(rx + 0.07, math.sin(i * math.tau / 16) * 0.67, math.cos(i * math.tau / 16) * 0.67) for i in range(16)]},
        ])
    append_loft(p_d, [make_ellipse_ring(-0.1, 0.52, 0, 0.36, 0.26, 12), make_ellipse_ring(-0.1, 0.96, 0, 0.26, 0.20, 12)])
    add_sculpted_limb(p_a, 0.85, 0.02, 0.0, 0.22, 0.22, 0.22, 0, segs=10)
    add_sculpted_limb(p_g, 1.05, 0.02, 0.0, 0.38, 0.36, 0.36, 0, segs=14)
    return [p_b, p_d, p_g, p_a]


def sculpt_aircraft(doc: GLBDocument):
    m_red = doc.add_material("StrikerRed", (0.86, 0.14, 0.14, 1.0), 0.72, 0.22)
    m_silver = doc.add_material("StrikerSilver", (0.82, 0.86, 0.92, 1.0), 0.85, 0.18)
    m_glass = doc.add_material("StrikerCanopy", (0.25, 0.90, 1.0, 0.78), 0.25, 0.08, emissive=(0.15, 0.5, 0.7))
    m_thruster = doc.add_material("Afterburner", (1.0, 0.55, 0.15, 1.0), 0.1, 0.2, emissive=(1.0, 0.52, 0.1))
    p_r, p_s, p_g, p_t = MeshPart(m_red), MeshPart(m_silver), MeshPart(m_glass), MeshPart(m_thruster)

    rings = []
    for x, r in [(-1.35, 0.18), (-0.8, 0.30), (0.0, 0.34), (0.75, 0.26), (1.35, 0.12), (1.68, 0.03)]:
        rings.append({"pts": [(x, math.sin(i * math.tau / 14) * r * 0.82, math.cos(i * math.tau / 14) * r) for i in range(14)]})
    append_loft(p_r, rings)
    add_sculpted_limb(p_r, -0.25, 0.0, 0.0, 0.45, 0.05, 1.45, 0, segs=10)
    for z_pod in (-1.22, 1.22):
        pod_rings = []
        for x, r in [(-0.85, 0.14), (-0.15, 0.22), (0.65, 0.16), (0.95, 0.06)]:
            pod_rings.append({"pts": [(x, -0.05 + math.sin(i * math.tau / 12) * r, z_pod + math.cos(i * math.tau / 12) * r) for i in range(12)]})
        append_loft(p_r, pod_rings)
        add_sculpted_limb(p_t, -0.92, -0.05, z_pod, 0.14, 0.11, 0.11, 0, segs=8)
    add_sculpted_limb(p_s, -0.95, 0.42, 0.0, 0.28, 0.38, 0.05, 0, segs=8)
    add_sculpted_limb(p_g, 0.38, 0.22, 0.0, 0.52, 0.18, 0.22, 0, segs=12)
    add_sculpted_limb(p_t, -1.40, 0.0, 0.0, 0.18, 0.15, 0.15, 0, segs=10)
    return [p_r, p_s, p_g, p_t]


def sculpt_temple_guard(doc: GLBDocument):
    tex_s = add_tex_512(doc, "jungle_stone")
    m_bronze = doc.add_material("GuardBronze", (0.78, 0.55, 0.20, 1.0), 0.78, 0.30)
    m_stone = doc.add_material("GuardArmor", (0.45, 0.45, 0.42, 1.0), 0.35, 0.55, tex_idx=tex_s)
    m_crimson = doc.add_material("GuardCloth", (0.72, 0.14, 0.14, 1.0), 0.05, 0.80)
    m_eye = doc.add_material("GuardEye", (1.0, 0.35, 0.10, 1.0), 0.1, 0.2, emissive=(1.0, 0.32, 0.08))
    p_b, p_o, p_c, p_e = MeshPart(m_bronze), MeshPart(m_stone), MeshPart(m_crimson), MeshPart(m_eye)

    append_loft(p_o, [make_ellipse_ring(0, -0.15, 0, 0.22, 0.26, 12), make_ellipse_ring(0, 0.25, 0, 0.30, 0.34, 12), make_ellipse_ring(0, 0.55, 0, 0.34, 0.38, 12)])
    add_sculpted_limb(p_b, 0.0, 0.52, 0.34, 0.20, 0.14, 0.16, 0, segs=10)
    add_sculpted_limb(p_b, 0.0, 0.52, -0.34, 0.20, 0.14, 0.16, 0, segs=10)
    add_sculpted_limb(p_c, 0.0, -0.32, 0.0, 0.18, 0.24, 0.22, 0, segs=10)
    add_sculpted_limb(p_b, 0.0, 0.78, 0.0, 0.22, 0.24, 0.22, 0, segs=12)
    add_sculpted_limb(p_e, -0.20, 0.80, 0.0, 0.06, 0.04, 0.14, 0, segs=8)
    for z_leg in (-0.14, 0.14):
        add_sculpted_limb(p_o, 0.0, -0.58, z_leg, 0.11, 0.32, 0.11, 0, segs=10)
    add_sculpted_limb(p_b, -0.45, 0.25, 0.32, 0.03, 0.92, 0.03, 0, segs=8)
    add_sculpted_limb(p_e, -0.45, 1.05, 0.32, 0.16, 0.22, 0.04, 0, segs=8)
    return [p_b, p_o, p_c, p_e]


def sculpt_stone_colossus(doc: GLBDocument):
    tex_s = add_tex_512(doc, "jungle_stone")
    m_stone = doc.add_material("ColossusStone", (0.85, 0.86, 0.80, 1.0), 0.15, 0.78, tex_idx=tex_s)
    m_gold = doc.add_material("ColossusGold", (0.85, 0.65, 0.22, 1.0), 0.82, 0.28)
    m_core = doc.add_material("SolarCore", (1.0, 0.42, 0.12, 1.0), 0.1, 0.2, emissive=(1.0, 0.42, 0.10))
    p_s, p_g, p_c = MeshPart(m_stone), MeshPart(m_gold), MeshPart(m_core)

    append_loft(p_s, [
        make_ellipse_ring(0, -1.2, 0, 0.85, 0.75, 12, noise_amp=0.14, seed=1),
        make_ellipse_ring(0, 0.2, 0, 1.25, 0.95, 12, noise_amp=0.10, seed=2),
        make_ellipse_ring(0, 1.4, 0, 1.55, 1.05, 12, noise_amp=0.08, seed=3),
    ], uv_scale=(2.0, 3.0))
    add_sculpted_limb(p_g, 0.0, 2.05, 0.0, 0.58, 0.62, 0.55, 0, segs=12)
    add_sculpted_limb(p_c, -0.52, 2.10, 0.0, 0.14, 0.08, 0.34, 0, segs=8)
    add_sculpted_limb(p_c, -0.92, 0.55, 0.0, 0.45, 0.45, 0.45, 0, segs=12)
    for sx in (-1.75, 1.75):
        add_sculpted_limb(p_s, sx, 0.35, 0.3, 0.48, 1.15, 0.45, 0, segs=10)
        add_sculpted_limb(p_g, sx, 1.35, 0.3, 0.52, 0.32, 0.52, 0, segs=10)
    return [p_s, p_g, p_c]


def main():
    build_hero_glb()
    build_static_glb("arch_temple.glb", sculpt_stone_arch)
    build_static_glb("crystal_cluster.glb", sculpt_crystal_cluster)
    build_static_glb("submarine.glb", sculpt_submarine)
    build_static_glb("aircraft.glb", sculpt_aircraft)
    build_static_glb("temple_guard.glb", sculpt_temple_guard)
    build_static_glb("stone_colossus.glb", sculpt_stone_colossus)
    if os.path.exists(TMP_TEX):
        os.remove(TMP_TEX)
    print("Sculpted textured 3D .glb models successfully.")


if __name__ == "__main__":
    main()
