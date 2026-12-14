**If `SETUP.md` exists, the project has not been set up yet.** In your first reply, whatever the user writes, tell them this and offer to start the setup in `SETUP.md`; then follow `SETUP.md` before any other work. (Exception: when working on the template repository CTM-QuartoProject itself, where `SETUP.md` belongs.)

This book is a textbook in TODO: subject (TODO: level and curriculum). The curriculum decides the content (see syllabus.md).

When you write:

- Write in English.
- Explain intuitively before formal definitions, preferably with something the student can see or do.
- Use Quarto Markdown.
- Use MathJax for mathematical expressions. Decimals are written with a point, e.g. `$2.5$`, and answers in the answer fields (math-exercise) likewise, `_[2.5]`.
- Make examples in Python.
- Notation: TODO: the subject's notation (units, formulas, vectors, …).
- Structure:
  - Chapter (`#`, one `.qmd` file): a short introduction, `#### Learning goals` for the whole chapter, sections, `## Exercises` (mixed exercises from the whole chapter) and `## Summary`.
  - Section (`##`, e.g. 1.1): one topic. Starts with a short paragraph about what the section covers, and is divided into subsections.
  - Subsection (`###`, e.g. 1.1.1): about what can be covered in one 90-minute lesson. The time is only a guide to the scope; the number belongs to the book, not to a particular lesson.
- **The template for a subsection** is for now the example 1.1.1 Percentages and growth factors in [materials/1-percentages.qmd](materials/1-percentages.qmd). When the first subsection of the subject has been written and approved, it becomes the template, and the example chapter is removed. A subsection follows the flow of a lesson: a little theory, then examples, then the students work, and the hardest exercises come at the very end. It contains, in this order:
  - An HTML comment with suggested timing (not visible to students).
  - A concrete, intuitive introduction before anything formal.
  - `#### Learning goals` ("After this subsection you should be able to").
  - Theory: 2–4 `####` headings, each with a rule/definition followed by examples. Justify rules before collecting them in a `.callout-rule`. Definitions go in `.callout-definition`, common mistakes in `.callout-warning`, other notes in `.callout-note`. The title is written as the first line without "Rule:"/"Definition:" in front (the label is added automatically), e.g. `## Growth factor`.
  - Examples: 1–3 `.callout-example` right after each rule or definition (not collected at the end), from simple to composite, preferably one with Python (```` ```{pyodide-python} ````, with `#| open: true` as the first line when the cell is in a solution). The title (first line, `## ...`) should say what the example is about, since examples are collapsed at the start. Inside the example: the problem text, then `.callout-hint` and `.callout-solution` (both collapsed).
  - At the end of the theory: common mistakes in `.callout-warning`.
  - `#### Exercises`, with `#####` headings `{.unnumbered .unlisted}` in this order: Level 1 (direct use), Level 2 (composite exercises, applications, "find the mistake"), Coding exercises and Challenges (justifications, proofs, problem solving).
  - `#### Summary`: a formula sheet with the most important formulas of the subsection (see the markup below), and 1–2 short notes on what is easy to forget.
- The chapter's `## Summary` is a combined formula sheet for the whole chapter, with a `####` heading per topic. Formula sheets are written like this:

  ```markdown
  :::: {.formula-sheet}

  ::: {.formula}
  Growth factor for an increase

  $$
  1 + \frac{p}{100}
  $$
  :::

  ::::

  ::: {.formula-note}
  - For several changes, multiply the growth factors.
  :::
  ```
- Answer fields (CTM math-exercise): Parts with a unique answer (calculate, simplify, find x, …) get a ```` ```{math-exercise} ```` block in the exercise, with the exercise text in the block and one answer field `_[answer]` per part, each on its own line (`a) $12$ out of $48$? _[25] %`). Give the block a unique `#| label:`, and `#| field-labels: a, b, c` when there are several fields. Answers are written as SymPy expressions (`2**8`, `b**4/a**3`, `sqrt(2)`, `2.5e-7`). Equivalent answers are accepted; use `#| form: factored`/`expanded`/`lowest_terms` or `#| mode: exact` when a particular form is required, `#| mode: numeric` with `tolerance` or `decplaces` for rounded answers, and `#| vars: x` for letters. Typical wrong answers and what they mean go in `#| context-text:`, which is passed to the AI feedback. See features.md.
- Interactive figures: Where dragging or exploring a graph gives better understanding, use a JSXGraph figure (```` ```{.jsxgraph} ````, see features.md), preferably right after the rule it illustrates, with a sentence before it about what the student should look for. A figure can also be linked to an answer field (`jsxgraph:<id>` in `#| context:`).
- AI feedback (CTM ai-feedback): All answer fields and coding exercises get the "Feedback" button automatically. It uses the exercise text, the student's answer, the text right before the exercise and the instructions in `feedback.yml`. So write the theory and method before the exercises, and typical mistakes in `#| context-text:`. What applies to the feedback in the whole book goes in the instructions in `feedback.yml`.
- Numbering in the book: Examples and exercises in the book are not numbered. They get descriptive titles, and exercises have the title as the first line inside the callout, e.g. `## Find the mistake`. Avoid maths in exercise titles.
- Problem booklets: Each chapter has its own problem booklet in `booklets/` with the same file name as the chapter (e.g. `booklets/1-percentages.qmd`). The booklet is made for printing and working without a computer, and has its own problems, independent of the exercises in the book.
  - The front matter has `chapter: <number>`. The problems are numbered automatically as chapter.running number (1.1, 1.2, …) through the whole booklet.
  - The problems are grouped under `##` headings with the number and title of the subsection in the book, e.g. `## 1.1.1 Percentages and growth factors`.
  - Each problem is written as `::: {.problem}` with the answer in a nested `::: {.answer}`. The answers are collected automatically at the back, under the same subsection headings.
  - 15–20 problems per subsection, from easy to hard, with simple coding problems ("What is the output?") where suitable. No hints; the booklet must work on paper.
  - The PDF has two columns, and each problem is kept together in one column. Fractions are shown large (like `\dfrac`), so write fractions in exponents with a slash, e.g. `x^{2/3}`.
  - The formula sheet from the chapter's `## Summary` and the examples (`.callout-example`) from each subsection in the book are inserted into the booklet automatically: the formula sheet first, and the examples with solutions under each subsection heading. Examples with code are left out. Do not write them into the booklet by hand.
  - Build with `python build.py booklets` (or `quarto render booklets`) before building the book. The PDFs end up in `booklets/_output/` and are copied into the website (`resources` in `_quarto.yml`).
  - Each chapter has a link to its booklet right after the introduction: `[{{< fa file-pdf >}} Download the problem booklet for chapter N (PDF)](../booklets/_output/<file name>.pdf){.booklet-link}`.
- Exercises. All exercises are in the qmd chapters (no notebooks).
  - Questions with only a few possible answers (yes/no, "increases or decreases?") are rewritten so the answer is a number or expression ("By what percentage does the price decrease?"), or get `#| mode: string_ci` with the word as the answer. math-exercise has no multiple choice.
  - "What is the output?" gets an answer field (math-exercise) for a number in the output (preferably the last: "Write the last number in the output: _[1331]"), so the student can check themselves before running the code cell.
  - Explanation exercises ("explain why …") have no answer field. Write a complete model answer in `.callout-answer`. If the exercise has a calculation step, that can get an answer field (like `(1+r)(1-r)` in the example chapter).
  - Theoretical exercises are written as `.callout-exercise` with the answer in `.callout-answer`, and hints in `.callout-hint` where needed. Hints and answers are collapsed, and the student can open them. Always write a complete answer.
  - Parts are written as a), b), c), each on its own line (mobile friendly), with the answer fields in the same math-exercise block.
  - Coding exercises are of two kinds. Exercises meant to be solved by hand ("What is the output?", "Change the code so that ...") show the code as a plain ```` ```python ```` block (not run), with an answer field and the answer in `.callout-answer`; after the exercise a runnable ```` ```{pyodide-python} ```` cell with the same code can be added. Exercises where the student writes code use ```` ```{py-exercise} ```` with starter code, `## TESTS ##` and `assert` lines with helpful messages, and `#| task:` saying what the student should do.
  - Use simple Python (functions, loops, lists, print) in the coding exercises. NumPy/Matplotlib can be used in examples and figures.
  - All Python code and all output in answers must have been run and checked.
