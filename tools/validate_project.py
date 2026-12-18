#!/usr/bin/env python3
"""Static validator for Project Horizon Godot 4.3 project structure, assets, scenes, and GDScript."""

import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
errors = []


def check_res_path(res_path: str, source: str):
    if not res_path.startswith("res://"):
        return
    rel = res_path[len("res://"):]
    full = os.path.join(ROOT, rel)
    if not os.path.exists(full):
        errors.append(f"[{source}] Missing resource: {res_path}")


def validate_project_godot():
    pg_path = os.path.join(ROOT, "project.godot")
    if not os.path.exists(pg_path):
        errors.append("Missing project.godot")
        return set(), set()

    text = open(pg_path, "r", encoding="utf-8").read()
    for m in re.finditer(r'"(\*?res://[^"]+)"', text):
        p = m.group(1).lstrip("*")
        check_res_path(p, "project.godot")

    autoloads = set()
    in_auto = False
    in_input = False
    actions = set()
    for line in text.splitlines():
        s = line.strip()
        if s.startswith("["):
            in_auto = (s == "[autoload]")
            in_input = (s == "[input]")
            continue
        if in_auto and "=" in s:
            autoloads.add(s.split("=", 1)[0].strip())
        if in_input and "={" in s:
            actions.add(s.split("=", 1)[0].strip())
    return autoloads, actions


def validate_export_presets():
    ep = os.path.join(ROOT, "export_presets.cfg")
    if not os.path.exists(ep):
        errors.append("Missing export_presets.cfg")
        return
    text = open(ep, "r", encoding="utf-8").read()
    for m in re.finditer(r'"(res://[^"]+)"', text):
        check_res_path(m.group(1), "export_presets.cfg")


def validate_scenes():
    for dirpath, _, filenames in os.walk(ROOT):
        for fn in filenames:
            if fn.endswith(".tscn"):
                full = os.path.join(dirpath, fn)
                rel = os.path.relpath(full, ROOT)
                text = open(full, "r", encoding="utf-8").read()
                if "[gd_scene" not in text or "format=3" not in text:
                    errors.append(f"[{rel}] Not a Godot 4 format=3 scene")
                for m in re.finditer(r'path="(res://[^"]+)"', text):
                    check_res_path(m.group(1), rel)


def validate_gdscripts(actions: set):
    godot3_patterns = [
        (r"^\s*export\s+var\b", "Godot 3 'export var' instead of '@export var'"),
        (r"^\s*onready\s+var\b", "Godot 3 'onready var' instead of '@onready var'"),
        (r"\bKinematicBody", "Godot 3 KinematicBody"),
        (r"\byield\s*\(", "Godot 3 yield()"),
        (r"\brand_range\s*\(", "Godot 3 rand_range()"),
        (r"\bvar\s+\w+\s*:=\s*.+\s+in\s+", "Ambiguous ':=' with 'in' expression (use ': bool =')"),
        (r"\.subdivide_height\b", "QuadMesh has subdivide_depth, not subdivide_height"),
    ]
    for dirpath, _, filenames in os.walk(ROOT):
        for fn in filenames:
            if fn.endswith(".gd"):
                full = os.path.join(dirpath, fn)
                rel = os.path.relpath(full, ROOT)
                text = open(full, "r", encoding="utf-8").read()
                for idx, line in enumerate(text.splitlines(), 1):
                    for pat, msg in godot3_patterns:
                        if re.search(pat, line):
                            errors.append(f"[{rel}:{idx}] {msg}")
                for m in re.finditer(r'"(res://[^"]+)"', text):
                    p = m.group(1)
                    if "%" not in p:
                        check_res_path(p, rel)
                for m in re.finditer(r'Input\.(?:is_action_\w+|get_axis)\(\s*"([^"]+)"', text):
                    act = m.group(1)
                    if act not in actions:
                        errors.append(f"[{rel}] Undefined InputMap action: {act}")


def main():
    autoloads, actions = validate_project_godot()
    validate_export_presets()
    validate_scenes()
    validate_gdscripts(actions)

    if errors:
        print("VALIDATION FAILED:")
        for e in errors:
            print(" -", e)
        sys.exit(1)
    print(f"VALIDATION PASSED: autoloads={sorted(autoloads)}, input_actions={len(actions)}, 0 errors.")


if __name__ == "__main__":
    main()
