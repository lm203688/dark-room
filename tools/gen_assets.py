#!/usr/bin/env python3
"""Deterministic 1024 icon and synthesized audio for Hidden Ones: The Dark Room."""
import math, os, wave
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")
AUDIO = os.path.join(ASSETS, "audio")
FONT_BOLD = os.path.join(ASSETS, "fonts", "DejaVuSerif-Bold.ttf")
FONT_SERIF = os.path.join(ASSETS, "fonts", "DejaVuSerif.ttf")
os.makedirs(AUDIO, exist_ok=True)

BELL = [
    "0001000",
    "0011100",
    "0011100",
    "0111110",
    "0111110",
    "1111111",
    "0011100",
]


def _glow_add(arr, xx, yy, cx, cy, radius, color, strength):
    d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
    a = np.clip(1.0 - d / radius, 0, 1) ** 2 * strength
    for i in range(3):
        arr[:, :, i] += (color[i] - arr[:, :, i]) * a


def make_icon():
    S = 1024
    yy, xx = np.mgrid[0:S, 0:S]
    t = yy / float(S)
    arr = np.zeros((S, S, 3), dtype=np.float32)
    arr[:, :, 0] = 16 + 20 * t
    arr[:, :, 1] = 12 + 9 * t
    arr[:, :, 2] = 14 + 12 * t
    # Red safelamp halo upper left, cool silver bath glow below.
    _glow_add(arr, xx, yy, 300, 240, 800, (128, 20, 14), 0.55)
    _glow_add(arr, xx, yy, 512, 420, 620, (132, 40, 26), 0.42)
    _glow_add(arr, xx, yy, 512, 900, 760, (38, 92, 88), 0.46)
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    d = ImageDraw.Draw(img, "RGBA")

    cx = 512
    # Hanging red safelamp at top-left.
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow, "RGBA")
    gd.ellipse([78, 62, 322, 306], fill=(255, 78, 48, 120))
    img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(44)))
    d = ImageDraw.Draw(img, "RGBA")
    d.line([(200, -10), (200, 108)], fill=(20, 12, 12, 255), width=10)
    d.polygon([(140, 104), (260, 104), (286, 212), (114, 212)], fill=(255, 72, 46, 240))
    d.rectangle([136, 92, 264, 114], fill=(28, 16, 16, 255))
    d.ellipse([172, 134, 228, 190], fill=(255, 210, 160, 240))
    d.line([(118, 210), (282, 210)], fill=(255, 170, 120, 180), width=5)

    # Darkroom bench and developing tray at the bottom.
    d.rectangle([0, 856, S, S], fill=(10, 14, 16, 255))
    d.rounded_rectangle([64, 824, 960, 938], radius=26, fill=(16, 34, 36, 255), outline=(232, 182, 104, 220), width=6)
    d.rounded_rectangle([88, 846, 936, 918], radius=18, fill=(24, 66, 62, 255))
    for k in range(5):
        y = 862 + k * 11
        d.line([(120 + k * 22, y), (900 - k * 30, y + 2)], fill=(120, 226, 206, 54 + k * 12), width=4)
    # Bubbles rising in the bath.
    for bx, by, rr in [(190, 876, 13), (260, 900, 8), (768, 870, 15), (836, 896, 9), (700, 902, 6)]:
        d.ellipse([bx - rr, by - rr, bx + rr, by + rr], outline=(214, 248, 236, 180), width=4)

    # Projected light fan from the safelamp across the plate.
    fan = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(fan, "RGBA").polygon([(200, 190), (900, 330), (900, 760), (120, 760)], fill=(255, 88, 54, 30))
    img.alpha_composite(fan.filter(ImageFilter.GaussianBlur(26)))
    d = ImageDraw.Draw(img, "RGBA")

    # Glass plate shadow / red rim light.
    PX0, PY0, PX1, PY1 = 196, 178, 828, 810
    rim = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rim, "RGBA")
    rd.rounded_rectangle([PX0 - 26, PY0 - 22, PX1 + 26, PY1 + 30], radius=46, fill=(255, 92, 52, 180))
    img.alpha_composite(rim.filter(ImageFilter.GaussianBlur(24)))
    d = ImageDraw.Draw(img, "RGBA")

    # Plate body: cast-iron frame, brass inner lip, smoked glass.
    d.rounded_rectangle([PX0 - 16, PY0 - 16, PX1 + 16, PY1 + 16], radius=34, fill=(22, 28, 32, 255))
    d.rounded_rectangle([PX0 - 10, PY0 - 10, PX1 + 10, PY1 + 10], radius=30, outline=(232, 180, 102, 255), width=8)
    d.rounded_rectangle([PX0, PY0, PX1, PY1], radius=22, fill=(20, 22, 24, 255))
    # Corner screws.
    for sx, sy in [(PX0 + 6, PY0 + 6), (PX1 - 6, PY0 + 6), (PX0 + 6, PY1 - 6), (PX1 - 6, PY1 - 6)]:
        d.ellipse([sx - 14, sy - 14, sx + 14, sy + 14], fill=(46, 36, 30, 255), outline=(250, 206, 132, 255), width=4)
        d.line([(sx - 7, sy + 2), (sx + 7, sy - 2)], fill=(250, 206, 132, 200), width=3)

    # 7x7 silver image inside the glass.
    gx0, gy0 = PX0 + 28, PY0 + 28
    step = (PX1 - PX0 - 56) / 7.0
    for r in range(7):
        for c in range(7):
            x = gx0 + c * step
            y = gy0 + r * step
            cell = step - 10
            on = BELL[r][c] == "1"
            if on:
                d.rounded_rectangle([x + 5, y + 5, x + 5 + cell, y + 5 + cell], radius=10, fill=(255, 248, 228, 255))
                d.rounded_rectangle([x + 15, y + 15, x + 5 + cell - 14, y + 5 + cell - 14], radius=7, fill=(255, 255, 244, 255))
                d.rounded_rectangle([x + 5, y + 5, x + 5 + cell, y + 5 + cell], radius=10, outline=(255, 206, 128, 255), width=4)
            else:
                d.rounded_rectangle([x + 5, y + 5, x + 5 + cell, y + 5 + cell], radius=10, fill=(28, 26, 28, 255))
                d.rounded_rectangle([x + 5, y + 5, x + 5 + cell, y + 5 + cell], radius=10, outline=(120, 92, 68, 120), width=3)
                # Faint etched cross on ruled-out cells.
                mx, my = x + 5 + cell / 2, y + 5 + cell / 2
                if (r + c) % 3 == 1:
                    d.line([(mx - 12, my - 12), (mx + 12, my + 12)], fill=(156, 84, 62, 120), width=4)
                    d.line([(mx + 12, my - 12), (mx - 12, my + 12)], fill=(156, 84, 62, 120), width=4)

    # Red safelamp reflection sweep across the upper-right of the plate.
    refl = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    rdd = ImageDraw.Draw(refl, "RGBA")
    rdd.polygon([(560, PY0 + 4), (PX1 - 6, PY0 + 4), (PX1 - 6, PY0 + 250), (700, PY0 + 250)], fill=(255, 110, 70, 54))
    rdd.polygon([(240, PY1 - 190), (PX0 + 6, PY1 - 60), (PX0 + 6, PY1 - 6), (420, PY1 - 6)], fill=(180, 232, 224, 34))
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).rounded_rectangle([PX0 + 2, PY0 + 2, PX1 - 2, PY1 - 2], radius=20, fill=255)
    refl.putalpha(ImageChops.multiply(refl.split()[3], mask))
    img.alpha_composite(refl)
    d = ImageDraw.Draw(img, "RGBA")
    # Specular glass streaks.
    d.line([(PX0 + 34, PY1 - 150), (PX0 + 150, PY1 - 30)], fill=(220, 246, 238, 90), width=6)
    d.line([(PX0 + 60, PY1 - 150), (PX0 + 164, PY1 - 44)], fill=(220, 246, 238, 50), width=3)

    # Silver dust motes in the safelight beam.
    for i in range(46):
        px = (i * 173 + 41) % S
        py = (i * 119 + 37) % 820
        rr = 1.6 + (i % 4) * 0.9
        col = (255, 190, 150, 70) if i % 3 else (214, 244, 236, 80)
        d.ellipse([px - rr, py - rr, px + rr, py + rr], fill=col)

    # Wordmark.
    try:
        f_small = ImageFont.truetype(FONT_SERIF, 34)
        f_big = ImageFont.truetype(FONT_BOLD, 64)
        f_tiny = ImageFont.truetype(FONT_SERIF, 23)

        def center_text(text, font, y, fill, stroke=None, sw=0):
            bb = d.textbbox((0, 0), text, font=font, stroke_width=sw)
            d.text((512 - (bb[2] - bb[0]) / 2 - bb[0], y), text, font=font, fill=fill,
                   stroke_width=sw, stroke_fill=stroke)

        center_text("H I D D E N   O N E S", f_small, 26, (255, 198, 128, 245), (10, 8, 10, 230), 3)
        center_text("THE DARK ROOM", f_big, 938, (255, 244, 222, 255), (8, 12, 14, 240), 4)
    except Exception as e:
        print("wordmark skipped", e)

    vig = Image.new("L", (S, S), 0)
    vd = ImageDraw.Draw(vig)
    vd.ellipse([-220, -220, S + 220, S + 220], fill=255)
    vig = vig.filter(ImageFilter.GaussianBlur(110))
    black = Image.new("RGBA", (S, S), (8, 6, 8, 255))
    img = Image.composite(img, black, vig)
    img = img.filter(ImageFilter.UnsharpMask(radius=2, percent=90, threshold=3))
    img.convert("RGB").save(os.path.join(ASSETS, "icon.png"))
    img.convert("RGB").resize((512, 512), Image.LANCZOS).save(os.path.join(ASSETS, "icon_512.png"))
    print("icon written")


