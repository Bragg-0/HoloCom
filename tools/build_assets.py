"""Generates the models, textures and sounds of HoloCom. Run from the project root: python tools/build_assets.py"""
import math, os, random, struct, subprocess, wave
from PIL import Image, ImageDraw, ImageFilter

C = "addons/comm/data"
P = "x\\brg_holocom\\addons\\comm\\data\\"
METAL, DARK = (P + "metal_co.paa", P + "metal.rvmat"), (P + "dark_co.paa", P + "metal.rvmat")
LENS = ("#(argb,8,8,3)color(0.35,0.7,1,1,CO)", P + "lens.rvmat")


class Lod:
    def __init__(self, res):
        self.res, self.pts, self.nrm, self.faces, self.sel, self.props, self.mass = res, [], [], [], {}, [], 0

    def face(self, verts, mat=("", ""), sel=None):
        """verts: [(point, normal, uv)] clockwise seen from outside"""
        idx = []
        for p, n, uv in verts:
            self.pts.append(p); self.nrm.append(n)
            idx.append((len(self.pts) - 1, len(self.nrm) - 1, uv))
        self.faces.append((idx, mat))
        if sel: self.sel.setdefault(sel, []).append(len(self.faces) - 1)

    def weld(self):
        seen, remap, pts = {}, [], []
        for p in self.pts:
            k = tuple(round(c, 5) for c in p)
            if k not in seen: seen[k] = len(pts); pts.append(p)
            remap.append(seen[k])
        self.pts = pts
        self.faces = [([(remap[a], n, uv) for a, n, uv in v], m) for v, m in self.faces]

    def data(self):
        self.weld()
        b = b"P3DM" + struct.pack("<6I", 0x1C, 0x100, len(self.pts), len(self.nrm), len(self.faces), 0)[:24]
        for p in self.pts: b += struct.pack("<3fI", *p, 0)
        for n in self.nrm: b += struct.pack("<3f", *n)
        for v, (tex, mat) in self.faces:
            b += struct.pack("<I", len(v))
            for a, n, uv in v + [(0, 0, (0, 0))] * (4 - len(v)): b += struct.pack("<2I2f", a, n, *uv)
            b += struct.pack("<I", 0) + tex.encode() + b"\0" + mat.encode() + b"\0"
        tags = []
        for name, fs in self.sel.items():
            used = {a for f in fs for a, _, _ in self.faces[f][0]}
            tags.append((name, bytes(1 if i in used else 0 for i in range(len(self.pts))) + bytes(1 if i in fs else 0 for i in range(len(self.faces)))))
        if self.mass: tags.append(("#Mass#", struct.pack("<f", self.mass / len(self.pts)) * len(self.pts)))
        for k, v in self.props: tags.append(("#Property#", k.encode().ljust(64, b"\0") + v.encode().ljust(64, b"\0")))
        b += b"TAGG"
        for name, d in tags + [("#EndOfFile#", b"")]: b += b"\1" + name.encode() + b"\0" + struct.pack("<I", len(d)) + d
        return b + struct.pack("<f", self.res)


def save(name, lods):
    os.makedirs(C + "/models", exist_ok=True)
    with open(f"{C}/models/{name}.p3d", "wb") as f:
        f.write(b"MLOD" + struct.pack("<2I", 0x101, len(lods)) + b"".join(l.data() for l in lods))


def cone(l, r0, y0, r1, y1, seg, mat, sel=None, tile=1.0):
    """Side surface between two rings (facing outwards)"""
    slope = math.atan2(r0 - r1, y1 - y0)
    ring = [(math.sin(2 * math.pi * i / seg), math.cos(2 * math.pi * i / seg)) for i in range(seg + 1)]
    for i in range(seg):
        (s0, c0), (s1, c1) = ring[i], ring[i + 1]
        n0, n1 = [(s * math.cos(slope), math.sin(slope), c * math.cos(slope)) for s, c in (ring[i], ring[i + 1])]
        u0, u1 = i / seg * tile, (i + 1) / seg * tile
        l.face([((s0 * r0, y0, c0 * r0), n0, (u0, 1)), ((s0 * r1, y1, c0 * r1), n0, (u0, 0)),
                ((s1 * r1, y1, c1 * r1), n1, (u1, 0)), ((s1 * r0, y0, c1 * r0), n1, (u1, 1))], mat, sel)


