# Setting up a new book

This project was just created from the template [CTM-QuartoProject](https://github.com/andersnw/CTM-QuartoProject). This file takes you from the template to your own book. Follow it by hand as a checklist, or ask an AI coding assistant to do it (see below). **Delete this file when the setup is done.**

## For an AI assistant

`AGENTS.md` points here while this file exists. Do the setup before anything else:

1. Ask the questions in [Questions](#questions), a few at a time, in the user's language. Suggest a sensible default for each, and do not ask about what the user has already told you.
2. Make the changes listed under each answer. Show the user a short summary of what you changed.
3. Build and check the project (see [Build and check](#build-and-check)). Fix any errors.
4. Delete `SETUP.md`, and the line about it at the top of `AGENTS.md`.

Do not delete the example chapter during setup. It stays as the template for a subsection until the first real subsection is written and approved (see `AGENTS.md`).

## Questions

### 1. The subject

- What is the subject called, and for which level, school type and curriculum?
- Who is the author (person, team or school)?

Changes:

- `_quarto.yml`: `book: title`, `navbar: title` and `book: author`.
- `booklets/_quarto.yml` and `class-tests/template.typ`: `subject`.
- `index.md`: the title and the short description of the book.
- `AGENTS.md`: the first line (subject, level, curriculum) and the "Learning outcomes" line.

### 2. The curriculum goals and the plan

- What are the curriculum goals (competence aims) of the subject? The user can paste them, or give a link or a curriculum code.
- Is there a plan for the chapters already? If not, offer to suggest one: chapters, sections and subsections (one subsection ≈ one 90-minute lesson), each tied to the goals.

Changes:

- `syllabus.md`: fill in the goals (K1, K2, …) and the plan, with status ⬜ for each subsection. Mark anything uncertain with ⚠️. Keep the example chapter's table until the example chapter is removed.
- `materials/_chapters.yml`: the part name (`Part I: TODO`). Add the chapter files only when they are written.
- `index.md`: the overview of the chapters.

### 3. The language

- Which language will the book be written in?

The template is in English. For another language:

- `lang:` in `_quarto.yml`, `booklets/_quarto.yml` and `slides/_quarto.yml` (e.g. `nb`, `de`, `fr`). Quarto then translates its own labels (table of contents, search, "Chapter" and so on).
- Visible words that are fixed in the template. Translate them:
  - `style/styles.css` and `slides/slides.scss`: the box labels "Rule", "Definition", "Example".
  - `filters/callouts.lua`: "Solution" and "Run the code in Python".
  - `_extensions/cambiotraining/callout-exercise/callout_exercise.lua`: "Exercise", "Hint", "Answer".
  - `booklets/template/typst-template.typ`: "Problem booklet", "Chapter", "Appendix", "Formula sheet", "Example", "Solution", "Answers".
  - `class-tests/template.typ`: "Page … of …", "answer key" and the other fixed words.
  - `slides/make_slides.py`: the constants at the top, and the fixed slide texts ("Your turn", "Common mistakes", "In the problem booklet", …).
- Headings that scripts look for. Change them in the scripts and in the chapters together:
  - `#### Learning goals`, `#### Exercises`, `#### Summary`: `LEARNING_GOALS`, `EXERCISES` and `SUMMARY` in `slides/make_slides.py`.
  - `## Summary`: `SUMMARY_HEADING` in `booklets/template/booklet.lua`.
  - Update the headings in `AGENTS.md` to match.
- `AGENTS.md`: "Write in English" becomes the chosen language, and translate the whole file if the user wants.
- **Decimal comma.** If the language uses a decimal comma:
  - In `AGENTS.md`, write that decimals in maths are written `{,}`, e.g. `$2{,}5$`. The booklets handle this already (`fix_decimal_comma` in `booklet.lua`).
  - The answer fields (math-exercise) accept only a decimal point. Answers are still written `_[2.5]`. Each chapter must tell students to type a decimal point in the answer fields, in the text before the exercises.
- `feedback.yml`: the AI feedback answers in the language of the page, but adding "Answer in <language>." to each `step-prompt` makes it reliable.
- Translate the example chapter (`materials/1-percentages.qmd` and `booklets/1-percentages.qmd`) only if the user wants it as a model in their language. It is removed later anyway.

### 4. Notation

- What notation does the subject use (units, vectors, functions, special symbols, how to write intervals, …)?

Changes: the "Notation" line in `AGENTS.md`.

### 5. Publishing

- Where will the book be published? The default is GitHub Pages.

For GitHub Pages:

1. Create a GitHub repository and push the project (`gh repo create <name> --public --source . --push`, or by hand).
2. The workflow `.github/workflows/deploy.yml` builds the book on every push to `main` and pushes it to the branch `gh-pages`.
3. After the first run, turn on Pages: Settings → Pages → Deploy from a branch → `gh-pages`.
4. Set `site-url` in `_quarto.yml` to the address, e.g. `https://<user>.github.io/<repository>/`. The slides use it for the QR code.

Elsewhere: set `site-url` and remove or adapt `.github/workflows/deploy.yml`.

### 6. Which parts to keep

Ask which of these the user wants. Remove what they do not need:

- **Slides** (`slides/`): if not wanted, delete `slides/`, the "Build slides" step in `deploy.yml`, the `slides/_output/**` line in `_quarto.yml` and the "Slides" line in `AGENTS.md`.
- **Animations** (`animations/`, Manim): if not wanted, delete `animations/` and `filters/animation.lua`, the `shortcodes:` and `animations/*` lines in `_quarto.yml`, the animation lines in `.gitignore` and the "Animations" line in `AGENTS.md`.
- **Class tests** (`class-tests/`, Typst): if not wanted, delete `class-tests/` and the mention in `tests-and-exams.qmd`.
- **Tests and past exams** (`tests-and-exams.qmd`): if not wanted, delete it and remove it from `render:` and `appendices:` in `_quarto.yml`.
- **STACK questions**: if wanted, uncomment the STACK steps in `deploy.yml` (see `features.md`). They are off by default.
- **Problem booklets** (`booklets/`) are tied to the chapters and the formula sheets; keep them unless the user is sure.

### 7. AI feedback

- Should the Feedback button use copy mode (default: the student pastes a ready-made message into an AI chat they already use), or the school's own AI service?

For a school service: add `base-url` and `model` under `ai-feedback:` in `_quarto.yml` (see `features.md`). Never put an API key in the project.

Also ask if the feedback instructions in `feedback.yml` should be adjusted, e.g. stricter about not giving answers, or shorter.

### 8. Licence

- What licence should the book's content have (e.g. CC BY 4.0, CC BY-SA 4.0, all rights reserved)?

Changes: replace `LICENSE-template.txt` with a `LICENSE` for the book, keeping the template's MIT notice for the template files (as a section at the end, or by keeping `LICENSE-template.txt` next to it). Optionally add the licence to `index.md` or a footer.

### 9. Getting started on the content

- Which subsection should be written first?

Check the plan in `syllabus.md`, then write it following `AGENTS.md`, using 1.1.1 in the example chapter as the template.

## Build and check

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
source .venv/bin/activate
quarto render booklets
quarto render booklets --profile a5
python3 slides/make_slides.py 1.1.1 && quarto render slides
quarto preview
```

Check in the browser that the book opens, that an answer field says it is correct for a correct answer, and that the booklet PDF opens from the chapter link. Skip the slide lines if slides were removed.

## Checklist

- [ ] Subject, title and author (`_quarto.yml`, `booklets/_quarto.yml`, `class-tests/template.typ`, `index.md`, `AGENTS.md`)
- [ ] Curriculum goals and plan (`syllabus.md`, `materials/_chapters.yml`)
- [ ] Language, and decimal comma if needed
- [ ] Notation (`AGENTS.md`)
- [ ] Publishing and `site-url`
- [ ] Unused parts removed
- [ ] AI feedback mode
- [ ] Licence for the content
- [ ] Build checked
- [ ] `SETUP.md` deleted, and its line removed from `AGENTS.md`
