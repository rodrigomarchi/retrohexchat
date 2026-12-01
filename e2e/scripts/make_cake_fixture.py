"""Draws `fixtures/birthday-cake.png`, the picture ASCII Art's picture tab is filmed and tested
with: a two-tier cake on a plate, frosting, strawberries and three lit candles, on a clear
background. Made here, not downloaded, so the fixture has no owner but the project.

    python3 e2e/scripts/make_cake_fixture.py
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

W, H = 320, 320
OUT = Path(__file__).resolve().parents[1] / "fixtures" / "birthday-cake.png"


def shaded_rect(draw, box, top, bottom):
    x0, y0, x1, y1 = box
    for y in range(y0, y1):
        t = (y - y0) / max(1, y1 - y0 - 1)
        colour = tuple(int(a + (b - a) * t) for a, b in zip(top, bottom))
        draw.line([(x0, y), (x1, y)], fill=colour + (255,))


def main() -> None:
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # The plate.
    d.ellipse([30, 262, 290, 300], fill=(200, 205, 215, 255))
    d.ellipse([45, 266, 275, 292], fill=(235, 238, 245, 255))
    # The bottom tier: chocolate, a pink band of frosting on top.
    shaded_rect(d, (60, 190, 260, 276), (120, 70, 45), (80, 45, 30))
    d.ellipse([60, 266, 260, 286], fill=(80, 45, 30, 255))
    d.ellipse([60, 178, 260, 202], fill=(250, 150, 190, 255))
    for x in range(66, 256, 22):
        d.ellipse([x, 190, x + 14, 214], fill=(250, 150, 190, 255))
    # The top tier: vanilla, white frosting.
    shaded_rect(d, (100, 120, 220, 190), (255, 225, 160), (230, 190, 120))
    d.ellipse([100, 180, 220, 198], fill=(230, 190, 120, 255))
    d.ellipse([100, 110, 220, 132], fill=(255, 255, 255, 255))
    for x in range(104, 214, 18):
        d.ellipse([x, 120, x + 12, 140], fill=(255, 255, 255, 255))
    # Strawberries round the bottom tier.
    for x in (78, 128, 178, 228):
        d.ellipse([x - 12, 172, x + 12, 196], fill=(220, 30, 50, 255))
        d.polygon([(x - 8, 172), (x + 8, 172), (x, 164)], fill=(40, 160, 60, 255))
    # Three candles, their flames.
    for x, colour in ((130, (80, 170, 255)), (160, (255, 210, 60)), (190, (120, 220, 120))):
        d.rectangle([x - 6, 70, x + 6, 118], fill=colour + (255,))
        for y in range(74, 118, 10):
            d.line([(x - 6, y + 6), (x + 6, y)], fill=(255, 255, 255, 255), width=2)
        d.line([(x, 70), (x, 62)], fill=(40, 40, 40, 255), width=2)
        d.ellipse([x - 9, 36, x + 9, 64], fill=(255, 150, 30, 255))
        d.ellipse([x - 5, 44, x + 5, 62], fill=(255, 240, 120, 255))
    img = img.filter(ImageFilter.SMOOTH)
    OUT.parent.mkdir(exist_ok=True)
    img.save(OUT)
    print(OUT)


if __name__ == "__main__":
    main()
