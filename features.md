# Features beyond standard Quarto

The project is a Quarto book with boxes for rules, definitions and examples, formula sheets, PDF problem booklets, slides, class tests and animations. Answer fields, coding exercises, runnable Python, interactive figures and AI feedback come from the extensions of the Erasmus+ project [Computational Thinking makes sense of Mathematics](https://github.com/Erasmus-CTM) (CTM). This file explains what has been added, and how to use it.

## Overview

| Part | What it does |
|---|---|
| `_extensions/ctm-assessment` and the other CTM extensions | Answer fields with automatic checking (math-exercise), coding exercises with tests (py-exercise), runnable Python (pyodide-interaktiv), interactive figures (JSXGraph), STACK questions (ctm-stack) and AI feedback (ctm-libs). Turned on with `ctm-assessment` under `filters:` in `_quarto.yml`. |
| `filters/callouts.lua` + `style/styles.css` | Boxes for rules (`.callout-rule`), definitions (`.callout-definition`) and examples (`.callout-example`, collapsed at the start), with a label before the title. `.callout-solution` gives a collapsed "Solution" box inside examples. Runnable ```` ```{pyodide-python} ```` cells are put in a collapsed box, "Run the code in Python". |
| `_extensions/cambiotraining/callout-exercise` | Exercises (`.callout-exercise`) with hints (`.callout-hint`) and answers (`.callout-answer`). Set up with `exercises: number: false` and `exercises: collapse: true`. |
| Formula sheets (`style/styles.css`, `style/formula-sheet.html`) | `.formula-sheet` with `.formula` cells in a grid, and `.formula-note` for notes. Wide formulas get two columns or the whole row. |
| Theme (`style/theme.scss`, `style/theme-dark.scss`, `style/classic.css`) | Light and dark mode with a toggle in the navbar, and the classic style with the same fonts and accent colour as the booklets. |
| `style/mathjax.html` | MathJax only typesets the formulas near the screen, so long chapters stay fast on mobile. |
| `booklets/` | A separate Quarto project with one problem booklet per chapter (PDF via Typst), in A4 and A5. |
| `slides/` | Reveal.js slides generated automatically from a subsection. |
| `class-tests/` | Class tests with answers and marking guide, written in Typst. Not published. |
| `tests-and-exams.qmd`, `exams/` | Appendix with tests and past exams for practice. |
| `animations/`, `filters/animation.lua` | Manim animations in light and dark mode, with the shortcode `{{< animation >}}`. |
| `interactives/*.html` | Standalone interactive figures embedded with `<iframe class="interactive">`. `style/iframe-height.html` makes the frame as tall as its content. |
| `feedback.yml` | The instructions for the AI feedback. |
| `.github/workflows/deploy.yml` | Builds booklets, slides and book on every push to `main`, and publishes on GitHub Pages. |
| `materials/_chapters.yml` | The chapter list, outside `_quarto.yml` so it is easy to edit. |

## Build locally

```bash
python3 build.py setup       # once: makes .venv and installs requirements.txt
python3 build.py booklets    # A4 and A5
python3 build.py slides 1.1.1
python3 build.py preview
```

`build.py` works the same on Windows, macOS and Linux, in any terminal (bash is not needed; `bash` on the code blocks only gives colours). On Windows write `py` or `python` instead of `python3`) and uses the packages in `.venv` without activating it. `python3 build.py all` does what the deploy does: booklets, slides and book. The chapters are run through Jupyter when the book is built (for ```` ```{python} ```` cells with figures), so `requirements.txt` must be installed.

All scripts in the project are written in Python, not bash, so that they run on every system. Files are read and written as UTF-8, and `.gitattributes` gives all files LF line endings.

## Answer fields (math-exercise)

````markdown
::: {.callout-exercise}
## Find the growth factor

```{math-exercise}
#| label: find-growth-factor
#| field-labels: a, b
#| context-text: Typical mistakes are 0.12 instead of 1.12, and writing 3 % as 0.3.
Find the growth factor.

a) An increase of $12\ \%$: _[1.12]
b) A decrease of $3\ \%$: _[0.97]
```

::: {.callout-answer}
a) $1.12$
b) $0.97$
:::
:::
````

- `_[answer]` becomes an answer field. `__[…]` gives a wider field, `vec[a,b]` a vector and `mat[a,b;c,d]` a matrix. All the fields in a block are checked together with **Check**.
- The answer is a SymPy expression: `2**8` or `2^8`, `sqrt(2)`, `pi`, `E`, `ln(x)`. Letters must be listed in `#| vars: x, y`.
- Equivalent answers are accepted (`mode: equivalent`). Other choices:
  - `#| form: expanded`, `factored`, `single_fraction` or `lowest_terms` requires a particular form, and the student is told when the answer is right but in the wrong form.
  - `#| mode: exact` requires exactly the same form as the answer.
  - `#| mode: numeric` with `#| tolerance: 0.5`, `#| tolerance: 5%`, `#| decplaces: 2` or `#| sigfigs: 3` for rounded answers.
  - `#| mode: set` for "find all the solutions" (comma-separated list).
  - `#| mode: string_ci` for words.
  - `#| reject: (x+1)**2` rejects one particular expression, for example the exercise copied back.
- **Decimal point only:** The answer field accepts only a decimal point (`1.12`). With a decimal comma (`1,12`) the input cannot be parsed. Books in languages that use a decimal comma should tell students this before the exercises.
- **No custom wrong-answer messages or multiple choice.** Typical mistakes go in `#| context-text:`, which is passed to the AI feedback. Questions with only a few possible answers are rewritten so the answer is a number.
- More options (exercise variants, custom Python checks, JSXGraph as the answer, partial credit): see [the math-exercise reference](https://github.com/Erasmus-CTM/math-exercise/blob/main/docs/reference.md).

## Coding exercises (py-exercise)

````markdown
```{py-exercise}
#| label: new-price
#| task: Complete new_price(price, p) so that it returns the price after a change of p per cent.
def new_price(price, p):
    growth_factor = ______
    return price * growth_factor

## TESTS ##
assert abs(new_price(400, 15) - 460) < 1e-9, "An increase of 15 % on 400 should give 460."
```
````

The code above `## TESTS ##` is shown in the editor. The tests below are run when the student presses **Check**, and the message of a failing `assert` is shown to the student. `task` tells the AI feedback what the exercise is about. See [the py-exercise documentation](https://github.com/Erasmus-CTM/py-exercise/blob/main/docs/authoring.md).

## Runnable Python (pyodide-interaktiv)

````markdown
```{pyodide-python}
amount = 1000
for year in range(1, 4):
    amount = amount * 1.1
print(round(amount))
```
````

The student can change and run the code in the browser, with nothing to install. The cell is put in a collapsed box, "Run the code in Python" (`filters/callouts.lua`). With `#| open: true` as the first line it is shown open (the line is removed), for example in the solution to an example. Packages are listed under `pyodide: packages:` in `_quarto.yml`; imported packages are also loaded when needed. See [the pyodide-interaktiv documentation](https://github.com/Erasmus-CTM/pyodide-interaktiv/blob/feature/shared-feedback-integration/docs/authoring.md).

In the booklets ```` ```{pyodide-python} ```` becomes plain Python code, and on the slides a cell that is run when the slides are built.

## Interactive figures (JSXGraph)

````markdown
```{.jsxgraph width="600" height="360" style="max-width:100%"}
var board = JXG.JSXGraph.initBoard(BOARDID, {
  boundingbox: [-1.5, 3200, 21, -350], axis: true,
  showNavigation: false, showCopyright: false
});
var v = board.create('slider', [[2, 2900], [10, 2900], [0.8, 1.05, 1.2]], {name: 'v'});
board.create('functiongraph', [x => 1000 * Math.pow(v.Value(), x), 0, 20]);
```
````

The figure is drawn in the browser, also on the slides. It can be linked to an answer field, so the AI feedback sees the figure (`#| context: jsxgraph:<assessment_id>`). See [the JSXGraph examples in CTM](https://github.com/Erasmus-CTM/ctm-assessment/blob/main/examples/_jsxgraph-triangle.qmd) and [the JSXGraph documentation](https://jsxgraph.org/docs/).

## STACK questions (ctm-stack)

STACK questions exported from Moodle (XML) can be used directly:

````markdown
```{.stack-question}
#| label: expand
#| file: question.xml
#| question: Expand the brackets
```
````

The answer is checked in the browser by Maxima. Building requires Node 22 or 24, Python 3.12 and the STACK runtime, which is staged once:

```bash
python _extensions/ctm-stack/stage-native.py --download --output _ctm-stack-native
```

Also turn on the STACK steps in `.github/workflows/deploy.yml`. See [the ctm-stack documentation](https://github.com/Erasmus-CTM/ctm-stack#readme).

## Reveals: hints, solutions and "go deeper"

CTM has its own collapsible blocks that can be used in the theory, in addition to the boxes above:

```markdown
::: {.reading-step title="Go deeper: why are the growth factors multiplied?"}
The elaboration.
:::

::: {.details title="Table of growth factors"}
Something that stays collapsed until the student opens it.
:::
```

A page with `.reading-step` gets a toggle at the top that collapses or opens all the elaborations.

## AI feedback

All answer fields and coding exercises get the **Feedback** button. It builds a message with the exercise, the student's answer, the text right before the exercise, `context-text` and the instructions in `feedback.yml`.

- **Copy mode (default, `ai-feedback: mode: copy` in `_quarto.yml`):** The student copies the message and pastes it into an AI chat they already use. No account, key or server is needed, and nothing is sent from the book.
- **Directly to an AI service:** The answer is shown on the page. The service must have an OpenAI-compatible API that allows calls from the browser (CORS). The address and model can be set in `_quarto.yml`; the key is entered by the user in the settings (⚙) and stored in the browser:

  ```yaml
  ai-feedback:
    mode: copy
    base-url: https://school-service.example/v1
    model: model-name
  ```

  Never put an API key in the project: Quarto metadata is published, and CTM stops the build if it finds one.

`feedback.yml` has the policies `coach` (default: one question, then an explanation, then the first step) and `assessment` (for explanation exercises). An exercise chooses another policy with `#| feedback-policy: assessment`. See [the ctm-libs documentation](https://github.com/Erasmus-CTM/ctm-libs/blob/main/docs/authoring.md).

The feedback is a help for the student, not an assessment. It runs in the browser and is not secured against cheating.

## Problem booklets (`booklets/`)

`booklets/` is a separate, small Quarto project (its own `_quarto.yml`), so the booklets do not mix with the book's setup. Each booklet has `chapter: <number>` in the front matter, problems in `::: {.problem}` and the answer in a nested `::: {.answer}`.

The filter `booklets/template/booklet.lua`:

- numbers the problems as chapter.running number,
- collects the answers at the back under the same subsection headings,
- takes the formula sheet from the chapter's `## Summary` in the book (`../materials/<same file name>`),
- takes the worked examples under each subsection heading (without hints, with solutions, without examples with code),
- fixes decimal commas (`6{,}0`) in Typst, for books that use them.

With `code-examples: true` in the front matter the examples with code are included too. With `formula-booklet: true` the booklet becomes a formula booklet for the whole subject.

The look is in `booklets/template/typst-template.typ` (plain Typst, commented): text in CMU Concrete, maths in Euler Math and code in CMU Typewriter (all in `booklets/template/fonts/`, OFL), black ink and one red-brown accent colour. The formula sheet is set in three columns, the problems in two and the answers in three.

Build with `quarto render booklets` (A4) and `quarto render booklets --profile a5` (A5 booklet for printing on A4 sheets). The PDFs end up in `booklets/_output/`. Each chapter links to its booklet right after the introduction.

## Slides (`slides/`)

`python build.py slides 1.1.1` (or `python slides/make_slides.py 1.1.1` and `quarto render slides`) reads the subsection from `materials/` and writes `slides/1-1-1.qmd`, and `quarto render slides` builds them into `slides/_output/`. Slides are never written by hand: correct the book, and generate them again.

- Structure: title, learning goals (with the suggested timing as speaker notes), introduction, theory, rules and definitions with labels, one slide per example with hint and solution as steps, common mistakes, "Your turn" with a QR code to the subsection and the problem numbers in the booklet, and the formula sheet.
- The subject name and the address of the book (for the QR code) are taken from `book: title` and `book: site-url` in `_quarto.yml`.
- In the presentation: arrow keys move, F gives full screen, O overview, S speaker view with notes, C draws on the slide and B gives a blank board. `?print-pdf` in the address gives a printable PDF.
- The subsection in the book can link to the slides: `[{{< fa chalkboard-user >}} Slides for 1.1.1](../slides/_output/1-1-1.html){.slides-link target="_blank"}`.

## Class tests (`class-tests/`)

Class tests are written in Typst with the template `class-tests/template.typ` and built with `python class-tests/build.py`. The same file gives the test and the answer key with marking guide. The folder is not published. See `class-tests/README.md`.

## Animations (`animations/`)

See `animations/README.md`.

## Interactive figures (`interactives/`)

Standalone HTML pages are embedded like this:

```markdown
<iframe src="../interactives/figure.html" title="What the figure shows" loading="lazy" class="interactive"></iframe>
```

`style/iframe-height.html` sets the height of each `iframe.interactive` to the height of its content. CTM also has its own form: `::: {.embed src="../interactives/figure.html" title="What the figure shows" height="920px"}` and `:::`.

## Updating the CTM extensions

```bash
quarto add https://erasmus-ctm.github.io/ctm-assessment/ctm-assessment.zip
```

The package contains all the CTM extensions in versions tested together, and installs `ctm-assessment`, `ctm-libs`, `ctm-checkers`, `jsxgraph`, `math-exercise`, `ctm-stack`, `py-exercise` and `pyodide-interaktiv`. The address gives the latest version from CTM. `_extensions/ctm-assessment/resolved-repos.json` shows which versions are installed.

callout-exercise is the only extension that may be changed directly (`_extensions/cambiotraining/callout-exercise/callout_exercise.lua`, e.g. to translate the titles Exercise/Hint/Answer). Such changes must be made again if that extension is updated.

## Known limitations

- The answer fields do not accept a decimal comma (see above).
- No multiple choice and no custom messages for particular wrong answers in the answer fields.
- Answer fields, coding exercises and runnable Python need internet access (Pyodide and the libraries are loaded from jsDelivr). CTM has a separate setup for offline use in exams; see [the CTM documentation](https://github.com/Erasmus-CTM/ctm-assessment/blob/main/docs/exam-site-zip.md).
- The checking runs in the student's browser and is not secured against cheating.
