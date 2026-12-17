#!/usr/bin/env python3
"""Generates all icons, tileable PBR-style textures, touch UI sprites, and synthesized WAV audio for Project Horizon."""

import math
import os
import random
import struct
import wave
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ICONS_DIR = os.path.join(ROOT, "assets", "icons")
TEX_DIR = os.path.join(ROOT, "assets", "textures")
SFX_DIR = os.path.join(ROOT, "assets", "audio", "sfx")
MUSIC_DIR = os.path.join(ROOT, "assets", "audio", "music")

for d in (ICONS_DIR, TEX_DIR, SFX_DIR, MUSIC_DIR):
    os.makedirs(d, exist_ok=True)


def clamp(v, lo=0, hi=255):
    return max(lo, min(hi, int(v)))


def draw_horizon_emblem(draw: ImageDraw.ImageDraw, cx: int, cy: int, r: int):
    # Outer glowing ring
    for i in range(6, 0, -1):
        alpha = int(35 * (7 - i))
        draw.ellipse(
            [cx - r - i * 3, cy - r - i * 3, cx + r + i * 3, cy + r + i * 3],
            outline=(255, 195, 70, alpha),
            width=3,
        )
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=(255, 215, 100, 255), width=max(3, r // 18))

    # Sun/energy orb behind mountain silhouette
    orb_r = int(r * 0.48)
    draw.ellipse(
        [cx - orb_r, cy - int(orb_r * 1.15), cx + orb_r, cy + int(orb_r * 0.85)],
        fill=(255, 175, 55, 240),
    )
    inner_r = int(orb_r * 0.65)
    draw.ellipse(
        [cx - inner_r, cy - int(orb_r * 1.0), cx + inner_r, cy + int(orb_r * 0.35)],
        fill=(255, 240, 170, 255),
    )

    # Horizon ocean waves / ruins silhouette
    pts = [
        (cx - int(r * 0.86), cy + int(r * 0.15)),
        (cx - int(r * 0.45), cy - int(r * 0.28)),
        (cx - int(r * 0.15), cy + int(r * 0.02)),
        (cx + int(r * 0.18), cy - int(r * 0.42)),
        (cx + int(r * 0.52), cy - int(r * 0.05)),
        (cx + int(r * 0.86), cy + int(r * 0.15)),
        (cx + int(r * 0.72), cy + int(r * 0.68)),
        (cx - int(r * 0.72), cy + int(r * 0.68)),
    ]
    draw.polygon(pts, fill=(14, 24, 38, 255))

    # Cyan energy arc at bottom
    draw.arc(
        [cx - int(r * 0.78), cy - int(r * 0.78), cx + int(r * 0.78), cy + int(r * 0.78)],
        start=20,
        end=160,
        fill=(65, 225, 245, 230),
        width=max(3, r // 16),
    )


def generate_icons_and_splash():
    # Adaptive background 432x432
    bg = Image.new("RGBA", (432, 432))
    px = bg.load()
    for y in range(432):
        t = y / 431.0
        r = clamp(8 + 20 * (1.0 - t))
        g = clamp(24 + 48 * t * (1.0 - t) * 2.2)
        b = clamp(44 + 40 * (1.0 - t))
        for x in range(432):
            grid = 10 if (x % 36 == 0 or y % 36 == 0) else 0
            px[x, y] = (clamp(r + grid), clamp(g + grid), clamp(b + grid), 255)
    bg.save(os.path.join(ICONS_DIR, "icon_bg_432.png"))

    # Adaptive foreground 432x432
    fg = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
    d_fg = ImageDraw.Draw(fg)
    draw_horizon_emblem(d_fg, 216, 216, 128)
    fg.save(os.path.join(ICONS_DIR, "icon_fg_432.png"))

    # Combined app icon 512x512 & 192x192
    app = bg.resize((512, 512), Image.Resampling.LANCZOS)
    fg_512 = fg.resize((512, 512), Image.Resampling.LANCZOS)
    app.alpha_composite(fg_512)
    app.save(os.path.join(ICONS_DIR, "app_icon.png"))
    app.resize((192, 192), Image.Resampling.LANCZOS).save(os.path.join(ICONS_DIR, "icon_192.png"))

    # Boot splash 1280x720
    splash = Image.new("RGBA", (1280, 720))
    spx = splash.load()
    for y in range(720):
        t = y / 719.0
        r = clamp(8 + 30 * math.sin(t * math.pi))
        g = clamp(16 + 42 * math.sin(t * math.pi))
        b = clamp(32 + 58 * (1.0 - t * 0.5))
        for x in range(1280):
            spx[x, y] = (r, g, b, 255)
    ds = ImageDraw.Draw(splash)
    draw_horizon_emblem(ds, 640, 320, 145)
    splash.save(os.path.join(ICONS_DIR, "splash.png"))


def make_tile_texture(filename: str, base_rgb, accent_rgb, mode: str, size: int = 256):
    rng = random.Random(hash(filename) & 0xFFFFFFFF)
    img = Image.new("RGBA", (size, size))
    px = img.load()
    for y in range(size):
        for x in range(size):
            n = (
                math.sin(x * 0.098 + y * 0.049) * 0.4
                + math.cos(y * 0.147 - x * 0.073) * 0.35
                + math.sin((x + y) * 0.245) * 0.25
            )
            jitter = rng.uniform(-0.12, 0.12)
            t = max(0.0, min(1.0, 0.5 + 0.42 * n + jitter))
            r = base_rgb[0] * (1 - t) + accent_rgb[0] * t
            g = base_rgb[1] * (1 - t) + accent_rgb[1] * t
            b = base_rgb[2] * (1 - t) + accent_rgb[2] * t

            if mode == "stone":
                if y % 64 < 3 or (x + (y // 64) * 32) % 64 < 3:
                    r *= 0.62
                    g *= 0.62
                    b *= 0.62
            elif mode == "metal":
                if x % 64 < 2 or y % 64 < 2:
                    r *= 0.72
                    g *= 0.76
                    b *= 0.82
                if (x % 64 in (8, 56)) and (y % 64 in (8, 56)):
                    r, g, b = r + 35, g + 35, b + 40
            elif mode == "tech":
                if (x % 64 in (16, 48)) or (y % 64 in (16, 48)):
                    r = r * 0.6 + 20
                    g = g * 0.6 + 150
                    b = b * 0.6 + 190
            elif mode == "moss":
                if y < 38:
                    r = 45 + 30 * t
                    g = 128 + 45 * t
                    b = 52 + 20 * t
            px[x, y] = (clamp(r), clamp(g), clamp(b), 255)
    img.save(os.path.join(TEX_DIR, filename))


def generate_textures():
    make_tile_texture("jungle_stone.png", (74, 82, 68), (112, 118, 96), "stone")
    make_tile_texture("moss_ground.png", (64, 48, 34), (92, 72, 48), "moss")
    make_tile_texture("temple_gold.png", (128, 98, 42), (196, 156, 68), "stone")
    make_tile_texture("ocean_coral.png", (24, 78, 108), (48, 146, 158), "organic")
    make_tile_texture("abyss_rock.png", (18, 32, 54), (36, 64, 96), "stone")
    make_tile_texture("sky_metal.png", (110, 128, 152), (168, 186, 206), "metal")
    make_tile_texture("obsidian_tech.png", (22, 24, 38), (48, 52, 82), "tech")

    # Touch UI circular button texture
    btn = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    db = ImageDraw.Draw(btn)
    db.ellipse([6, 6, 122, 122], fill=(20, 32, 52, 130), outline=(140, 220, 255, 210), width=4)
    db.ellipse([16, 16, 112, 112], outline=(255, 255, 255, 55), width=2)
    btn.save(os.path.join(TEX_DIR, "touch_btn.png"))

    # Touch D-pad base
    dpad = Image.new("RGBA", (220, 220), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dpad)
    dd.ellipse([8, 8, 212, 212], fill=(16, 26, 42, 110), outline=(120, 200, 245, 165), width=4)
    dd.line([(110, 28), (110, 192)], fill=(255, 255, 255, 45), width=3)
    dd.line([(28, 110), (192, 110)], fill=(255, 255, 255, 45), width=3)
    dpad.save(os.path.join(TEX_DIR, "touch_dpad_bg.png"))


def write_wav(path: str, samples, sample_rate: int = 22050):
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sample_rate)
        frames = bytearray()
        for s in samples:
            v = max(-1.0, min(1.0, s))
            frames.extend(struct.pack("<h", int(v * 32767)))
        wf.writeframes(bytes(frames))


def synth_sfx(name: str, duration: float, fn, sr: int = 22050):
    n = int(sr * duration)
    samples = [fn(i / sr, duration) for i in range(n)]
    write_wav(os.path.join(SFX_DIR, f"{name}.wav"), samples, sr)


def generate_sfx():
    rng = random.Random(42)

    synth_sfx("jump", 0.18, lambda t, d: math.sin(2 * math.pi * (240 + 480 * (t / d)) * t) * (1 - t / d) * 0.45)
    synth_sfx("double_jump", 0.22, lambda t, d: math.sin(2 * math.pi * (380 + 640 * (t / d)) * t) * (1 - t / d) * 0.45)
    synth_sfx("dash", 0.16, lambda t, d: (rng.uniform(-1, 1) * 0.35 + math.sin(2 * math.pi * 160 * (1 - t / d) * t) * 0.4) * (1 - t / d))
    synth_sfx("slash", 0.14, lambda t, d: (rng.uniform(-1, 1) * 0.45 * (1 - t / d)) + math.sin(2 * math.pi * (620 - 400 * t / d) * t) * 0.3 * (1 - t / d))
    synth_sfx("shoot", 0.15, lambda t, d: math.sin(2 * math.pi * (880 - 650 * (t / d)) * t) * (1 - t / d) * 0.4)
    synth_sfx("torpedo", 0.28, lambda t, d: (math.sin(2 * math.pi * (180 - 90 * t / d) * t) * 0.45 + rng.uniform(-0.15, 0.15)) * (1 - t / d))
    synth_sfx("sonar", 0.55, lambda t, d: math.sin(2 * math.pi * 1120 * t) * math.exp(-t * 5.0) * 0.5)
    synth_sfx("hit", 0.14, lambda t, d: (rng.uniform(-0.5, 0.5) + math.sin(2 * math.pi * 150 * t) * 0.5) * (1 - t / d))
    synth_sfx("hurt", 0.24, lambda t, d: math.sin(2 * math.pi * (220 - 130 * t / d) * t) * (1 - t / d) * 0.55)
    synth_sfx("explosion", 0.45, lambda t, d: (rng.uniform(-0.8, 0.8) * math.exp(-t * 6.0) + math.sin(2 * math.pi * 65 * t) * math.exp(-t * 4.0) * 0.6))
    synth_sfx("pickup_core", 0.20, lambda t, d: math.sin(2 * math.pi * (587 if t < d * 0.5 else 880) * t) * (1 - t / d) * 0.4)
    synth_sfx("pickup_relic", 0.48, lambda t, d: math.sin(2 * math.pi * ([523.25, 659.25, 783.99, 1046.5][min(3, int(t / d * 4))]) * t) * (1 - t / d * 0.5) * 0.45)
    synth_sfx("pickup_o2", 0.30, lambda t, d: math.sin(2 * math.pi * (440 + 260 * math.sin(t * 18)) * t) * (1 - t / d) * 0.35)
    synth_sfx("checkpoint", 0.55, lambda t, d: (math.sin(2 * math.pi * 523.25 * t) + 0.6 * math.sin(2 * math.pi * 783.99 * t)) * math.exp(-t * 3.5) * 0.35)
    synth_sfx("switch", 0.18, lambda t, d: math.sin(2 * math.pi * (330 if t < d * 0.4 else 495) * t) * (1 - t / d) * 0.45)
    synth_sfx("boss_roar", 0.70, lambda t, d: (math.sin(2 * math.pi * (95 - 35 * t / d) * t) * 0.5 + math.sin(2 * math.pi * 142 * t) * 0.3 + rng.uniform(-0.2, 0.2)) * (1 - t / d * 0.6))
    synth_sfx("ui_click", 0.08, lambda t, d: math.sin(2 * math.pi * 740 * t) * (1 - t / d) * 0.35)
    synth_sfx("victory", 0.90, lambda t, d: math.sin(2 * math.pi * ([523.25, 659.25, 783.99, 1046.5][min(3, int(t / d * 4))]) * t) * 0.38 * (1 - 0.3 * (t / d)))
    synth_sfx("parry_clang", 0.32, lambda t, d: (math.sin(2 * math.pi * 1320 * t) * 0.45 + math.sin(2 * math.pi * 1980 * t) * 0.35 + rng.uniform(-0.2, 0.2) * math.exp(-t * 16.0)) * math.exp(-t * 6.5))
    synth_sfx("enemy_glint", 0.22, lambda t, d: math.sin(2 * math.pi * (920 + 520 * (t / d)) * t) * (1 - t / d) * 0.4)
    synth_sfx("surge_burst", 0.55, lambda t, d: (math.sin(2 * math.pi * (220 + 660 * (t / d)) * t) * 0.45 + rng.uniform(-0.25, 0.25) * (1 - t / d)) * (1 - t / d * 0.5))
    synth_sfx("heal_chime", 0.40, lambda t, d: (math.sin(2 * math.pi * 587.33 * t) + 0.7 * math.sin(2 * math.pi * 880.0 * t)) * math.exp(-t * 4.2) * 0.38)
    synth_sfx("shadow_warp", 0.28, lambda t, d: math.sin(2 * math.pi * (760 - 520 * (t / d)) * t) * (1 - t / d) * 0.45)
    synth_sfx("combo_finisher", 0.24, lambda t, d: (rng.uniform(-0.5, 0.5) * math.exp(-t * 10.0) + math.sin(2 * math.pi * (420 - 240 * t / d) * t) * 0.5) * (1 - t / d))
    synth_sfx("heavy_slam", 0.36, lambda t, d: (math.sin(2 * math.pi * (110 - 60 * t / d) * t) * 0.7 + rng.uniform(-0.4, 0.4) * math.exp(-t * 8.0)) * (1 - t / d))


def generate_music_loop(name: str, chord_prog, bass_notes, bpm: float = 110.0, bars: int = 4, sr: int = 22050):
    beat_dur = 60.0 / bpm
    total_dur = bars * 4 * beat_dur
    n = int(sr * total_dur)
    samples = []
    for i in range(n):
        t = i / sr
        bar_idx = int((t / total_dur) * bars) % bars
        beat_phase = (t / beat_dur) % 1.0
        step_idx = int((t / (beat_dur * 0.5))) % 8

        chord = chord_prog[bar_idx]
        bass = bass_notes[bar_idx]

        # Pad + soft arp
        pad = sum(math.sin(2 * math.pi * freq * t) for freq in chord) / len(chord)
        arp_freq = chord[step_idx % len(chord)] * 2.0
        arp_env = math.exp(-((t % (beat_dur * 0.5)) * 9.0))
        arp = math.sin(2 * math.pi * arp_freq * t) * arp_env * 0.28

        bass_env = math.exp(-beat_phase * 3.5)
        bass_sig = (math.sin(2 * math.pi * bass * t) + 0.35 * math.sin(4 * math.pi * bass * t)) * bass_env * 0.42

        # Smooth fade at loop boundary (5ms) to avoid clicks
        edge = 1.0
        if i < 120:
            edge = i / 120.0
        elif i > n - 120:
            edge = (n - i) / 120.0
        samples.append((pad * 0.25 + arp + bass_sig) * 0.55 * edge)

    write_wav(os.path.join(MUSIC_DIR, f"{name}.wav"), samples, sr)


def generate_music():
    generate_music_loop(
        "theme_menu",
        [(220.0, 261.63, 329.63), (174.61, 220.0, 261.63), (196.0, 246.94, 293.66), (164.81, 196.0, 246.94)],
        [110.0, 87.31, 98.0, 82.41],
        bpm=96.0,
    )
    generate_music_loop(
        "theme_jungle",
        [(196.0, 233.08, 293.66), (174.61, 220.0, 261.63), (155.56, 196.0, 233.08), (174.61, 220.0, 293.66)],
        [98.0, 87.31, 77.78, 87.31],
        bpm=112.0,
    )
    generate_music_loop(
        "theme_ocean",
        [(164.81, 207.65, 246.94), (146.83, 185.0, 220.0), (130.81, 164.81, 196.0), (146.83, 196.0, 246.94)],
        [82.41, 73.42, 65.41, 73.42],
        bpm=88.0,
    )
    generate_music_loop(
        "theme_sky",
        [(261.63, 329.63, 392.0), (220.0, 261.63, 329.63), (246.94, 293.66, 392.0), (196.0, 246.94, 293.66)],
        [130.81, 110.0, 123.47, 98.0],
        bpm=128.0,
    )
    generate_music_loop(
        "theme_underground",
        [(146.83, 174.61, 220.0), (130.81, 155.56, 196.0), (116.54, 146.83, 174.61), (130.81, 164.81, 207.65)],
        [73.42, 65.41, 58.27, 65.41],
        bpm=104.0,
    )
    generate_music_loop(
        "theme_boss",
        [(146.83, 174.61, 220.0), (155.56, 185.0, 233.08), (138.59, 164.81, 207.65), (164.81, 196.0, 246.94)],
        [73.42, 77.78, 69.30, 82.41],
        bpm=138.0,
    )


if __name__ == "__main__":
    generate_icons_and_splash()
    generate_textures()
    generate_sfx()
    generate_music()
    print("Generated all icons, textures, SFX, and music loops successfully.")
