import struct
import subprocess
import sys
import zlib
from pathlib import Path

SIZE = 1024
SAMPLES = 3
TOP = (26, 184, 168)
BOTTOM = (10, 128, 116)
PAPER = (255, 255, 255)
FOLD = (190, 232, 226)
LINE = (140, 208, 199)


def rounded_box(x, y, cx, cy, hw, hh, r):
    dx = abs(x - cx) - (hw - r)
    dy = abs(y - cy) - (hh - r)
    outside = (max(dx, 0.0) ** 2 + max(dy, 0.0) ** 2) ** 0.5
    return outside + min(max(dx, dy), 0.0) - r


def colour_at(x, y, scale, mode):
    u = (x - 0.5) / scale + 0.5
    v = (y - 0.5) / scale + 0.5
    t = min(max(y, 0.0), 1.0)
    back = tuple(TOP[i] + (BOTTOM[i] - TOP[i]) * t for i in range(3))
    alpha = 1.0
    if mode == "foreground":
        alpha = 0.0
    elif mode == "legacy" and rounded_box(x, y, 0.5, 0.5, 0.46, 0.46, 0.2) > 0:
        return (0, 0, 0, 0.0)
    hw, hh, cut = 0.2, 0.26, 0.12
    in_page = rounded_box(u, v, 0.5, 0.5, hw, hh, 0.035) <= 0
    corner = (u - (0.5 + hw - cut)) + ((0.5 - hh + cut) - v)
    if in_page and corner > cut:
        in_page = False
    if in_page:
        if u > 0.5 + hw - cut and v < 0.5 - hh + cut:
            return (*FOLD, 1.0)
        for row, half in ((0.47, 0.13), (0.56, 0.13), (0.65, 0.08)):
            if rounded_box(u, v, 0.5 - 0.13 + half, row, half, 0.017, 0.017) <= 0:
                return (*LINE, 1.0)
        return (*PAPER, 1.0)
    bw, bh, stroke, arm = 0.29, 0.35, 0.03, 0.1
    ax, ay = abs(u - 0.5), abs(v - 0.5)
    if rounded_box(ax, ay, 0.0, 0.0, bw, bh, 0.06) <= 0 and rounded_box(ax, ay, 0.0, 0.0, bw - stroke, bh - stroke, 0.03) > 0:
        if ax > bw - arm and ay > bh - arm:
            return (*PAPER, 1.0)
    return (*back, alpha)


def render(scale, mode):
    rows = []
    step = 1.0 / (SIZE * SAMPLES)
    for py in range(SIZE):
        row = bytearray([0])
        for px in range(SIZE):
            r = g = b = a = 0.0
            for sy in range(SAMPLES):
                for sx in range(SAMPLES):
                    c = colour_at((px * SAMPLES + sx + 0.5) * step, (py * SAMPLES + sy + 0.5) * step, scale, mode)
                    r += c[0] * c[3]
                    g += c[1] * c[3]
                    b += c[2] * c[3]
                    a += c[3]
            n = SAMPLES * SAMPLES
            if a == 0:
                row += bytes((0, 0, 0, 0))
            else:
                row += bytes((round(r / a), round(g / a), round(b / a), round(255 * a / n)))
        rows.append(bytes(row))
    return b"".join(rows)


def write_png(path, data, strip_alpha):
    if strip_alpha:
        stride = SIZE * 4 + 1
        out = bytearray()
        for y in range(SIZE):
            line = data[y * stride : (y + 1) * stride]
            out.append(0)
            for x in range(SIZE):
                out += line[1 + x * 4 : 4 + x * 4]
        data, kind = bytes(out), 2
    else:
        kind = 6

    def chunk(tag, body):
        return struct.pack(">I", len(body)) + tag + body + struct.pack(">I", zlib.crc32(tag + body))

    header = struct.pack(">IIBBBBB", SIZE, SIZE, 8, kind, 0, 0, 0)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(data, 9)) + chunk(b"IEND", b""))


def resized(source, target, side):
    target.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(["sips", "-z", str(side), str(side), str(source), "--out", str(target)], check=True, capture_output=True)


def main():
    app = Path(sys.argv[1])
    work = Path(sys.argv[2])
    full, legacy, foreground = work / "full.png", work / "legacy.png", work / "foreground.png"
    write_png(full, render(1.0, "full"), True)
    write_png(legacy, render(0.92, "legacy"), False)
    write_png(foreground, render(0.62, "foreground"), False)
    res = app / "android/app/src/main/res"
    for name, base in (("mdpi", 1.0), ("hdpi", 1.5), ("xhdpi", 2.0), ("xxhdpi", 3.0), ("xxxhdpi", 4.0)):
        resized(legacy, res / f"mipmap-{name}/ic_launcher.png", round(48 * base))
        resized(foreground, res / f"mipmap-{name}/ic_launcher_foreground.png", round(108 * base))
    icons = app / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for file in sorted(icons.glob("Icon-App-*.png")):
        points, times = file.stem.removeprefix("Icon-App-").split("@")
        resized(full, file, round(float(points.split("x")[0]) * int(times.removesuffix("x"))))
    resized(full, app / "store/icon-512.png", 512)


main()
