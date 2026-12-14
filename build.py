"""One set of build commands that works the same on Windows, macOS and Linux.

    python build.py setup              make .venv and install requirements.txt
    python build.py booklets           problem booklets (A4 and A5)
    python build.py slides [1.1.1 ..]  make and render slides (default: 1.1.1)
    python build.py render             build the book into _site/
    python build.py preview            live preview of the book
    python build.py all [1.1.1 ..]     booklets, slides and book (what the deploy does)

(On Windows, write `py build.py` or `python build.py`; on macOS and Linux `python3 build.py`.)
Quarto and Python 3.12 or newer must be installed. The Python packages are taken from .venv.
"""
import os
import shutil
import subprocess
import sys
import venv
from pathlib import Path

ROOT = Path(__file__).resolve().parent
VENV = ROOT / ".venv"


def venv_python():
    for sub in ("Scripts/python.exe", "bin/python"):  # Windows, macOS/Linux
        p = VENV / sub
        if p.exists():
            return str(p)
    return None


def env():
    e = dict(os.environ)
    py = venv_python()
    if py:
        e["QUARTO_PYTHON"] = py  # Quarto runs Jupyter cells with the packages in .venv
    e["PYTHONUTF8"] = "1"
    return e


def run(cmd):
    print("\n$", " ".join(cmd), flush=True)
    subprocess.run(cmd, cwd=ROOT, env=env(), check=True)


def quarto(*args):
    exe = shutil.which("quarto")
    if not exe:
        sys.exit("Could not find quarto. Install it from https://quarto.org/docs/get-started/")
    run([exe, *args])


def setup():
    if sys.version_info < (3, 12):
        sys.exit(f"Python 3.12 or newer is needed (this is {sys.version.split()[0]}). "
                 "Install it from https://www.python.org/downloads/ and run this again with it.")
    if not venv_python():
        print("Making .venv ...")
        venv.create(VENV, with_pip=True)
    run([venv_python(), "-m", "pip", "install", "-r", "requirements.txt"])


def booklets():
    quarto("render", "booklets")
    quarto("render", "booklets", "--profile", "a5")


def slides(sections):
    py = venv_python() or sys.executable
    run([py, "slides/make_slides.py", *(sections or ["1.1.1"])])
    quarto("render", "slides")


def main(argv):
    cmd, rest = (argv[0] if argv else ""), argv[1:]
    if cmd != "setup" and cmd in {"booklets", "slides", "render", "preview", "all"} and not venv_python():
        print("Note: .venv not found. Run `python build.py setup` first if the build needs Python packages.")
    if cmd == "setup":
        setup()
    elif cmd == "booklets":
        booklets()
    elif cmd == "slides":
        slides(rest)
    elif cmd == "render":
        quarto("render")
    elif cmd == "preview":
        quarto("preview")
    elif cmd == "all":
        booklets()
        slides(rest)
        quarto("render")
    else:
        print(__doc__)
        return 0 if not cmd else 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
