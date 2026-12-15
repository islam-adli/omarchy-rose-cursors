from pathlib import Path
from PIL import Image
import re, struct, tomllib, subprocess, io, zipfile, sys, os
from concurrent.futures import ThreadPoolExecutor

root = Path(__file__).resolve().parent
src = root / "hyprcursors_uncompressed"

os.environ["RAYON_NUM_THREADS"] = "1"


def pack(*v):
    return struct.pack("<" + "I" * len(v), *v)


def render(svg, size):
    data = subprocess.check_output(
        ["rsvg-convert", "-w", str(size), "-h", str(size)], input=svg.encode()
    )
    return Image.open(io.BytesIO(data)).convert("RGBA")


def build(slug, path):
    c = tomllib.loads(path.read_text())
    name = "Rose-" + slug
    dest = root / "themes" / name
    hc = dest / "hyprcursors"
    xc = dest / "cursors"
    for d in (hc, xc):
        d.mkdir(parents=True, exist_ok=True)
    (dest / "manifest.hl").write_text(
        (root / "manifest.hl").read_text().replace("rose-pine-hyprcursor", name)
    )
    (dest / "index.theme").write_text(f"[Icon Theme]\nName={name}\nInherits=Adwaita\n")
    fill = c["accent"]
    edge = c["background"]

    def lum(col):
        return sum(
            w * ((x / 255 + 0.055) / 1.055) ** 2.4
            for w, x in zip((0.2126, 0.7152, 0.0722), bytes.fromhex(col[1:]))
        )

    if (max(lum(fill), lum(edge)) + 0.05) / (min(lum(fill), lum(edge)) + 0.05) < 3:
        edge = "#101014" if lum(fill) > 0.18 else "#fffafa"
    colors = {
        "#e0def4": fill,
        "#191724": edge,
        "#9ccfd8": c["cyan"],
        "#eb6f92": c["red"],
        "#ebbcba": c["magenta"],
        "#31748f": c["blue"],
        "#f6c177": c["yellow"],
        "#c4a7e7": c["magenta"],
    }
    for folder in sorted(src.iterdir()):
        if not folder.is_dir():
            continue
        key = folder.name
        meta = (folder / "meta.hl").read_text()
        svg = re.sub(
            "#[a-fA-F0-9]{6}",
            lambda m: colors.get(m[0].lower(), m[0]),
            (folder / (key + ".svg")).read_text(),
        )
        with zipfile.ZipFile(hc / (key + ".hlc"), "w", zipfile.ZIP_DEFLATED) as z:
            for filename, content in [("meta.hl", meta), (key + ".svg", svg)]:
                z.writestr(
                    zipfile.ZipInfo(filename),
                    content,
                    compress_type=zipfile.ZIP_DEFLATED,
                )
        x, y = [
            float(re.search("hotspot_" + a + r"\s*=\s*([.0-9]+)", meta)[1])
            for a in "xy"
        ]
        sizes = (24, 32, 36, 48, 64)
        header = b"Xcur" + pack(16, 65536, len(sizes))
        chunks = b""
        for s in sizes:
            im = render(svg, s).convert("RGBa")
            typ = 0xFFFD0002
            header += pack(typ, s, 16 + 12 * len(sizes) + len(chunks))
            chunks += pack(
                36, typ, s, 1, s, s, round(x * s), round(y * s), 0
            ) + im.tobytes("raw", "BGRa")
        (xc / key).write_bytes(header + chunks)
        for alias in re.findall(r"define_override\s*=\s*(\S+)", meta):
            f = xc / alias
            if not (src / alias).is_dir() and not f.is_symlink():
                f.symlink_to(key)
    print(name, flush=True)


if __name__ == "__main__":
    paths = [Path(p) for p in sys.argv[1:]] or sorted(
        (root / "palettes").glob("*.toml")
    )
    with ThreadPoolExecutor(6) as pool:
        list(pool.map(lambda p: build(p.stem, p), paths))
