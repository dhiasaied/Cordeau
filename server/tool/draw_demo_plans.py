"""Draws the two demonstration plans (Pillow). Run from server/."""
from PIL import Image, ImageDraw, ImageFont

S = 2
INK, SOFT, FILL = "#15202b", "#7c8894", "#e9edf0"
font = lambda n, w="400": ImageFont.truetype(f"assets/fonts/Archivo-{w}.ttf", n * S)


def sheet(title, sub, number):
    im = Image.new("RGB", (1400 * S, 990 * S), "white")
    d = ImageDraw.Draw(im)
    d.rectangle([24 * S, 24 * S, 1376 * S, 966 * S], outline=INK, width=2 * S)
    d.rectangle([980 * S, 868 * S, 1376 * S, 966 * S], outline=INK, width=2 * S)
    d.line([1270 * S, 868 * S, 1270 * S, 966 * S], fill=INK, width=S)
    d.text((996 * S, 884 * S), title, font=font(21, "600"), fill=INK)
    d.text((996 * S, 914 * S), sub, font=font(14), fill=INK)
    d.text((996 * S, 936 * S), "Médiathèque des Tilleuls, éch. 1/100", font=font(13), fill=SOFT)
    d.text((1323 * S, 917 * S), number, font=font(30, "600"), fill=INK, anchor="mm")
    return im, d


def wall(d, x1, y1, x2, y2, t=12):
    d.rectangle([(min(x1, x2) - t / 2) * S, (min(y1, y2) - t / 2) * S,
                 (max(x1, x2) + t / 2) * S, (max(y1, y2) + t / 2) * S], fill=INK)


def gap(d, x1, y1, x2, y2, t=12, window=False):
    box = [(x1 - (t / 2 if x1 == x2 else 0)) * S, (y1 - (t / 2 if y1 == y2 else 0)) * S,
           (x2 + (t / 2 if x1 == x2 else 0)) * S, (y2 + (t / 2 if y1 == y2 else 0)) * S]
    d.rectangle(box, fill="white")
    if window:
        d.rectangle(box, outline=INK, width=S)
        if y1 == y2:
            d.line([x1 * S, y1 * S, x2 * S, y1 * S], fill=INK, width=S)
        else:
            d.line([x1 * S, y1 * S, x1 * S, y2 * S], fill=INK, width=S)


def door(d, x, y, r, start):
    d.arc([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], start, start + 90, fill=SOFT, width=S)


def grid(d, xs, ys):
    for i, x in enumerate(xs):
        for y in range(76, 836, 14):
            d.line([x * S, y * S, x * S, (y + 8) * S], fill="#b9c2ca", width=S)
        d.ellipse([(x - 15) * S, 46 * S, (x + 15) * S, 76 * S], outline=INK, width=S)
        d.text((x * S, 61 * S), "ABCDEF"[i], font=font(15, "600"), fill=INK, anchor="mm")
    for i, y in enumerate(ys):
        for x in range(86, 1320, 14):
            d.line([x * S, y * S, (x + 8) * S, y * S], fill="#b9c2ca", width=S)
        d.ellipse([54 * S, (y - 15) * S, 84 * S, (y + 15) * S], outline=INK, width=S)
        d.text((69 * S, y * S), str(i + 1), font=font(15, "600"), fill=INK, anchor="mm")


def room(d, x, y, name, area):
    d.text((x * S, y * S), name, font=font(17, "600"), fill=INK, anchor="mm")
    d.text((x * S, (y + 21) * S), area, font=font(14), fill=SOFT, anchor="mm")


def cote(d, x1, x2, y, text):
    d.line([x1 * S, y * S, x2 * S, y * S], fill=SOFT, width=S)
    for x in (x1, x2):
        d.line([(x - 5) * S, (y + 5) * S, (x + 5) * S, (y - 5) * S], fill=INK, width=S)
    d.text(((x1 + x2) / 2 * S, (y - 10) * S), text, font=font(13), fill=INK, anchor="mm")


XS, YS = [140, 390, 640, 890, 1140, 1300], [130, 400, 600, 790]

im, d = sheet("Plan de niveau, RDC", "Architecture", "A-02")
grid(d, XS, YS)
for a in [(140, 130, 1300, 130), (140, 790, 1300, 790), (140, 130, 140, 790), (1300, 130, 1300, 790)]:
    wall(d, *a, 16)
for a in [(640, 130, 640, 400), (140, 400, 640, 400), (890, 400, 1300, 400), (890, 400, 890, 790),
          (1140, 130, 1140, 400), (390, 600, 390, 790), (140, 600, 390, 600), (890, 600, 1140, 600), (1140, 400, 1140, 790)]:
    wall(d, *a, 9)