def disc(l, r, y, seg, mat, up=True, sel=None):
    """Triangle fan"""
    ring = [(math.sin(2 * math.pi * i / seg), math.cos(2 * math.pi * i / seg)) for i in range(seg + 1)]
    n = (0, 1 if up else -1, 0)
    for i in range(seg):
        a, b = (ring[i + 1], ring[i]) if up else (ring[i], ring[i + 1])
        l.face([((0, y, 0), n, (.5, .5))] + [((s * r, y, c * r), n, (.5 + s / 2, .5 + c / 2)) for s, c in (a, b)], mat, sel)


def solid(l, r, y0, y1, seg, sel=None):
    cone(l, r, y0, r, y1, seg, ("", ""), sel); disc(l, r, y1, seg, ("", ""), True, sel); disc(l, r, y0, seg, ("", ""), False, sel)


def projector(name, profile, lens_r, lens_y, seg, mass, hull):
    """profile: [(radius, y, material)] from the ground to the lens"""
    l = Lod(1.0)
    for (r0, y0, _), (r1, y1, m) in zip(profile, profile[1:]): cone(l, r0, y0, r1, y1, seg, m, tile=4)
    disc(l, lens_r, lens_y, seg, LENS, sel="lens")
    # Underside: visible when the projector is held or carried by a vehicle
    disc(l, profile[0][0], profile[0][1], seg, DARK, up=False)
    l.props = [("autocenter", "0")]
    lods = [l]
    sh = Lod(10000.0)
    r, y = profile[1][0] * .98, profile[-1][1] * .98
    ring = [(math.sin(2 * math.pi * i / 16) * r, math.cos(2 * math.pi * i / 16) * r) for i in range(17)]
    for i in range(16):
        (a, b), (c, d) = ring[i], ring[i + 1]
        n = (a / r, 0, b / r)
        sh.face([((a, .002, b), n, (0, 0)), ((a, y, b), n, (0, 0)), ((c, y, d), n, (0, 0))])
        sh.face([((a, .002, b), n, (0, 0)), ((c, y, d), n, (0, 0)), ((c, .002, d), n, (0, 0))])
        sh.face([((0, y, 0), (0, 1, 0), (0, 0)), ((c, y, d), (0, 1, 0), (0, 0)), ((a, y, b), (0, 1, 0), (0, 0))])
        sh.face([((0, .002, 0), (0, -1, 0), (0, 0)), ((a, .002, b), (0, -1, 0), (0, 0)), ((c, .002, d), (0, -1, 0), (0, 0))])
    lods.append(sh)
    for res in (1e13, 6e15, 7e15):
        g = Lod(res)
        for i, (r, y0, y1) in enumerate(hull): solid(g, r, y0, y1, 12, f"Component{i + 1:02d}")
        if res == 1e13:
            g.mass = mass
            g.props = [("autocenter", "0"), ("class", "house"), ("dammage", "no")]
        lods.append(g)
    save(name, lods)


def quad(l, x0, y0, x1, y1, mat, sel=None, uv=None):
    """Vertical quad, both windings so that culling never hides it; the picture reads correctly when looking along +Z"""
    u0, v0, u1, v1 = uv or (0, 1, 1, 0)
    v = [((x0, y0, 0), (0, 0, -1), (u0, v0)), ((x0, y1, 0), (0, 0, -1), (u0, v1)), ((x1, y1, 0), (0, 0, -1), (u1, v1)), ((x1, y0, 0), (0, 0, -1), (u1, v0))]
    l.face(v, mat, sel); l.face(v[::-1], mat, sel)


