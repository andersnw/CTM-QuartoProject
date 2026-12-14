"""Renders a Manim scene in light and dark mode. Run from the project root:

    python animations/make.py animations/integration.py RiemannSums
    python animations/make.py animations/integration.py RiemannSums -ql   # quick draft

Produces <name>-{light,dark}.{mp4,png} next to the scene file, where <name> is the
scene name in lower case. The PNG is the last frame, used as the poster.

Manim is taken from $MANIM, otherwise from the project's .venv-manim, otherwise from PATH.
Works the same on Windows, macOS and Linux.
"""
import os
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent


def find_manim():
    if os.environ.get("MANIM"):
        return os.environ["MANIM"]
    for sub in ("Scripts/manim.exe", "bin/manim"):  # Windows, macOS/Linux
        candidate = ROOT / ".venv-manim" / sub
        if candidate.exists():
            return str(candidate)
    found = shutil.which("manim")
    if found:
        return found
    sys.exit("Could not find manim. Set up .venv-manim (see animations/README.md) or set MANIM.")


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 1
    file, scene = Path(argv[0]).resolve(), argv[1]
    quality = argv[2] if len(argv) > 2 else "-qh"
    manim = find_manim()
    if not shutil.which("ffmpeg"):
        sys.exit("Could not find ffmpeg (needed for the poster images). See animations/README.md.")

    name = scene.lower()
    folder = file.parent
    env = dict(os.environ)
    env["PYTHONPATH"] = str(HERE) + (os.pathsep + env["PYTHONPATH"] if env.get("PYTHONPATH") else "")

    for theme in ("light", "dark"):
        # A separate media folder per scene, so several scenes can be rendered at the same time.
        subprocess.run(
            [manim, quality, "--progress_bar", "none", "--media_dir", f"_media/{name}",
             "-o", f"{name}-{theme}", file.name, scene],
            cwd=folder, env={**env, "THEME": theme}, check=True)
        videos = [p for p in (folder / "_media" / name / "videos").rglob(f"{name}-{theme}.mp4")
                  if p.stat().st_mtime >= file.stat().st_mtime]
        if not videos:
            sys.exit(f"Manim did not produce {name}-{theme}.mp4")
        newest = max(videos, key=lambda p: p.stat().st_mtime)
        mp4 = folder / f"{name}-{theme}.mp4"
        shutil.copyfile(newest, mp4)
        subprocess.run(
            ["ffmpeg", "-loglevel", "error", "-y", "-sseof", "-0.1", "-i", str(mp4),
             "-frames:v", "1", "-update", "1", str(folder / f"{name}-{theme}.png")],
            check=True)
    for p in sorted(folder.glob(f"{name}-*")):
        print(p.relative_to(ROOT), f"{p.stat().st_size} bytes")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
