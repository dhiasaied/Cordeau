"""Draws the app icon in every size: a mason's line taut between two stakes.

Run from the app folder: python tool/draw_icon.py
"""
import glob
import os
import re
from PIL import Image, ImageDraw

BLUE = (23, 70, 162)
WHITE = (255, 255, 255)
S = 1024 * 4  # drawn large, then reduced


def mark(scale=1.0):
    """The mark in white on a transparent square; [scale] shrinks it."""
    image = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(image)

    def at(v):
        return (0.5 + (v - 0.5) * scale) * S

    def bar(x0, y0, x1, y1, r):
        d.rounded_rectangle([at(x0), at(y0), at(x1), at(y1)],
                            radius=r * S * scale, fill=WHITE)

    for x in (.23, .77):  # stakes, pointed into the ground
        bar(x - .035, .27, x + .035, .66, .02)
        d.polygon([(at(x - .035), at(.64)), (at(x + .035), at(.64)),
                   (at(x), at(.76))], fill=WHITE)
    bar(.21, .405, .79, .455, .025)  # the line
    for x in (.23, .77):  # its knots
        r = .062
        d.ellipse([at(x - r), at(.43 - r), at(x + r), at(.43 + r)], fill=WHITE)
    return image


def flat(size, scale=1.0, radius=0.0):
    ground = Image.new('RGBA', (S, S), BLUE + (255,))
    ground.alpha_composite(mark(scale))
    if radius:
        mask = Image.new('L', (S, S), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, S, S], radius * S, 255)
        ground.putalpha(mask)
    return ground.resize((size, size), Image.LANCZOS)


res = 'android/app/src/main/res'
for density, factor in dict(mdpi=1, hdpi=1.5, xhdpi=2, xxhdpi=3, xxxhdpi=4).items():
    folder = f'{res}/mipmap-{density}'
    flat(int(48 * factor), radius=.2).save(f'{folder}/ic_launcher.png')
    # The launcher crops adaptive icons to the middle 66 of 108.
    size = int(108 * factor)
    mark(.68).resize((size, size), Image.LANCZOS).save(f'{folder}/ic_launcher_foreground.png')
os.makedirs(f'{res}/mipmap-anydpi-v26', exist_ok=True)
with open(f'{res}/mipmap-anydpi-v26/ic_launcher.xml', 'w', encoding='utf8') as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/brand" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
''')
for path in glob.glob('ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png'):
    side, times = re.search(r'-([\d.]+)x[\d.]+@(\d)x', path).groups()
    flat(round(float(side) * int(times))).convert('RGB').save(path)