- The setup: The filters and styles are in `filters/` and `style/`, the booklet template in `booklets/template/`, and the CTM extensions in `_extensions/`. CTM is updated with `quarto add https://erasmus-ctm.github.io/ctm-assessment/ctm-assessment.zip` (see features.md). Do not change files in `_extensions/` directly, except callout-exercise (see features.md).
- Animations: Short Manim animations (no sound, under about 30 s) where a concept is a movement or a limiting process. The scenes, the style and the build script are in `animations/`, and the shortcode `{{< animation name "alt text" >}}` in `filters/animation.lua` (see `animations/README.md`). Put the animation right after the rule or definition it illustrates, with a sentence before it about what the student should look for.
- Slides: Generated from the subsections with `python build.py slides 1.1.1` (works on Windows, macOS and Linux; all scripts in the project are Python, never bash) and never written by hand. Correct the book and generate them again.
- Mobile: Many students read on their phones. Keep code lines short (under about 45 characters), avoid wide tables, and write long formula collections with one formula per line.
- Syllabus: [syllabus.md](syllabus.md) decides what the book should cover. It shows each planned subsection with content, curriculum goals and status. Before writing a new subsection: check the plan there, and update the status (✅/📝/⬜) when it is written. Items marked ⚠️ must be clarified with the user first.
  - Do not copy text, examples or exercises from other textbooks or learning resources.
  - Do not use GeoGebra. Exploration and calculations are done by hand and with Python.
- Source material: [sources/](sources/README.md) holds material the book builds on (curriculum, past exams, teaching notes, textbooks). It is never committed or published. Read the relevant material before planning or writing. The curriculum decides the content, past exams show the level and the kinds of problems to prepare for, and the user's own notes may be used freely. Textbooks are only for checking coverage and level: never copy from them.
- Working order: Build the book one subsection (or, when the user asks, one chapter) at a time, in the order of the plan in `syllabus.md`. When a subsection is written: build it, check it (rendering, answer fields, code), show the user what was made, and set its status to 📝. Wait for the user's approval before starting the next one, and set the status to ✅ when approved. Feedback on one subsection that applies to the whole book goes into these rules.
- Learning outcomes: the curriculum goals for TODO: subject (TODO: curriculum and code) are in [syllabus.md](syllabus.md).

See also [features.md](features.md) for the Quarto features set up beyond the standard setup, and the example chapter [materials/1-percentages.qmd](materials/1-percentages.qmd), which is the template for structure and notation until the subject has its own.
