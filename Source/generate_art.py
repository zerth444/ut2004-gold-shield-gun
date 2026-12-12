from argparse import ArgumentParser
from io import BytesIO
from pathlib import Path

from PIL import Image


GOLD_BRIGHTNESS = 0.76
PALETTE = (
    (0.00, (19, 9, 2)),
    (0.18, (104, 57, 6)),
    (0.42, (221, 146, 12)),
    (0.68, (246, 180, 34)),
    (0.86, (255, 208, 82)),
    (1.00, (255, 237, 154)),
)


def decode(path):
    data = bytearray(path.read_bytes())
    if data[:4] == b"DDS " and data[84:88] in (b"DXT1", b"DXT3", b"DXT5") and not any(data[80:84]):
        data[80] = 4
    return Image.open(BytesIO(data)).convert("RGBA")


def is_green_panel(r, g, b):
    other = max(r, b)
    return g - other >= 8 and g >= other * 1.14


def metal_color(r, g, b, a):
    if not is_green_panel(r, g, b):
        return r, g, b, a
    intensity = (g / 255) ** 0.65
    for (low, dark), (high, bright) in zip(PALETTE, PALETTE[1:]):
        if intensity <= high:
            mix = max(0, (intensity - low) / (high - low))
            return tuple(round(GOLD_BRIGHTNESS * (left + (right - left) * mix))
                         for left, right in zip(dark, bright)) + (a,)
    return tuple(round(GOLD_BRIGHTNESS * channel) for channel in PALETTE[-1][1]) + (a,)


def light_color(r, g, b, a):
    intensity = max(r, g, b) / 255
    red = min(1.0, intensity * 1.24)
    green = red * (0.58 + 0.27 * intensity)
    blue = red * (0.22 + 0.51 * intensity ** 2.2)
    return round(255 * red), round(255 * green), round(255 * blue), a


def sheen(r, g, b, a):
    if not is_green_panel(r, g, b):
        return 255, 255, 255, 0
    shine = round(170 * (g / 255) ** 0.70)
    # Blend 85% of the polished reflection into the original panel texture.
    return 255, 255, 255, int(0.85 * min(255, int(shine * 2.05 + 0.5)) + 0.5)


def apply_palette(image, transform):
    pixels = image.get_flattened_data() if hasattr(image, "get_flattened_data") else image.getdata()
    image.putdata([transform(*pixel) for pixel in pixels])
    return image


parser = ArgumentParser()
parser.add_argument("exported_textures", type=Path)
parser.add_argument("--hud", type=Path, help="Generic.HUD.dds exported from HudContent.utx")
args = parser.parse_args()
art = Path(__file__).parent / "GoldShield2004" / "Textures"
art.mkdir(parents=True, exist_ok=True)
for original, output, transform in (
    ("Skins.ShieldTex0", "GoldMetal", metal_color),
    ("Skins.ShieldTex0", "GoldMetalSheen", sheen),
    ("Shield.shield_elec_green_a", "GoldShieldFlow", light_color),
    ("Shield.shield_elec_green_rip_a", "GoldShieldRipple", light_color),
    ("Shield.ShieldSpark", "GoldShieldSpark", light_color),
    ("Shock.shock_ring_b", "GoldImpactRing", light_color),
):
    source = decode(args.exported_textures / f"{original}.dds")
    apply_palette(source, transform).save(art / f"{output}.tga")

if args.hud is not None:
    icon = decode(args.hud).crop((169, 39, 241, 77))
    atlas = Image.new("RGBA", (128, 64))
    atlas.paste(apply_palette(icon, metal_color), (2, 2))
    atlas.save(art / "GoldWeaponIcon.tga")