for a in [(200, 130, 360, 130), (430, 130, 590, 130), (700, 130, 1080, 130), (190, 790, 330, 790), (930, 790, 1090, 790)]:
    gap(d, *a, 16, True)
gap(d, 140, 460, 140, 560, 16, True)
gap(d, 1300, 180, 1300, 340, 16, True)
gap(d, 560, 790, 740, 790, 16)
for x, y, x2, y2 in [(520, 400, 590, 400), (960, 400, 1030, 400), (290, 600, 350, 600), (890, 640, 890, 700), (1140, 640, 1140, 700), (1190, 400, 1250, 400)]:
    gap(d, x, y, x2, y2, 9)
door(d, 520, 400, 70, 0); door(d, 960, 400, 70, 0); door(d, 290, 600, 60, 0)
door(d, 560, 790, 90, 270); door(d, 740, 790, 90, 180); door(d, 1190, 400, 60, 0)
for i in range(7):
    d.rectangle([(700 + i * 54) * S, 180 * S, (724 + i * 54) * S, 330 * S], outline=SOFT, fill=FILL, width=S)
for i in range(9):
    d.line([(1155 + i * 16) * S, 470 * S, (1155 + i * 16) * S, 560 * S], fill=SOFT, width=S)
for x in XS[1:5]:
    for y in YS[1:3]:
        d.rectangle([(x - 9) * S, (y - 9) * S, (x + 9) * S, (y + 9) * S], fill=INK)
room(d, 390, 250, "Salle de lecture jeunesse", "148 m²"); room(d, 890, 365, "Collections adultes", "152 m²")
room(d, 640, 560, "Hall d'accueil", "186 m²"); room(d, 265, 500, "Atelier", "56 m²")
room(d, 265, 700, "Sanitaires", "31 m²"); room(d, 1015, 500, "Bureau équipe", "42 m²")
room(d, 1015, 700, "Réserve", "39 m²"); room(d, 1220, 250, "Studio son", "34 m²")
room(d, 1220, 620, "Escalier", "28 m²")
for i in range(5):
    cote(d, XS[i], XS[i + 1], 828, ["6,25", "6,25", "6,25", "6,25", "4,00"][i])
im.resize((1400, 990), Image.LANCZOS).save("assets/demo/plan-rdc.png", optimize=True)

im, d = sheet("Coffrage plancher haut RDC", "Structure béton", "S-11")
grid(d, XS, YS)
d.rectangle([140 * S, 130 * S, 1300 * S, 790 * S], fill="#f4f6f7", outline=INK, width=3 * S)
for x in XS:
    d.line([(x - 7) * S, 130 * S, (x - 7) * S, 790 * S], fill=SOFT, width=S)
    d.line([(x + 7) * S, 130 * S, (x + 7) * S, 790 * S], fill=SOFT, width=S)
for y in YS:
    d.line([140 * S, (y - 7) * S, 1300 * S, (y - 7) * S], fill=SOFT, width=S)
    d.line([140 * S, (y + 7) * S, 1300 * S, (y + 7) * S], fill=SOFT, width=S)
for x in XS:
    for y in YS:
        d.rectangle([(x - 12) * S, (y - 12) * S, (x + 12) * S, (y + 12) * S], fill=INK)
for i in range(5):
    for j in range(3):
        cx, cy = (XS[i] + XS[i + 1]) / 2, (YS[j] + YS[j + 1]) / 2
        if (i, j) == (4, 1):
            d.rectangle([(XS[4] + 14) * S, 420 * S, (XS[5] - 14) * S, 580 * S], fill="white", outline=INK, width=2 * S)
            d.line([(XS[4] + 14) * S, 420 * S, (XS[5] - 14) * S, 580 * S], fill=INK, width=S)
            d.line([(XS[5] - 14) * S, 420 * S, (XS[4] + 14) * S, 580 * S], fill=INK, width=S)
            continue
        d.text((cx * S, (cy - 10) * S), f"D{j * 5 + i + 1}", font=font(18, "600"), fill=INK, anchor="mm")
        d.text((cx * S, (cy + 12) * S), "ép. 22", font=font(14), fill=SOFT, anchor="mm")
for i in range(5):
    cote(d, XS[i], XS[i + 1], 828, ["6,25", "6,25", "6,25", "6,25", "4,00"][i])
im.resize((1400, 990), Image.LANCZOS).save("assets/demo/plan-coffrage.png", optimize=True)
