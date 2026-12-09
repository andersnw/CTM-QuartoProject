# Setting up a new book

This project was just created from the template [CTM-QuartoProject](https://github.com/andersnw/CTM-QuartoProject). This file takes you from the template to your own book, in four phases:

1. **Questions**: the subject, logo, source material, lessons, language, publishing and more.
2. **Structure and first subsection**: the chapter plan is built, and the first subsection is written in full.
3. **Review**: the structure, the navigation and the first subsection are reviewed and improved until the first subsection is approved. It then becomes the template for the rest of the book.
4. **Building the book**: one subsection or chapter at a time, each approved before the next.

Follow it by hand as a checklist, or ask an AI coding assistant to do it: open the project, start a chat and write **"Run SETUP.md"** (in Claude Code you can also type `/setup-book`). The assistant does not start on its own; it waits for your first message. **This file is deleted at the end of phase 3.**

## For an AI assistant

`AGENTS.md` points here while this file exists. Work through the phases in order, and do not start a phase before the previous one is finished:

- Ask the questions a few at a time, in the user's language. Suggest a sensible default for each, and do not ask about what the user has already told you or what the source material answers.
- After each group of answers, make the changes listed, and give the user a short summary of what you changed.
- Keep the example chapter (`materials/1-percentages.qmd`) until phase 3 is finished. It is the template for a subsection until the user's first subsection is approved.

## Phase 1: Questions

### 1.1 The subject

- What is the subject called, and for which level, school type and curriculum?
- Who is the author (person, team or school)?

Changes:

- `_quarto.yml`: `book: title`, `navbar: title` and `book: author`.
- `booklets/_quarto.yml` and `class-tests/template.typ`: `subject`.
- `index.md`: the title and the short description of the book.
- `AGENTS.md`: the first line (subject, level, curriculum) and the "Learning outcomes" line.

### 1.2 Logo

- Does the school or university have a logo that should be on the book? Ask the user to put the file in `img/` (PNG or SVG, preferably with a transparent background), and ask for the name of the school for the alt text.

Changes (each line is ready, commented out):

- `_quarto.yml`: `logo: img/<file>` and `logo-alt:` under `navbar:` (top left of every page), and `favicon: img/<file>` under `book:` (the browser tab icon; a square version works best, if there is one).
- `slides/_quarto.yml`: `logo: ../img/<file>` (bottom right of every slide).
- Booklets: copy the file to `booklets/template/`, and set `booklet-logo: template/<file>` in `booklets/_quarto.yml` (top right of the first page). Typst cannot read files outside `booklets/`.
- Class tests (optional): `class-tests/template.typ` has no logo setting. Add one only if the user asks.

Build the book and a booklet, and let the user see the logo before going on. If the logo is dark and the book is shown in dark mode, a light version may be needed (Quarto: `logo: {light: …, dark: …}`).

### 1.3 Source material

Ask the user to add material the book should build on to `sources/` (see `sources/README.md`), or to give links:

- the curriculum and competence aims, subject descriptions and assessment guidelines,
- past exams and tests, with marking schemes,
- their own teaching notes, slides, worksheets and lesson plans,
- textbooks and other learning resources they use today,
- anything else: course plans, timetables, experience from earlier years.

`sources/` is never committed or published, so copyrighted material stays on the user's computer. Read the material before going on, and tell the user briefly what you found: the goals, the level of the exams, and what the notes cover. Follow the rules for source material in `AGENTS.md`: never copy from textbooks.

### 1.4 Lessons

- Should the book follow a number of lessons? If so: how many lessons, how long each lesson is, over what period (a term, a school year), and how many are set aside for tests, exams, revision and projects?
- Or should the book be free of the timetable, so that one subsection is simply "a suitable amount of work"?

Changes:

- `AGENTS.md`: the definition of a subsection ("about what can be covered in one 90-minute lesson") and the suggested timing in the HTML comment, with the actual lesson length.
- `syllabus.md`: the plan in phase 2 is sized to the number of lessons available for teaching, with room for tests and revision. Write the numbers at the top of the plan.

### 1.5 Curriculum goals

Usually answered by the source material. If not, ask for the curriculum goals (competence aims), or a link or curriculum code.

Changes: `syllabus.md`, the goals as K1, K2, …, word for word from the curriculum.

### 1.6 Language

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
- `AGENTS.md`: "Write in English" becomes the chosen language. Translate the whole file if the user wants.
- **Decimal comma.** If the language uses a decimal comma:
  - In `AGENTS.md`, write that decimals in maths are written `{,}`, e.g. `$2{,}5$`. The booklets handle this already (`fix_decimal_comma` in `booklet.lua`).
  - The answer fields (math-exercise) accept only a decimal point. Answers are still written `_[2.5]`. Each chapter must tell students to type a decimal point in the answer fields, in the text before the exercises.
- `feedback.yml`: the AI feedback answers in the language of the page, but adding `Answer in <language>.` to each `step-prompt` makes it reliable.

### 1.7 Notation

- What notation does the subject use (units, vectors, functions, special symbols, intervals, …)? The source material often shows it.

Changes: the "Notation" line in `AGENTS.md`.

### 1.8 Which parts to keep

Ask which of these the user wants. Remove what they do not need:

- **Slides** (`slides/`): if not wanted, delete `slides/`, the "Build slides" step in `.github/workflows/deploy.yml`, the `slides/_output/**` line in `_quarto.yml` and the "Slides" line in `AGENTS.md`.
- **Animations** (`animations/`, Manim): if not wanted, delete `animations/` and `filters/animation.lua`, the `shortcodes:` and `animations/*` lines in `_quarto.yml`, the animation lines in `.gitignore` and the "Animations" line in `AGENTS.md`.
- **Class tests** (`class-tests/`, Typst): if not wanted, delete `class-tests/` and the mention in `tests-and-exams.qmd`.
- **Tests and past exams** (`tests-and-exams.qmd`): if not wanted, delete it and remove it from `render:` and `appendices:` in `_quarto.yml`.
- **STACK questions**: if wanted, uncomment the STACK steps in `deploy.yml` (see `features.md`). They are off by default.
- **Problem booklets** (`booklets/`) are tied to the chapters and the formula sheets; keep them unless the user is sure.

### 1.9 AI feedback

- Should the Feedback button use copy mode (default: the student pastes a ready-made message into an AI chat they already use), or the school's own AI service?

For a school service: add `base-url` and `model` under `ai-feedback:` in `_quarto.yml` (see `features.md`). Never put an API key in the project. Also ask if the instructions in `feedback.yml` should be adjusted, e.g. stricter about not giving answers, or shorter.

### 1.10 Publishing

- Where will the book be published? The default is GitHub Pages.

For GitHub Pages:

1. Create a GitHub repository and push the project (`gh repo create <name> --public --source . --push`, or by hand). `sources/` is not pushed.
2. The workflow `.github/workflows/deploy.yml` builds the book on every push to `main` and pushes it to the branch `gh-pages`.
3. After the first run, turn on Pages: Settings → Pages → Deploy from a branch → `gh-pages`.
4. Set `site-url` in `_quarto.yml` to the address, e.g. `https://<user>.github.io/<repository>/`. The slides use it for the QR code.

Elsewhere: set `site-url` and remove or adapt `.github/workflows/deploy.yml`.

### 1.11 Licence

- What licence should the book's content have (e.g. CC BY 4.0, CC BY-SA 4.0, all rights reserved)?

Changes: replace `LICENSE-template.txt` with a `LICENSE` for the book, keeping the template's MIT notice for the template files (as a section at the end, or by keeping `LICENSE-template.txt` next to it). Optionally mention the licence in `index.md`.

## Phase 2: Structure and first subsection

### 2.1 The chapter plan

From the curriculum goals, the source material and the lessons, propose the structure of the book: parts (optional), chapters, sections and subsections, each subsection with its content and its curriculum goals. Check that every goal is covered, and that the number of subsections fits the lessons available.

Show the plan to the user as a short outline, and adjust it until they are happy with it. Then:

- `syllabus.md`: the full plan, with status ⬜ for every subsection and ⚠️ on anything uncertain. Remove the example chapter's table.
- One `.qmd` file per chapter in `materials/` (e.g. `materials/1-functions.qmd`), with the chapter title, a short introduction, `#### Learning goals` for the chapter, and every section (`##`) and subsection (`###`) heading. Under each subsection that is not written yet, write one line saying what it will cover, in a `.callout-note` saying it is coming.
- `materials/_chapters.yml`: the parts and chapters, in order. Take the example chapter out of the list, and add `"!materials/1-percentages.qmd"` under `render:` in `_quarto.yml`, so it is no longer built but stays as the template.
- `index.md`: the overview of the parts and chapters.

### 2.2 The first subsection

Ask which subsection to write first (usually 1.1.1). Read the relevant source material. Write it in full following `AGENTS.md`, with the example chapter's 1.1.1 as the template, and add its problems to the chapter's booklet (`booklets/<same file name>.qmd`).

Then build and check it:

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
source .venv/bin/activate
quarto render booklets
quarto render booklets --profile a5
python3 slides/make_slides.py 1.1.1 && quarto render slides
quarto preview
```

Check that the page renders without errors, that each answer field says it is correct for the right answer (and accepts equivalent answers), that the code exercises pass with the solution and fail with the starter code, that the Python output in the answers is what the code prints, and that the booklet PDF opens from the chapter link. Skip the slide lines if slides were removed.

## Phase 3: Review

A new round of questions. Show the user the book (`quarto preview`), the booklet and the slides, and go through these in order.

### 3.1 The structure

- Is the division into parts, chapters, sections and subsections as you want it? Are the chapters a sensible size, in the right order, with the right titles?
- Does the number of subsections fit the lessons?

Make the changes in `syllabus.md`, the chapter files and `materials/_chapters.yml`.

### 3.2 The navigation

Show the user the website on a computer and on a phone (or a narrow browser window), and ask:

- Is the sidebar as you want it: parts, chapters, how deep it opens (`toc-expand` in `_quarto.yml`)?
- Is the numbering as you want it (1, 1.1, 1.1.1; `number-sections` and `number-depth`)?
- Is the "On this page" list on the right useful, and how deep should it go (`toc-depth`)?
- One page per chapter (the default) or one page per section? Long chapters can be split into one file per section; this changes how the booklets and the slides find the chapters, so agree on it now.
- Navbar: title, logo, search, light/dark toggle, reader mode, hiding when scrolling (`navbar: pinned`). Should there be extra links (the school's learning platform, the booklets, the slides)?
- Front page (`index.md`): what should a student see first?

Make the changes in `_quarto.yml`, `index.md` and the chapter files, and show the result.

### 3.3 The first subsection

The first subsection becomes the template for the whole book, so it must be of very high quality. Go through it with the user, part by part, and improve it until they are fully satisfied:

- the introduction: concrete and intuitive, before anything formal?
- the learning goals: right, and covered by what follows?
- the theory: correct, clear, at the right level, in the right order, with the rules justified?
- the examples: right number, from simple to composite, good hints and complete solutions?
- figures, animations and Python: do they help understanding?
- the exercises: a good progression from level 1 to the challenges, enough of them for the lesson, typical mistakes in `context-text`?
- the summary and formula sheet: the right formulas, nothing missing?
- the booklet problems: 15–20, from easy to hard, with correct answers?
- the slides: usable in the classroom?
- the mobile view: easy to read on a phone?

Suggest that the user tries the subsection as a student: answers the exercises (also with wrong answers), uses the Feedback button and runs the code.

Feedback that applies to the whole book (tone, level, length, notation, exercise types, layout) goes into `AGENTS.md` as rules, so the rest of the book follows it. Feedback that is only about this subsection is fixed in the subsection.

### 3.4 Approval

When the user explicitly approves the first subsection:

1. In `AGENTS.md`, change "The template for a subsection" to point to the approved subsection and its file, and remove the text about the example chapter (also in the last paragraph, and the example file name in the "Problem booklets" rule).
2. Delete the example chapter: `materials/1-percentages.qmd`, `booklets/1-percentages.qmd`, and the `"!materials/1-percentages.qmd"` line in `_quarto.yml`. Check that nothing else refers to it (`grep -r 1-percentages`), e.g. `features.md` or the deploy workflow.
3. Set the subsection's status to ✅ in `syllabus.md`, and update the slide step in `.github/workflows/deploy.yml` with its number.
4. Build everything again (see 2.2) and check it.
5. Delete `SETUP.md`, and the line about it at the top of `AGENTS.md`.

## Phase 4: Building the book

From now on `AGENTS.md` governs the work. The book is built one subsection at a time (or one chapter at a time, if the user prefers), in the order of the plan in `syllabus.md`. Each one is built, checked and shown to the user, and approved before the next one is started.

## Checklist

Phase 1:

- [ ] Subject, title and author
- [ ] Logo (book, slides, booklets)
- [ ] Source material in `sources/`, read
- [ ] Lessons: number and length
- [ ] Curriculum goals in `syllabus.md`
- [ ] Language, and decimal comma if needed
- [ ] Notation
- [ ] Unused parts removed
- [ ] AI feedback mode
- [ ] Publishing and `site-url`
- [ ] Licence for the content

Phase 2:

- [ ] Chapter plan agreed, and chapter files with all headings
- [ ] First subsection written, with booklet problems, built and checked

Phase 3:

- [ ] Structure as wanted
- [ ] Navigation as wanted, on computer and phone
- [ ] First subsection improved and approved
- [ ] Example chapter removed, the approved subsection set as the template
- [ ] `SETUP.md` deleted, and its line removed from `AGENTS.md`