def models():
    # Hologram: horizontal strips, alternately bright and dim = scan lines that belong to the hologram
    l, n = Lod(1.0), 150
    for i in range(n):
        y0, y1 = i / n, (i + 1) / n
        quad(l, -.5, y0 - .5, .5, y1 - .5, ("#(argb,8,8,3)color(0,0,0,0.5,CA)", P + ("holo_dim_0.rvmat" if i % 2 else "holo_0.rvmat")), "dim" if i % 2 else "screen", (0, 1 - y0, 1, 1 - y1))
    l.props = [("autocenter", "0"), ("lodnoshadow", "1")]
    save("screen", [l])
    l = Lod(1.0)
    quad(l, -.5, -.5, .5, .5, ("#(argb,8,8,3)color(0,0,0,1,CO)", P + "black.rvmat"))
    l.props = [("autocenter", "0"), ("lodnoshadow", "1")]
    save("backdrop", [l])
    # Light beam: 1 m high truncated cone
    l = Lod(1.0)
    cone(l, .16, 0, .5, 1, 32, (P + "beam_ca.paa", P + "beam_0.rvmat"), "beam")
    l.faces += [(v[::-1], m) for v, m in l.faces]
    l.sel["beam"] = list(range(len(l.faces)))
    l.props = [("autocenter", "0"), ("lodnoshadow", "1")]
    save("beam", [l])

    projector("table", [(1.10, 0, METAL), (1.10, .06, DARK), (1.04, .10, METAL), (1.00, .30, METAL), (.94, .34, METAL), (.72, .34, DARK), (.70, .38, DARK),
                        (.66, .60, METAL), (.60, .66, METAL), (.44, .66, METAL), (.42, .63, DARK), (.40, .63, DARK)], .40, .63, 40, 250,
              [(1.06, 0, .34), (.68, .30, .66)])
    projector("puck", [(.060, 0, DARK), (.068, .005, DARK), (.068, .018, METAL), (.057, .027, METAL), (.041, .027, DARK), (.039, .024, DARK)], .039, .024, 24, 1,
              [(.068, 0, .027)])
    with open(f"{C}/models/model.cfg", "w") as f:
        f.write('class CfgModels {\n    class Default {\n        sectionsInherit = "";\n        sections[] = {};\n        skeletonName = "";\n    };\n'
                '    class screen: Default {sections[] = {"screen", "dim"};};\n    class backdrop: Default {};\n    class beam: Default {sections[] = {"beam"};};\n'
                '    class table: Default {sections[] = {"lens"};};\n    class puck: table {};\n};\n')


# Aspect ratios of the screens: the camera of a hologram films with the proportions of the screen
ASPECTS, SLOTS = (1.25, 1.333, 1.6, 1.778, 2.37, 3.556), 8


