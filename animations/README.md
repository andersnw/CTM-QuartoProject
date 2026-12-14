# Animations with Manim

Short animations made with [Manim Community](https://www.manim.community/). The style, the build script, the scenes and the finished videos live here in `animations/`. The shortcode is in `filters/animation.lua`.

The animations are shown only in the online book. In the booklets the shortcode disappears.

## Files

| File | What |
|---|---|
| `style.py` | The book's colours for light and dark mode (`BG`, `INK`, `FAINT`, `ACCENT`, `BLUE`, `GREEN`), the 4:3 format and `num()` for numbers in MathTex. The theme is chosen with `THEME=light\|dark`. |
| `make.py` | Renders a scene in both themes and makes poster images. |
| `../filters/animation.lua` | The shortcode `{{< animation >}}`, registered under `shortcodes:` in `_quarto.yml`. |
| `../style/styles.css` | `figure.animation`: shows the video that matches the mode. |

## Setup

Manim gets its own virtual environment in the project root, separate from `.venv`:

```bash
python3 -m venv .venv-manim
```

Then install Manim in it. The path to `pip` differs:

| System | Command |
|---|---|
| macOS, Linux | `.venv-manim/bin/pip install manim` |
| Windows (PowerShell) | `.venv-manim\Scripts\pip install manim` |

(On Windows, write `py` or `python` instead of `python3`.) `make.py` finds Manim in `.venv-manim` on every system.

Manim also needs LaTeX, ffmpeg, and the Cairo and Pango libraries:

| System | Install |
|---|---|
| macOS | `brew install cairo pango pkgconf ffmpeg` and [MacTeX](https://www.tug.org/mactex/) or `brew install --cask basictex` |
| Ubuntu/Debian | `sudo apt install libcairo2-dev libpango1.0-dev ffmpeg texlive-latex-extra` |
| Windows | `winget install Gyan.FFmpeg` and [MiKTeX](https://miktex.org/download). Cairo and Pango come with the Manim wheels. |

See the [Manim installation guide](https://docs.manim.community/en/stable/installation.html) if something is missing.

## Making an animation

Write the scene in `animations/<chapter>.py`, and import colours and helpers from `style`:

```python
from manim import *
from style import ACCENT, BLUE, INK, FAINT, num

class MyScene(Scene):
    def construct(self):
        ...
```

Make the videos from the project root:

```bash
python animations/make.py animations/integration.py RiemannSums        # full quality (1440×1080)
python animations/make.py animations/integration.py RiemannSums -ql    # quick draft
```

This gives `animations/riemannsums-{light,dark}.{mp4,png}`, which are committed. The intermediate files go to `animations/_media/<scene>/`, so several scenes can be rendered at the same time.

3D scenes (`ThreeDScene`) are slow to render in full quality, especially with `Arrow3D`. Use `-ql` while working, or `-s` for the last frame only.

## Embedding in a chapter

```markdown
{{< animation riemannsums "Left and right Riemann sums for x squared with 4 to 64 rectangles" >}}
```

The first argument is the file name without `-light.mp4`. The second is alt text for screen readers that says what the animation shows.

## Guidelines

- Put the animation right after the rule or definition it illustrates, with a sentence in front saying what the student should look for.
- Keep animations short (under about 30 seconds), silent, and about one idea.
- Use the same notation and colours as the text. If the text mentions the colours, `ACCENT` is "red-brown" and `BLUE` is "blue".
- Keep the text large enough to read on a phone.
