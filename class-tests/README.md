# Class tests

Working folder for class tests. The folder is in git, but **is not published**: the book only builds `index.md`, `materials/*.qmd` and the appendices in `_quarto.yml`, and the website only gets `_site/`. The PDFs go to `_output/`, which is not committed.

The tests are written directly in [Typst](https://typst.app/docs/), independent of the Quarto book. The style comes from the package [clean-math-paper](https://typst.app/universe/package/clean-math-paper) (MIT).

## Building

```bash
python build.py                     # all the tests
python build.py 2026-11-topic       # one test → _output/2026-11-topic.pdf and -answers.pdf
python build.py --watch 2026-11-topic # rebuilds every time you save (answer key: see below)
```

Run the commands from `class-tests/` (on macOS and Linux, `python3`). The script uses `typst` if it is installed, otherwise the Typst that comes with Quarto (`quarto typst`). The first time, the package clean-math-paper is downloaded from Typst Universe. After that it is stored locally.

The answer key is the same file, built with `--input answers=yes`:

```bash
quarto typst compile --input answers=yes 2026-11-topic.typ _output/2026-11-topic-answers.pdf
quarto typst watch   --input answers=yes 2026-11-topic.typ _output/2026-11-topic-answers.pdf
```

In VS Code, the extension **Tinymist** gives a live preview while you write.

## Files

| File | Contents |
|---|---|
| `template.typ` | The shared template: `test`, `problem`, `part` and `marking`. Richly commented. |
| `YYYY-MM-topic.typ` | One file per test. |
| `build.py` | Builds the test and the answer key. |

## A new test

Create a new file `YYYY-MM-topic.typ` and start like this:

```typst
#import "template.typ": *

#show: test.with(
  title: "Differentiation",
  date: "December 2026",
  time: "90 minutes",
  aids: "None.",
)

#problem("Rules of differentiation")[
  Differentiate the functions.

  #part(2, answer: [$f'(x) = 6x^2 - 2$
    #marking[1 p: ...][1 p: ...]
  ])[$f(x) = 2x^3 - 2x$]
]
```

- The points for each problem and for the whole test are computed from `#part(points, ...)`.
- `answer:` and `#marking[...]` are shown only in the answer key. The answer key also gets a points table at the end.
- `space: 4cm` in `#part` leaves empty room for the answer below the part in the test.
- The subject name is set with `subject:` in `#show: test.with(...)`, or once as the default in `template.typ`.

## Typst tips

- Mathematics: `$x^2$` in the text, `$ x^2 $` (with spaces) on its own line. Fraction: `a/b` or `(x + 1)/(x - 1)`. Exponent with several characters: `e^(2x)`. Root: `sqrt(e)`. `lg`, `ln`, `dot`, `<==>` and `plus.minus` are built in.
- Functions are called with `#name(arguments)[content]`. `#let` makes your own variables and functions (see `template.typ`).
- Documentation: <https://typst.app/docs/>, and packages at <https://typst.app/universe/>.

## Tests

| File | Topic | Sections in the book | Time | Points |
|---|---|---|---|---|
