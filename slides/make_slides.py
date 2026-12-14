"""Makes slides (Reveal.js) for sections of the book.

Usage: python slides/make_slides.py 1.1.1 [2.3.2 ...]

The script reads the section from materials/<chapter>.qmd and writes slides/<1-1-1>.qmd.
Slides are never written by hand: fix the book, and make the slides again. Python cells stay
runnable, so Quarto runs them when the slides are built (quarto render slides).

Structure: title and learning goals, introduction, theory (rules and definitions get their
own slides), one slide per example with hint and solution as steps (fragments), common
mistakes, "Your turn" with a QR code to the section and the problem numbers in the booklet,
and the formula sheet. The suggested timing becomes speaker notes.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# The #### headings in a section that the script recognises (see AGENTS.md).
LEARNING_GOALS = "Learning goals"
EXERCISES = "Exercises"
SUMMARY = "Summary"


def _from_quarto(key):
    """The first value of `key:` in _quarto.yml (book: title and site-url)."""
    m = re.search(rf"^\s+{key}:\s*\"?([^\"\n#]+?)\"?\s*(#.*)?$", (ROOT / "_quarto.yml").read_text(encoding="utf-8"), re.M)
    return m.group(1).strip() if m else ""


# The subject name and the address of the book come from _quarto.yml (book: title and site-url).
SUBJECT = _from_quarto("title")
BOOK_URL = _from_quarto("site-url").rstrip("/") + "/materials"

# Roughly how many lines of text fit on one slide (see height()).
MAX_HEIGHT = 9


# --- Reading Quarto markdown in blocks ----------------------------------------------------

def blocks(lines):
    """Splits lines into blocks: headings, fenced divs, code blocks, comments, display
    formulas ($$) and paragraphs. Each block is a list of lines."""
    out, i = [], 0
    while i < len(lines):
        line = lines[i]
        if not line.strip():
            i += 1
            continue
        if re.match(r"^:{3,}\s*\{", line):
            depth, j = 0, i
            while j < len(lines):
                if re.match(r"^:{3,}\s*\{", lines[j]) or re.match(r"^:{3,}\s*[\w-]+\s*$", lines[j]):
                    depth += 1
                elif re.match(r"^:{3,}\s*$", lines[j]):
                    depth -= 1
                    if depth == 0:
                        break
                j += 1
            out.append(lines[i:j + 1])
            i = j + 1
        elif line.startswith("```"):
            j = i + 1
            while j < len(lines) and not lines[j].startswith("```"):
                j += 1
            out.append(lines[i:j + 1])
            i = j + 1
        elif line.startswith("<!--"):
            j = i
            while j < len(lines) and "-->" not in lines[j]:
                j += 1
            out.append(lines[i:j + 1])
            i = j + 1
        elif line.startswith("$$"):
            j = i + 1
            while j < len(lines) and not lines[j].startswith("$$"):
                j += 1
            out.append(lines[i:j + 1])
            i = j + 1
        elif line.startswith("#"):
            out.append([line])
            i += 1
        else:
            j = i
            while j < len(lines) and lines[j].strip() and not lines[j].startswith(("$$", ":::", "```", "#")):
                j += 1
            out.append(lines[i:j])
            i = j
    return out


def css_class(block):
    m = re.match(r"^:{3,}\s*\{\.([\w-]+)", block[0])
    return m.group(1) if m else None


def inner(block):
    """The lines inside a fenced div, and the title (the first ## inside) separately."""
    body = block[1:-1]
    title = None
    while body and not body[0].strip():
        body = body[1:]
    if body and body[0].startswith("## "):
        title, body = body[0][3:].strip(), body[1:]
    return title, body


def text(blocks_):
    return "\n\n".join("\n".join(b) for b in blocks_)


def height(b):
    """A rough estimate of how many lines of text a block takes on a slide."""
    if b[0].startswith("$$"):
        rows = sum(l.count("\\\\") for l in b) + 1
        h = 1.4 + 1.0 * rows
        return h + (0.8 if any("frac" in l or "underbrace" in l for l in b) else 0)
    if b[0].startswith("```"):
        return 0.7 * len(b) + 0.5
    if b[0].startswith(":::"):
        return 1.6 + sum(height(x) for x in blocks(inner(b)[1]))
    lines = 0.0
    for l in b:
        visible = re.sub(r"\\[a-zA-Z]+|[{}$]", "", l)
        lines += max(1, -(-len(visible) // 75))
    return lines + 0.3


def heights(blocks_):
    return sum(height(b) for b in blocks_)


def continues(b):
    """Should the block stay on the same slide as the block before? That applies to display
    formulas and sentences that continue after a formula ("while", "which is …")."""
    return b[0].startswith("$$") or bool(re.match(r"^[a-z,]", b[0]))


# --- Finding the section in the book -------------------------------------------------------

def find_section(number):
    chapter = number.split(".")[0]
    file = next((ROOT / "materials").glob(f"{chapter}-*.qmd"))
    all_blocks = blocks(file.read_text(encoding="utf-8").splitlines())
    part = section = 0
    start = end = None
    title = None
    for i, b in enumerate(all_blocks):
        if b[0].startswith("## "):
            if start is not None:
                end = i
                break
            part, section = part + 1, 0
        elif b[0].startswith("### "):
            if start is not None:
                end = i
                break
            section += 1
            if f"{chapter}.{part}.{section}" == number:
                start, title = i + 1, b[0][4:].strip()
    if start is None:
        sys.exit(f"Could not find section {number} in {file.name}")
    return file, title, all_blocks[start:end]


def book_link(file, number):
    """Link to the section in the published book. The anchor is taken from the built book."""
    html = ROOT / "_site" / "materials" / (file.stem + ".html")
    anchor = ""
    if html.exists():
        m = re.search(rf'<section id="([^"]+)" class="level3[^"]*" data-number="{re.escape(number)}"', html.read_text(encoding="utf-8"))
        if m:
            anchor = "#" + m.group(1)
    return f"{BOOK_URL}/{file.stem}.html{anchor}"


def booklet_problems(file, number):
    """The first and last problem number in the booklet for the section, e.g. ('1.1', '1.20')."""
    booklet = ROOT / "booklets" / file.name
    if not booklet.exists():
        return None
    chapter, counter, first, last, active = number.split(".")[0], 0, None, None, False
    for line in booklet.read_text(encoding="utf-8").splitlines():
        if line.startswith("## "):
            active = line.startswith(f"## {number} ")
        elif line.startswith("::: {.problem}"):
            counter += 1
            if active:
                first = first or counter
                last = counter
    return (f"{chapter}.{first}", f"{chapter}.{last}") if first else None


# --- Building the slides --------------------------------------------------------------------

def slide(title, body, classes=""):
    attr = f" {{{classes}}}" if classes else ""
    return f"## {title}{attr}\n\n{body.strip()}\n"


def split_up(title, theory):
    """Paragraphs and formulas spread over one or more slides."""
    slides, group = [], []
    for b in theory:
        if group and heights(group) + height(b) > MAX_HEIGHT and not continues(b):
            slides.append(group)
            group = []
        group.append(b)
    if group:
        slides.append(group)
    return [slide(title, text(g)) for g in slides]


def example(block):
    title, body = inner(block)
    parts = blocks(body)
    problem = [b for b in parts if css_class(b) not in ("callout-hint", "callout-solution")]
    hint = next((inner(b)[1] for b in parts if css_class(b) == "callout-hint"), None)
    solution = next((inner(b)[1] for b in parts if css_class(b) == "callout-solution"), None)
    body_md = text(problem)
    hint_md = ("\n\n::: {.fragment}\n::: {.callout-tip title=\"Hint\"}\n" + "\n".join(hint).strip()
               + "\n:::\n:::") if hint else ""
    solution_md = "::: {.callout-solution}\n" + "\n".join(solution or []).strip() + "\n:::"
    h_problem = heights(problem)
    h_hint = heights(blocks(hint)) + 1.6 if hint else 0
    h_solution = heights(blocks(solution or [])) + 1.6
    if h_problem + h_hint + h_solution <= MAX_HEIGHT:
        return [slide(title, body_md + hint_md + "\n\n::: {.fragment}\n" + solution_md + "\n:::", ".example")]
    # The solution on the next slide. If the problem is short, it is repeated there.
    repeat = body_md + "\n\n" if h_problem + h_solution <= MAX_HEIGHT else ""
    return [
        slide(title, body_md + hint_md, ".example"),
        slide(title, repeat + solution_md, ".example"),
    ]


def make(number):
    file, title, parts = find_section(number)
    notes = None
    goals, slides, summary = [], [], []
    heading, theory, intro = None, [], []

    def flush_theory():
        nonlocal theory
        if theory:
            slides.extend(split_up(heading, theory))
            theory = []

    part_type = "intro"
    for b in parts:
        if b[0].startswith("<!--"):
            notes = "\n".join(l for l in b if not l.startswith(("<!--", "-->"))).strip()
            continue
        if b[0].startswith("#### "):
            flush_theory()
            name = b[0][5:].strip()
            part_type = {LEARNING_GOALS: "goals", EXERCISES: "exercises", SUMMARY: "summary"}.get(name, "theory")
            heading = name
            continue
        if part_type == "intro":
            intro.append(b)
        elif part_type == "goals":
            goals.append(b)
        elif part_type == "summary":
            summary.append(b)
        elif part_type == "theory":
            c = css_class(b)
            if c == "callout-example":
                flush_theory()
                slides.extend(example(b))
            elif c in ("callout-rule", "callout-definition"):
                # The label (Rule/Definition) goes in front of the slide title, and the box
                # becomes a coloured panel.
                flush_theory()
                t, body = inner(b)
                kind = c.split("-")[1]
                slides.append(slide(t or heading, f"::: {{.box-{kind}}}\n" + "\n".join(body).strip() + "\n:::", f".{kind}"))
            elif c == "callout-warning":
                flush_theory()
                t, body = inner(b)
                slides.append(slide(t or "Common mistakes", "\n".join(body), ".common-mistakes"))
            else:
                theory.append(b)
    flush_theory()

    link = book_link(file, number)
    booklet = booklet_problems(file, number)
    booklet_text = f"- In the problem booklet: problems {booklet[0]}–{booklet[1]}" if booklet else ""
    your_turn = f"""## Your turn {{.your-turn}}

:::: {{.columns}}
::: {{.column width="60%"}}
- In the book: the exercises in {number}, from level 1 to the challenges
{booklet_text}
- Check your answers as you go, and use hints and feedback when you get stuck.

[Open {number} in the book]({link}){{target="_blank"}}
:::
::: {{.column width="40%"}}
::: {{.qr data-url="{link}"}}
:::
:::
::::

::: {{.notes}}
Students work. Level 1 → level 2 → coding exercises → challenges for those who finish.
:::
"""
    full_title = f"{number} {title}"
    source = [f"""---
title: "{full_title}"
subtitle: "{SUBJECT} · chapter {number.split('.')[0]}"
footer: "[{full_title}]({link})"
---
""",
              slide(LEARNING_GOALS, text(goals) + ("\n\n::: {.notes}\n" + notes + "\n:::" if notes else "")),
              *split_up("Introduction", intro),
              *slides,
              your_turn,
              slide(SUMMARY, text(summary), ".summary")]
    name = number.replace(".", "-")
    out = ROOT / "slides" / f"{name}.qmd"
    # Runnable cells in the book (```{pyodide-python}, CTM) are run by Quarto on the slides.
    out_text = "\n".join(source).replace("```{pyodide-python}", "```{python}")
    out_text = re.sub(r"(```\{python\}\n)#\|\s*open:\s*true\s*\n", r"\1", out_text)
    # Reveal.js does not load the MathJax extension for \cancel automatically.
    with open(out, "w", encoding="utf-8", newline="\n") as f:
        f.write(out_text.replace("\\cancel{", "\\require{cancel}\\cancel{"))
    print("Wrote", out.relative_to(ROOT), f"({len(slides) + 4} slides)")


if __name__ == "__main__":
    for nr in sys.argv[1:] or ["1.1.1"]:
        make(nr)
