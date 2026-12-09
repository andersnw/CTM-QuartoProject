# Textbook template with CTM

A template for a digital textbook in Quarto. It includes boxes for rules, definitions and examples, formula sheets, light and dark mode, PDF problem booklets, slides, class tests and animations. Answer fields with automatic checking, coding exercises, runnable Python, interactive figures, STACK questions and AI feedback come from the extensions of the Erasmus+ project [Computational Thinking makes sense of Mathematics](https://github.com/Erasmus-CTM) (CTM).

The example chapter `materials/1-percentages.qmd` shows all the parts.

## Start a new subject

```bash
quarto use template andersnw/CTM-QuartoProject
```

Quarto asks which folder the project should go in, installs the extensions in `_extensions/` and copies the rest of the files. You can also press **Use this template** on GitHub to get a copy of the whole repository.

The new project contains `SETUP.md`, a guide from the template to your own book in four phases:

1. **Questions:** subject and title, school logo, source material (curriculum, past exams, teaching notes, textbooks) in `sources/`, the number and length of lessons, language, notation, which parts to keep, AI feedback, publishing and licence.
2. **Structure and first subsection:** the chapter plan is built from the curriculum, the material and the lessons, and the first subsection is written in full.
3. **Review:** the structure, the navigation and the first subsection are reviewed and improved until the first subsection is approved. It then replaces the example chapter as the template for the rest of the book.
4. **Building the book:** one subsection or chapter at a time, each approved before the next.

Follow it by hand, or open the project with an AI coding assistant (Claude Code, Codex, Copilot, …) and write **"Run SETUP.md"** (in Claude Code also `/setup-book`). The assistant asks you the questions and makes the changes. `AGENTS.md` also tells it to offer the setup in its first reply, whatever you write. `SETUP.md` is deleted when phase 3 is done.

## Writing with an AI assistant

`AGENTS.md` holds the writing rules for the book: structure, the template for a subsection, exercises, booklets and notation. Coding assistants that support [AGENTS.md](https://agents.md) (Codex, GitHub Copilot, Cursor and others) read it automatically. `CLAUDE.md` only contains `@AGENTS.md`, so Claude Code reads the same rules. Keep the rules in `AGENTS.md`.

## Build locally

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
quarto render booklets
quarto preview
```

## Publishing

`.github/workflows/deploy.yml` builds the booklets, the slides and the book on every push to `main` and publishes them on GitHub Pages. Turn on Pages with the source `gh-pages` under Settings → Pages. No secrets are needed.

## Updating the CTM extensions

```bash
quarto add https://erasmus-ctm.github.io/ctm-assessment/ctm-assessment.zip
```

See [features.md](features.md) for everything added beyond standard Quarto, with the syntax for answer fields, coding exercises, figures and AI feedback.

## Licence

The template is licensed under [MIT](LICENSE). The extensions in `_extensions/` and the fonts have their own licences; the CTM extensions are AGPL-3.0-or-later. Choose your own licence for the content of the book you write. `LICENSE-template.txt` has the same licence text and is copied into new projects by `quarto use template` (Quarto never copies `LICENSE`), so the template's licence notice follows the template files.
