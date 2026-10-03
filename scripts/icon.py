"""Draws resources/drawables/launcher_icon.png, the face in miniature: a ring
of dots, most of them lit, with the hot seconds dot, round a grid of dots.
Run it with `python3 scripts/icon.py` (it needs Pillow)."""
import math
from pathlib import Path

from PIL import Image, ImageDraw

SIZE = 54  # the Forerunner 165's launcher icon
SCALE = 8  # drawn big and scaled down, for soft edges
DIM, WHITE, ACCENT = (52, 54, 58), (245, 246, 248), (255, 72, 40)

big = SIZE * SCALE
image = Image.new("RGB", (big, big), (0, 0, 0))
draw = ImageDraw.Draw(image)


def dot(x, y, radius, colour):
    x, y, radius = x * SCALE, y * SCALE, radius * SCALE
    draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=colour)


centre = SIZE / 2
for i in range(24):
    angle = 2 * math.pi * i / 24 - math.pi / 2
    x, y = centre + 24 * math.cos(angle), centre + 24 * math.sin(angle)
    if i == 17:
        dot(x, y, 2.4, ACCENT)
    else:
        dot(x, y, 1.4, WHITE if i < 17 else DIM)
for row in range(5):
    for column in range(5):
        lit = (row + column) % 2 == 0
        dot(centre + (column - 2) * 7, centre + (row - 2) * 7, 2.2, WHITE if lit else DIM)

out = Path(__file__).resolve().parent.parent / "resources/drawables/launcher_icon.png"
image.resize((SIZE, SIZE), Image.LANCZOS).save(out)
print(f"Drew {out}")