def cabin():
    """Panels of the holograms drawn in the interface, over the interior of a vehicle (see hologramCabin): one per slot and per
    aspect ratio, because neither the texture nor the proportions of an interface object can be changed by script"""
    config = ["// Generated by tools/build_assets.py"]
    base = ('ambient[] = {{1, 1, 1, 1}};\ndiffuse[] = {{1, 1, 1, 1}};\nforcedDiffuse[] = {{0, 0, 0, 0}};\nemmisive[] = {{0, 0, 0, 1}};\nspecular[] = {{0, 0, 0, 1}};\n'
            'specularPower = 40;\nPixelShaderID = "{}";\nVertexShaderID = "Basic";\nrenderFlags[] = {{"NoZWrite"{}}};\n{}')
    def write(name, *a):
        with open(f"{C}/{name}.rvmat", "w") as h: h.write(base.format(*a))
    write("cabin_beam", "Normal", ', "AddBlend"', "")
    write("cabin_shade", "Normal", "", "")
    def add(name, model): config.append(f'class GVAR(cabin_{name}): GVAR(cabin_base) {{model = QPATHTOF(data\\models\\{model}.p3d);}};')
    for slot in range(SLOTS):
        # The base texture is transparent, so the engine respects the additive blending; the picture multiplies it
        write(f"cabin_{slot}", "Detail", ', "AddBlend"', f'class Stage1 {{\n    texture = "#(argb,1024,1024,1)r2t(brgholo{slot},1.0)";\n    uvSource = "tex";\n'
              '    class uvTransform {\n        aside[] = {1, 0, 0};\n        up[] = {0, 1, 0};\n        dir[] = {0, 0, 0};\n        pos[] = {0, 0, 0};\n    };\n};\n')
        for i, aspect in enumerate(ASPECTS):
            l = Lod(1.0)
            quad(l, -aspect / 2, -.5, aspect / 2, .5, (P + "scan_ca.paa", P + f"cabin_{slot}.rvmat"))
            l.props = [("autocenter", "0"), ("lodnoshadow", "1")]
            save(f"cabin_{slot}_{i}", [l]); add(f"{slot}_{i}", f"cabin_{slot}_{i}")
    l = Lod(1.0)
    quad(l, -.5, -.5, .5, .5, (P + "shade_ca.paa", P + "cabin_shade.rvmat"))
    l.props = [("autocenter", "0"), ("lodnoshadow", "1")]
    save("cabin_shade", [l]); add("shade", "cabin_shade")
    l = Lod(1.0)
    cone(l, .16, 0, .5, 1, 32, (P + "beam_ca.paa", P + "cabin_beam.rvmat"))
    l.props = [("autocenter", "0"), ("lodnoshadow", "1")]
    save("cabin_beam", [l]); add("beam", "cabin_beam"); add("puck", "puck")
    with open("addons/comm/ui/RscCabin.hpp", "w") as f: f.write("\n".join(config) + "\n")


def rvmats():
    base = ('ambient[] = {{{a}, {a}, {a}, 1}};\ndiffuse[] = {{{a}, {a}, {a}, 1}};\nforcedDiffuse[] = {{0, 0, 0, 0}};\nemmisive[] = {{{e}, 1}};\n'
            'specular[] = {{{s}, {s}, {s}, 1}};\nspecularPower = 40;\nPixelShaderID = "Normal";\nVertexShaderID = "Basic";\n{f}')
    add = 'renderFlags[] = {"NoZWrite", "AddBlend"};\n'
    # Hologram and beam: one version for the night (0), the twilight (1) and the day (2), chosen by hologramFrame
    glow = []
    for i, g in enumerate((18, 400, 1300)):
        glow += [(f"holo_{i}", 0, f"{g}, {g}, {g}", 0, add), (f"holo_dim_{i}", 0, ", ".join([str(g * .5)] * 3), 0, add),
                 (f"beam_{i}", 0, f"{g * .12:.1f}, {g * .25:.1f}, {g * .5:.1f}", 0, add)]
    for name, a, e, s, f in (*glow, ("black", 0, "0, 0, 0", 0, ""), ("lens", .5, "8, 20, 40", 0, ""), ("metal", 1, "0, 0, 0", .25, "")):
        with open(f"{C}/{name}.rvmat", "w") as h: h.write(base.format(a=a, e=e, s=s, f=f))


def paa(img, name):
    img.save(f"{C}/{name}.png")
    if os.path.exists(f"{C}/{name}.paa"): os.remove(f"{C}/{name}.paa")
    subprocess.run(["hemtt", "utils", "paa", "convert", f"{C}/{name}.png", f"{C}/{name}.paa"], check=True, stdout=subprocess.DEVNULL)
    os.remove(f"{C}/{name}.png")


