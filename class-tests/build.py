"""Builds tests and answer keys into _output/.

    python build.py                        all the tests in the folder
    python build.py 2026-11-topic          one test (without .typ)
    python build.py --watch 2026-11-topic  rebuilds every time the file is saved

Uses typst if it is installed, otherwise the typst that comes with Quarto.
Works the same on Windows, macOS and Linux.
"""
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent


def typst_command():
    if shutil.which("typst"):
        return ["typst"]
    quarto = shutil.which("quarto")
    if quarto:
        return [quarto, "typst"]
    sys.exit("Could not find typst or quarto.")


def main(argv):
    typst = typst_command()
    out = HERE / "_output"
    out.mkdir(exist_ok=True)

    if argv[:1] == ["--watch"]:
        if len(argv) < 2:
            sys.exit("Give the name of the test, for example: python build.py --watch 2026-11-topic")
        name = argv[1]
        return subprocess.call(typst + ["watch", f"{name}.typ", f"_output/{name}.pdf"], cwd=HERE)

    if argv:
        files = [HERE / f"{argv[0]}.typ"]
    else:
        files = sorted(p for p in HERE.glob("*.typ") if p.name != "template.typ")

    for file in files:
        name = file.stem
        subprocess.run(typst + ["compile", file.name, f"_output/{name}.pdf"], cwd=HERE, check=True)
        subprocess.run(typst + ["compile", "--input", "answers=yes", file.name,
                                f"_output/{name}-answers.pdf"], cwd=HERE, check=True)
        print(f"Made _output/{name}.pdf and _output/{name}-answers.pdf")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