# ----------------------------------------------------------------- audio synth
SR = 22050


def _write_wav(name, samples):
    samples = np.asarray(samples, dtype=np.float64)
    peak = np.max(np.abs(samples)) if samples.size else 1.0
    if peak > 0:
        samples = samples / peak * 0.82
    n = len(samples)
    fi = min(int(SR * 0.004), n // 4)
    fo = min(int(SR * 0.03), n // 3)
    if fi > 0:
        samples[:fi] *= np.linspace(0, 1, fi)
    if fo > 0:
        samples[-fo:] *= np.linspace(1, 0, fo)
    data = np.clip(samples * 32767.0, -32768, 32767).astype(np.int16)
    with wave.open(os.path.join(AUDIO, name), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(data.tobytes())


def _t(dur):
    return np.arange(int(SR * dur)) / float(SR)


def _glass(freq, dur, amp=1.0, decay=3.0, partials=(1.0, 2.02, 3.06, 4.18, 5.4)):
    t = _t(dur)
    y = np.zeros_like(t)
    for i, p in enumerate(partials):
        y += np.sin(2 * np.pi * freq * p * t) * (0.58 ** i) * np.exp(-t * decay * (0.6 + i * 0.45))
    return y * amp


def make_audio():
    rng = np.random.default_rng(20261223)
    # Seamless 12 s darkroom hum: low mains drone, slow water trickle, safelamp buzz.
    dur = 12.0
    N = int(SR * dur)
    t = np.arange(N) / float(SR)
    y = np.zeros(N)
    y += 0.42 * np.sin(2 * np.pi * 50.0 * t) * (0.72 + 0.18 * np.sin(2 * np.pi * t * (2 / dur) + 0.4))
    y += 0.24 * np.sin(2 * np.pi * 100.0 * t + 0.5) * (0.60 + 0.24 * np.sin(2 * np.pi * t * (3 / dur) + 1.9))
    y += 0.12 * np.sin(2 * np.pi * 150.0 * t + 2.1) * (0.55 + 0.25 * np.sin(2 * np.pi * t * (5 / dur)))
    y += 0.07 * np.sin(2 * np.pi * 233.08 * t + 0.2) * (0.5 + 0.5 * np.sin(2 * np.pi * t * (4 / dur) + 1.2))
    for k in range(26):
        f = 0.5 * (k + 1) / dur * 4.0 + 0.15
        ph = rng.uniform(0, math.tau)
        env = 0.55 + 0.45 * np.sin(2 * np.pi * t * ((2 + k % 3) / dur) + rng.uniform(0, math.tau))
        y += 0.050 * np.sin(2 * np.pi * f * t + ph) * env / (1.0 + k * 0.06)
    # Water trickle in the tray.
    water = rng.normal(0, 1, N)
    sos = np.convolve(water, np.ones(9) / 9.0, mode="same")
    y += sos * (0.10 + 0.08 * np.sin(2 * np.pi * t * (3 / dur) + 0.7))
    _write_wav("storm_drone.wav", y * 0.55)

    # Expose silver: soft glassy tick with a rising ping.
    t = _t(0.24)
    y = np.sin(2 * np.pi * 880 * t) * np.exp(-t * 34) * 0.34
    y += np.sin(2 * np.pi * 1760 * t) * np.exp(-t * 55) * 0.22
    y += np.sin(2 * np.pi * 330 * t) * np.exp(-t * 26) * 0.22
    y += rng.normal(0, 1, len(t)) * np.exp(-t * 120) * 0.12
    _write_wav("set.wav", y)

    # Scratch a cross: copper scratch.
    t = _t(0.18)
    y = np.sin(2 * np.pi * (520 - 180 * t) * t) * np.exp(-t * 36) * 0.6
    y += rng.normal(0, 1, len(t)) * np.exp(-t * 85) * 0.22
    _write_wav("deny.wav", y)

    # Clear a cell: tiny water plip.
    t = _t(0.14)
    y = np.sin(2 * np.pi * (720 - 260 * t) * t) * np.exp(-t * 38) * 0.6
    y += rng.normal(0, 1, len(t)) * np.exp(-t * 150) * 0.10
    _write_wav("click.wav", y)

    # Develop choice: warm major chord.
    y = np.zeros(int(SR * 0.70))
    for i, (f, at) in enumerate([(523.25, 0.0), (659.25, 0.07), (783.99, 0.14), (1046.5, 0.21)]):
        b = _glass(f, 0.60, 0.55 - i * 0.06, 5.8)
        st = int(SR * at)
        y[st:st + len(b)] += b[:len(y) - st]
    _write_wav("clear.wav", y)

    # Line complete: rising chime arpeggio.
    y = np.zeros(int(SR * 0.95))
    for i, (f, at) in enumerate([(587.33, 0.0), (783.99, 0.055), (987.77, 0.11), (1174.66, 0.17)]):
        b = _glass(f, 0.82, 0.52 - i * 0.05, 5.0)
        st = int(SR * at)
        y[st:st + len(b)] += b[:len(y) - st]
    _write_wav("combo.wav", y)

    # Hint: two soft bell notes.
    y = np.zeros(int(SR * 0.72))
    for i, (f, at) in enumerate([(659.25, 0.0), (987.77, 0.10)]):
        b = _glass(f, 0.60, 0.50, 5.4)
        st = int(SR * at)
        y[st:st + len(b)] += b[:len(y) - st]
    _write_wav("hint.wav", y)

    # Undo: descending pair.
    y = np.zeros(int(SR * 0.46))
    for i, (f, at) in enumerate([(659.25, 0.0), (440.0, 0.09)]):
        b = _glass(f, 0.36, 0.55, 9.0)
        st = int(SR * at)
        y[st:st + len(b)] += b[:len(y) - st]
    _write_wav("undo.wav", y)

    # Develop: rising light chord with shimmer.
    y = np.zeros(int(SR * 1.80))
    for f, amp in [(196.0, 0.46), (392.0, 0.36), (587.33, 0.30), (783.99, 0.18), (1174.66, 0.12)]:
        b = _glass(f, 1.72, amp, 2.3)
        y[:len(b)] += b
    shim = np.sin(2 * np.pi * 1567.98 * _t(1.68)) * np.exp(-_t(1.68) * 5.6) * 0.12
    y[:len(shim)] += shim
    _write_wav("print.wav", y)

    # Keep the plate dark: low iron thud + minor chord.
    y = np.zeros(int(SR * 1.65))
    t = _t(0.38)
    thud = np.sin(2 * np.pi * (90 - 28 * t) * t) * np.exp(-t * 14) * 0.85
    thud += rng.normal(0, 1, len(t)) * np.exp(-t * 38) * 0.20
    y[:len(thud)] += thud
    for f, amp in [(110.0, 0.48), (164.81, 0.32), (220.0, 0.24), (329.63, 0.12)]:
        b = _glass(f, 1.60, amp, 2.6)
        st = int(SR * 0.025)
        y[st:st + len(b)] += b[:len(y) - st]
    _write_wav("seal.wav", y)

    # Plate developed: full bell-like major arpeggio.
    y = np.zeros(int(SR * 1.75))
    for i, (f, at) in enumerate([(261.63, 0.0), (392.0, 0.10), (523.25, 0.20), (783.99, 0.32), (1046.5, 0.44), (1318.5, 0.56)]):
        b = _glass(f, 1.18, 0.46 - i * 0.03, 2.9)
        st = int(SR * at)
        y[st:st + len(b)] += b[:len(y) - st]
    _write_wav("chime.wav", y)
    print("audio written:", len(os.listdir(AUDIO)), "files")


if __name__ == "__main__":
    make_icon()
    make_audio()