def textures():
    random.seed(7)
    for name, g in (("metal_co", 118), ("dark_co", 46)):
        im = Image.effect_noise((512, 512), 16).resize((512, 512)).filter(ImageFilter.GaussianBlur(1))
        im = im.point(lambda v, g=g: max(0, min(255, g + (v - 128) // 2)))
        im = Image.merge("RGB", [im, im.point(lambda v: min(255, v + 3)), im.point(lambda v: min(255, v + 7))])
        d = ImageDraw.Draw(im)
        for x in range(0, 512, 128): d.line([(x, 0), (x, 512)], fill=(g // 3,) * 3, width=3)
        for _ in range(60):
            x, y = random.randrange(512), random.randrange(512)
            d.line([(x, y), (x + random.randint(-30, 30), y + random.randint(-6, 6))], fill=(min(255, g + 40),) * 3)
        paa(im, name)
    beam = Image.new("RGBA", (64, 256))
    beam.putdata([(110, 180, 255, int(120 * (y / 255) ** 1.6)) for y in range(256) for _ in range(64)])
    paa(beam, "beam_ca")
    # Interface objects: scan lines, and a dark halo that keeps the hologram readable in front of a bright windscreen
    scan = Image.new("RGBA", (16, 512))
    scan.putdata([((255, 255, 255, 128) if y // 4 % 2 else (150, 150, 150, 128)) for y in range(512) for _ in range(16)])
    paa(scan, "scan_ca")
    shade = Image.new("RGBA", (128, 128))
    shade.putdata([(4, 14, 34, int(130 * max(0, 1 - ((x - 63.5) / 34) ** 2 - ((y - 63.5) / 63) ** 2) ** .7)) for y in range(128) for x in range(128)])
    paa(shade, "shade_ca")
    # Icon: projector + figure
    S = 512
    im = Image.new("RGBA", (S, S)); d = ImageDraw.Draw(im); w = (255, 255, 255, 255)
    d.polygon([(200, 400), (312, 400), (400, 60), (112, 60)], fill=(255, 255, 255, 60))
    d.ellipse([216, 80, 296, 160], fill=w); d.rounded_rectangle([186, 172, 326, 372], 50, fill=w)
    for y in range(80, 380, 26): d.line([(150, y), (362, y)], fill=(0, 0, 0, 0), width=7)
    d.ellipse([110, 385, 402, 465], fill=w); d.ellipse([190, 400, 322, 435], fill=(0, 0, 0, 0))
    paa(im.resize((128, 128), Image.LANCZOS), "ui/icon_ca")


def sounds():
    rate = 44100
    def write(name, dur, fn):
        with wave.open(f"{C}/sounds/{name}.wav", "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
            w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, fn(i / rate))) * 26000)) for i in range(int(dur * rate))))
        out = f"{C}/sounds/{name}.ogg"
        if os.path.exists(out): os.remove(out)
        subprocess.run(["hemtt", "utils", "audio", "convert", f"{C}/sounds/{name}.wav", out], check=True, stdout=subprocess.DEVNULL)
        os.remove(f"{C}/sounds/{name}.wav")
    sin = lambda f, t: math.sin(2 * math.pi * f * t)
    def ring(t):
        k = t % .32
        return 0 if t > .96 or k > .24 else .45 * sin(1250 + 260 * sin(24, t) * .02 + (180 if int(t / .32) % 2 else 0), t) * min(1, k * 60, (.24 - k) * 60) * (.6 + .4 * sin(31, t))
    write("ring", 1.1, ring)
    rnd = random.Random(3)
    sweep = lambda t, d, a, b: .4 * math.sin(2 * math.pi * (a * t + (b - a) * t * t / (2 * d))) * min(1, t * 40, (d - t) * 12) + rnd.uniform(-.12, .12) * (1 - t / d)
    write("connect", .7, lambda t: sweep(t, .7, 180, 1100))
    write("end", .5, lambda t: sweep(t, .5, 900, 120))


if __name__ == "__main__":
    models(); cabin(); rvmats(); textures(); sounds()
