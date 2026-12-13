#!/usr/bin/env python3
"""Small STL inspection tool (numpy only).

  stl_tool.py info a.stl [b.stl ...]           bounding box, volume, watertightness
  stl_tool.py slice out.png AXIS VALUE a.stl[:RRGGBB] [b.stl[:RRGGBB] ...] [--ppmm N] [--window u0,u1,v0,v1]

'slice' cuts the meshes with the plane AXIS = VALUE and draws the filled cross
sections.  x-cut shows (y, z), y-cut shows (x, z), z-cut shows (x, y); the second
coordinate points up in the image.  Grid lines every 10 mm (darker every 50 mm).
"""
import struct
import sys
import zlib

import numpy as np


def load_stl(path):
    data = open(path, "rb").read()
    if data[:5] == b"solid" and b"facet" in data[:1000]:
        nums = []
        for line in data.decode("ascii", "replace").splitlines():
            line = line.strip()
            if line.startswith("vertex"):
                nums.append([float(v) for v in line.split()[1:4]])
        return np.array(nums, dtype=np.float64).reshape(-1, 3, 3)
    n = struct.unpack("<I", data[80:84])[0]
    rec = np.frombuffer(data, dtype=np.dtype([("n", "<f4", 3), ("v", "<f4", (3, 3)), ("a", "<u2")]), count=n, offset=84)
    return rec["v"].astype(np.float64)


def info(path):
    tri = load_stl(path)
    lo, hi = tri.reshape(-1, 3).min(0), tri.reshape(-1, 3).max(0)
    vol = np.einsum("ij,ij->i", tri[:, 0], np.cross(tri[:, 1], tri[:, 2])).sum() / 6.0
    # watertight: every undirected edge is used by exactly two triangles
    keys = np.round(tri.reshape(-1, 3), 5)
    _, idx = np.unique(keys, axis=0, return_inverse=True)
    idx = idx.reshape(-1, 3)
    edges = np.concatenate([idx[:, [0, 1]], idx[:, [1, 2]], idx[:, [2, 0]]])
    edges.sort(axis=1)
    _, counts = np.unique(edges, axis=0, return_counts=True)
    bad = int((counts != 2).sum())
    print(f"{path}: {len(tri)} triangles")
    print(f"  bbox min {lo.round(3).tolist()}  max {hi.round(3).tolist()}  size {(hi - lo).round(3).tolist()}")
    print(f"  volume {vol / 1000:.1f} cm3   watertight: {'yes' if bad == 0 else f'NO ({bad} bad edges)'}")
    return lo, hi, vol, bad


def cut(tri, axis, value):
    """Segments (N, 2, 2) of the mesh cross section in the two remaining axes."""
    value += 1.234e-5  # stay off vertices lying exactly on the plane
    d = tri[:, :, axis] - value
    side = d > 0
    crossing = side.any(1) & ~side.all(1)
    tri, d, side = tri[crossing], d[crossing], side[crossing]
    other = [a for a in range(3) if a != axis]
    segs = np.zeros((len(tri), 2, 2))
    for k, (t, dd, ss) in enumerate(zip(tri, d, side)):
        pts = []
        for i in range(3):
            j = (i + 1) % 3
            if ss[i] != ss[j]:
                f = dd[i] / (dd[i] - dd[j])
                pts.append(t[i] + f * (t[j] - t[i]))
        segs[k, 0] = pts[0][other]
        segs[k, 1] = pts[1][other]
    return segs


def write_png(path, img):
    h, w, _ = img.shape
    raw = b"".join(b"\x00" + img[r].tobytes() for r in range(h))

    def chunk(tag, payload):
        c = struct.pack(">I", len(payload)) + tag + payload
        return c + struct.pack(">I", zlib.crc32(tag + payload) & 0xFFFFFFFF)

    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
                           + chunk(b"IDAT", zlib.compress(raw, 6)) + chunk(b"IEND", b""))


def slice_png(out, axis_name, value, specs, ppmm=6.0, window=None):
    axis = "xyz".index(axis_name)
    layers = []
    for spec in specs:
        path, _, col = spec.partition(":")
        col = col or "4682b4"
        rgb = np.array([int(col[i:i + 2], 16) for i in (0, 2, 4)], dtype=np.float64)
        layers.append((cut(load_stl(path), axis, value), rgb))
    allpts = np.concatenate([s.reshape(-1, 2) for s, _ in layers if len(s)])
    if window:
        u0, u1, v0, v1 = window
    else:
        (u0, v0), (u1, v1) = allpts.min(0) - 5, allpts.max(0) + 5
    w, h = int((u1 - u0) * ppmm) + 1, int((v1 - v0) * ppmm) + 1
    img = np.full((h, w, 3), 255.0)
    # grid
    for g in range(int(np.ceil(u0 / 10)) * 10, int(u1) + 1, 10):
        img[:, min(w - 1, int((g - u0) * ppmm))] = 200 if g % 50 == 0 else 232
    for g in range(int(np.ceil(v0 / 10)) * 10, int(v1) + 1, 10):
        img[min(h - 1, max(0, h - 1 - int((g - v0) * ppmm)))] = 200 if g % 50 == 0 else 232
    # zero axes
    if u0 < 0 < u1:
        img[:, int((0 - u0) * ppmm)] = [255, 120, 120]
    if v0 < 0 < v1:
        img[h - 1 - int((0 - v0) * ppmm)] = [255, 120, 120]
    for segs, rgb in layers:
        if not len(segs):
            continue
        a, b = segs[:, 0], segs[:, 1]
        for row in range(h):
            v = v0 + (h - 1 - row + 0.5) / ppmm
            m = (a[:, 1] > v) != (b[:, 1] > v)
            if not m.any():
                continue
            xs = np.sort(a[m, 0] + (v - a[m, 1]) / (b[m, 1] - a[m, 1]) * (b[m, 0] - a[m, 0]))
            for x_in, x_out in zip(xs[0::2], xs[1::2]):
                c0 = max(0, int(round((x_in - u0) * ppmm)))
                c1 = min(w, int(round((x_out - u0) * ppmm)))
                if c1 > c0:
                    img[row, c0:c1] = 0.75 * rgb + 0.25 * img[row, c0:c1]
    write_png(out, img.clip(0, 255).astype(np.uint8))
    print(f"{out}: {axis_name}={value}  window u[{u0:.1f},{u1:.1f}] v[{v0:.1f},{v1:.1f}]  {w}x{h}px @ {ppmm}px/mm")


if __name__ == "__main__":
    args = sys.argv[1:]
    if args and args[0] == "info":
        for p in args[1:]:
            info(p)
    elif args and args[0] == "slice":
        opts = {}
        rest = []
        i = 1
        while i < len(args):
            if args[i] == "--ppmm":
                opts["ppmm"] = float(args[i + 1]); i += 2
            elif args[i] == "--window":
                opts["window"] = [float(v) for v in args[i + 1].split(",")]; i += 2
            else:
                rest.append(args[i]); i += 1
        slice_png(rest[0], rest[1], float(rest[2]), rest[3:], **opts)
    else:
        print(__doc__)
        sys.exit(2)
