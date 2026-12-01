"""Save the two Finder captures (taken with sidebar, path bar and preview pane
hidden) as docs/finder-before.png and docs/finder-after.png at half size. Captions live in
the README, not in the images."""
import sys
from PIL import Image

before, after, out_dir = sys.argv[1:4]
for src, name in ((before, "finder-before.png"), (after, "finder-after.png")):
    im = Image.open(src).convert("RGB")
    im.resize((im.size[0] // 2, im.size[1] // 2), Image.LANCZOS).save(f"{out_dir}/{name}", optimize=True)
