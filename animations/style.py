"""Shared style for the Manim animations: the book's colours in light and dark mode.

The scenes import from here (`from style import INK, ACCENT, ...`); animations/make.sh puts
this folder on PYTHONPATH. The theme is chosen with the environment variable THEME (light
or dark). make.sh renders each scene in both themes, and the shortcode {{< animation >}}
shows the one that matches the reader's mode.

The colours are taken from style/theme.scss, style/theme-dark.scss and style/classic.css.
If they change there, change them here too and render the animations again.
"""
import os

from manim import config

THEME = os.environ.get("THEME", "light")

_COLOURS = {
    # From style/theme.scss and style/classic.css
    "light": dict(bg="#ffffff", ink="#1c1b19", faint="#696969",
                  accent="#9a3324", blue="#00509e", green="#2b8a6e"),
    # From style/theme-dark.scss and dark mode in style/classic.css
    "dark": dict(bg="#1b1f24", ink="#dfe3e8", faint="#8b929a",
                 accent="#c9604f", blue="#3d85d1", green="#3fae8c"),
}[THEME]

BG = _COLOURS["bg"]
INK = _COLOURS["ink"]
FAINT = _COLOURS["faint"]
ACCENT = _COLOURS["accent"]
BLUE = _COLOURS["blue"]
GREEN = _COLOURS["green"]  # from $callout-color-tip in style/theme.scss

# 4:3 fits both the 900 px wide main column and mobile screens.
# The pixel height comes from the quality option (-ql, -qh, ...); the width is set here.
config.background_color = BG
config.pixel_width = round(config.pixel_height * 4 / 3) // 2 * 2
config.frame_height = 8
config.frame_width = 8 * 4 / 3


def num(x, decimals=3, decimal_comma=False):
    """A number for MathTex, e.g. 0.333, or 0{,}333 for books that use a decimal comma."""
    text = f"{x:.{decimals}f}"
    return text.replace(".", "{,}") if decimal_comma else text
