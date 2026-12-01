"""Label the two Finder captures (taken with sidebar, path bar and preview pane
hidden) and save them as docs/before.png and docs/after.png."""
import sys
from PIL import Image, ImageDraw, ImageFont

before, after, out_dir = sys.argv[1:4]


def prep(path, label, color):
    im = Image.open(path).convert("RGB")
    bar = 56 * im.size[0] // 1400 + 40
    canvas = Image.new("RGB", (im.size[0], im.size[1] + bar), (30, 30, 30))
    canvas.paste(im, (0, bar))
    d = ImageDraw.Draw(canvas)
    try:
        font = ImageFont.truetype("/System/Library/Fonts/SFNS.ttf", bar * 3 // 5)
    except OSError:
        font = ImageFont.load_default()
    d.text((24, bar // 5), label, fill=color, font=font)
    return canvas


a = prep(before, "Before: icon view, no grouping", (255, 120, 110))
b = prep(after, "After: List view, grouped by Kind, sorted by Name", (120, 220, 130))
for im, name in ((a, "before.png"), (b, "after.png")):
    im.resize((im.size[0] // 2, im.size[1] // 2), Image.LANCZOS).save(f"{out_dir}/{name}", optimize=True)
