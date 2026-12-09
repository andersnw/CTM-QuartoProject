// =====================================================================
// typst-template.typ – the look of the problem booklets. Included in every booklet as a
// template partial instead of Quarto's default template, so Typst never has to read files
// outside the booklets folder.
// =====================================================================
//
// The booklets are written in Quarto (booklets/*.qmd). The filter booklet.lua builds the
// content and calls the functions here: #formula-sheet, #example, #problem, #answer and so
// on. Everything to do with appearance lives in this file, so the design can be changed
// without touching the Lua code.
//
// The file is imported at the top of every booklet (see typst-show.typ), and `booklet` is
// used as the show rule for the whole document.
//
// Typst in brief:
//   #let name = value       variable or function
//   set ...                 default values (e.g. the font for all text)
//   show ...: ...           changes how something is shown (e.g. headings)
//   context { ... }         code that needs to know where in the document it is
//   [ ... ]                 content (text and markup)
//
// The design is deliberately sober and "classic mathematical": text in Concrete and
// mathematics in Euler (the pairing from Knuth's Concrete Mathematics), no filled boxes,
// problem numbers hanging in the margin and a single accent colour.

// ---------------------------------------------------------------------
// Colours: black ink and one muted red-brown accent
// ---------------------------------------------------------------------
#let colour = (
  ink: rgb("#1c1b19"),
  accent: rgb("#9a3324"),      // numbers, sections and small marks
  faint: luma(105),            // running heads, formula names, notes
  rule: luma(185),             // thin lines
  code-rule: luma(215),
)

// Fonts (all in booklets/template/fonts, so the booklets look the same on every machine
// and in GitHub Actions). Characters missing from Euler fall back to New Computer Modern.
#let text-font = "CMU Concrete"
#let math-font = ("Euler Math", "New Computer Modern Math")
#let code-font = "CMU Typewriter Text"

// ---------------------------------------------------------------------
// Print format: `booklet-format: a4` (default) or `a5` (in booklets/_quarto.yml or a
// profile, see features.md).
//   a4: ordinary A4 printing. Problems in two columns, formula sheet and answers in
//       three. The answers start on a right-hand page.
//   a5: booklet, A5 pages printed as a "booklet" on A4 sheets at 100 %. Problems in one
//       column, formula sheet and answers in two, and blank pages before the answers so
//       the page count is divisible by 4.
// The format is stored in a state, so the functions below (outside the booklet function)
// can read it.
// ---------------------------------------------------------------------
#let booklet-format = state("booklet-format", "a4")
// `booklet-no-blank-pages: true` (A4): the answers start right after the problems, without
// a blank page to make them begin on a right-hand page (double-sided printing).
#let booklet-no-blank-page = state("booklet-no-blank-page", false)
#let layouts = (
  a4: (
    paper: "a4", margin-x: 1.9cm, margin-top: 2.2cm, margin-bottom: 1.9cm,
    problem-columns: 2, formula-columns: 3, answer-columns: 3,
    chapter-size: 64pt, title-size: 21pt,
  ),
  a5: (
    paper: "a5", margin-x: 1.5cm, margin-top: 1.7cm, margin-bottom: 1.5cm,
    problem-columns: 1, formula-columns: 2, answer-columns: 2,
    chapter-size: 48pt, title-size: 17pt,
  ),
)
// Columns for the current format (must be called inside context)
#let format-columns(n, body) = if n == 1 { body } else { columns(n, gutter: 14pt, body) }

// Small letter-spaced capitals, used as "fake small caps" in labels
#let spaced(body, size: 7.5pt, fill: colour.accent) = text(
  size: size, tracking: 0.14em, fill: fill, upper(body),
)

// Thin dotted separator (formula sheet)
#let dotted-rule = (paint: colour.rule, thickness: 0.5pt, dash: "dotted")

// ---------------------------------------------------------------------
// Formulas wider than the column are scaled down instead of sticking out into the margin
// or the neighbouring column.
// ---------------------------------------------------------------------
#let fit-width(it) = layout(space => {
  let width = measure(it).width
  if width > space.width and width > 0pt {
    let factor = space.width / width * 100%
    scale(x: factor, y: factor, reflow: true, it)
  } else {
    it
  }
})

// Large heading for the formula sheet and the answers
#let part-title(title) = block(below: 0.9em, width: 100%, {
  text(size: 17pt, title)
  v(-0.55em)
  line(length: 100%, stroke: 0.6pt + colour.ink)
})

// ---------------------------------------------------------------------
// booklet: setup of the whole document (show rule)
// ---------------------------------------------------------------------
// subject: the name of the subject at the top of the first page (`subject:` in
// booklets/_quarto.yml), e.g. "Mathematics 1".
// formula-booklet: true gives only the title at the top, without the "Problem booklet · …" label.
// logo: path to an image (school or university logo) shown at the top right of the first page,
// relative to booklets/ (`booklet-logo:` in booklets/_quarto.yml). Keep the file inside booklets/.
#let booklet(title: none, subtitle: none, chapter: none, subject: none, formula-booklet: false, format: "a4", no-blank-pages: false, lang: "en", logo: none, doc) = {
  assert(format in layouts, message: "booklet-format must be a4 or a5, not " + format)
  let o = layouts.at(format)
  let is-appendix = chapter != none and chapter.match(regex("^\d+\z")) == none
  let chapter-name = if chapter == none { "" } else if is-appendix { "Appendix " + chapter } else { "Chapter " + chapter }
  let name = if subtitle != none { subtitle } else { title }

  booklet-format.update(format)
  booklet-no-blank-page.update(no-blank-pages)
  set document(title: if title != none { title } else { "" })
  set text(font: text-font, size: 10pt, fill: colour.ink, lang: lang)
  set par(justify: false, leading: 0.64em, spacing: 0.9em)
  show math.equation: set text(font: math-font)
  // Fractions (\dfrac) are large also inside lines of text and lists, and the parts
  // a), b), … get a little more room.
  show math.frac: it => math.display(it)
  set enum(spacing: 1em)
  show math.equation.where(block: true): fit-width
  // Code is monochrome (no syntax colours) and without a grey background; a thin line on
  // the left separates it from the text. Quarto itself sets a grey background on code
  // blocks, so it is reset here.
  set raw(theme: none)
  show raw: set text(font: code-font, size: 0.95em)
  show raw.where(block: true): set block(fill: none, inset: 0pt, radius: 0pt, stroke: none)
  show raw.where(block: true): it => block(
    width: 100%,
    stroke: (left: 1.5pt + colour.code-rule),
    inset: (left: 8pt, y: 3pt),
    it,
  )

  set page(
    paper: o.paper,
    margin: (x: o.margin-x, top: o.margin-top, bottom: o.margin-bottom),
    // Running head in italics, without a rule: the chapter on left-hand pages and the
    // section the page is about on right-hand pages.
    header: context {
      let page = here().page()
      if page == 1 { return }
      if query(<blank-page>).any(m => m.location().page() == page) { return }
      set text(size: 8.5pt, style: "italic", fill: colour.faint)
      let all = query(<section>)
      let on = all.filter(m => m.location().page() == page)
      let before = all.filter(m => m.location().page() < page)
      let s = if on.len() > 0 { on.first() } else if before.len() > 0 { before.last() } else { none }
      let answers = query(<answers-start>).filter(m => m.location().page() <= page).len() > 0
      if calc.even(page) {
        align(left, if chapter-name == "" [#name] else [#chapter-name · #name])
      } else {
        align(right, if answers { [Answers] } else if s != none { [#s.value.nr #h(0.4em) #s.value.title] })
      }
    },
    // Page number on the outer edge
    footer: context {
      let page = here().page()
      if query(<blank-page>).any(m => m.location().page() == page) { return }
      set text(size: 9pt, fill: colour.faint)
      align(if calc.even(page) { left } else { right }, str(page))
    },
  )

  // --- Title at the top of the first page (no separate cover) ----------
  block(width: 100%, below: 1.6em, {
    grid(
      columns: (auto, 1fr, auto),
      column-gutter: 16pt,
      align: bottom,
      if chapter != none {
        text(font: math-font, size: o.chapter-size, fill: colour.accent, chapter)
      },
      {
        if not formula-booklet {
          spaced(if subject == none { "Problem booklet" } else { "Problem booklet · " + subject }, size: 8pt, fill: colour.faint)
          v(0.2em)
        }
        block(text(size: o.title-size, name))
        v(0.35em)
      },
      if logo != none {
        block(below: 0.5em, image(logo, height: o.title-size * 2.2))
      },
    )
    v(-0.2em)
    line(length: 100%, stroke: 0.6pt + colour.ink)
  })

  doc
}

// ---------------------------------------------------------------------
// Formula sheet: three columns (two in A5), grouped by topic
// ---------------------------------------------------------------------
#let formula-sheet(body) = {
  part-title[Formula sheet]
  context format-columns(layouts.at(booklet-format.get()).formula-columns, body)
  pagebreak(weak: true)
}

// A topic in the formula sheet, for example "Powers"
#let formula-topic(title) = block(sticky: true, above: 1.3em, below: 0.5em, width: 100%, {
  spaced(title, size: 8pt)
  v(-0.45em)
  line(length: 100%, stroke: 0.5pt + colour.accent)
})

// One formula: the name in small italics, the formula below, a dotted line between
#let formula(name: none, body) = block(
  breakable: false,
  width: 100%,
  inset: (bottom: 5pt),
  below: 5pt,
  stroke: (bottom: dotted-rule),
  {
    set par(spacing: 0.3em)
    if name != none { text(size: 8pt, style: "italic", fill: colour.faint, name) }
    show math.equation.where(block: true): set block(above: 0.35em, below: 0.1em)
    body
  },
)

// ---------------------------------------------------------------------
// Formula booklet: the formulas for the whole subject in three columns, ordered by large
// topics. The topic headings sit in the columns, so short topics leave no empty columns.
// ---------------------------------------------------------------------
#let formula-collection(body) = columns(3, gutter: 14pt, body)

// Heading for a large topic in the formula booklet. The metadata is used by the running head.
#let formula-chapter(nr, title) = {
  [#metadata((nr: nr, title: title)) <section>]
  block(sticky: true, width: 100%, above: 1.8em, below: 0.4em, {
    set par(leading: 0.45em)
    if nr != "" { text(size: 12pt, fill: colour.accent, nr); h(0.5em) }
    text(size: 12pt, weight: "bold", title)
  })
}

// Notes below the formula sheet
#let formula-note(body) = block(
  width: 100%,
  above: 1em,
  stroke: (left: 0.8pt + colour.accent),
  inset: (left: 8pt, y: 2pt),
  { set text(size: 9pt); body },
)

// ---------------------------------------------------------------------
// The problems: two columns (one in A5)
// ---------------------------------------------------------------------
#let problems-part(body) = context {
  let n = layouts.at(booklet-format.get()).problem-columns
  if n == 1 { body } else { columns(n, gutter: 18pt, body) }
}

// Heading for a section, for example "1.1.1 The laws of exponents".
// The metadata is used by the running head.
#let section(nr, title) = {
  [#metadata((nr: nr, title: title)) <section>]
  block(sticky: true, width: 100%, above: 1.9em, below: 1em, {
    text(size: 13pt, fill: colour.accent, nr)
    h(0.6em)
    text(size: 13pt, weight: "bold", title)
    v(-0.5em)
    line(length: 100%, stroke: 0.5pt + colour.ink)
  })
}

// A worked example from the book: the problem, then the solution.
// Bounded by a thin line above and a small square at the end, without fill. Examples can
// be split between two columns.
#let example(title: none, problem, solution) = block(
  width: 100%,
  breakable: true,
  above: 1.4em,
  below: 1.4em,
  {
    block(sticky: true, below: 0.7em, {
      line(length: 100%, stroke: 0.4pt + colour.rule)
      v(-0.2em)
      spaced("Example")
      h(0.5em)
      text(style: "italic", title)
    })
    problem
    block(sticky: true, above: 0.8em, below: 0.5em,
      text(style: "italic", fill: colour.accent)[Solution])
    solution
    block(above: 0.4em, width: 100%, align(right, text(size: 7pt, fill: colour.accent, sym.square.filled)))
  },
)

// A problem: the number hangs in the left margin, the problem to its right.
// `code: true` adds a small "Python" below the number (coding problems).
#let problem(nr: "", code: false, body) = block(
  width: 100%,
  breakable: false,
  above: 1.25em,
  grid(
    columns: (2.5em, 1fr),
    column-gutter: 4pt,
    {
      text(weight: "bold", fill: colour.accent, nr)
      if code {
        linebreak()
        text(size: 6.5pt, style: "italic", fill: colour.faint)[Python]
      }
    },
    body,
  ),
)

// ---------------------------------------------------------------------
// Answers: three columns (two in A5), smaller type
// ---------------------------------------------------------------------
// A4: the answers start on a right-hand (odd) page, so they can be taken out of a
// double-sided print without problems coming along. That gives at most one blank page.
// A5: the booklet is printed as a booklet, so the page count must be divisible by 4.
// Blank pages are inserted before the answers (not at the very end), as many as needed.
//
// The number is computed from the last page with content (marked <content-end>, which
// booklet.lua adds at the end of the problems) and how many pages the answers take.
// Neither is affected by the blank pages, so Typst converges. If the mark is at the top
// of a new page (the content filled the previous page), the previous page is the last
// one with content.
#let content-end() = [#metadata(none) <content-end>]

#let blank-pages-for-booklet() = context {
  let o = layouts.at(booklet-format.get())
  let pos = locate(<content-end>).position()
  let last = if pos.y <= o.margin-top + 2pt { pos.page - 1 } else { pos.page }
  let blank = if booklet-format.get() == "a5" {
    let answers-start = locate(<answers-start>).page()
    let answer-pages = counter(page).final().first() - answers-start + 1
    calc.rem(4 - calc.rem(last + answer-pages, 4), 4)
  } else {
    // The answers start on page last + 1, which must be odd
    if calc.odd(last) and not booklet-no-blank-page.get() { 1 } else { 0 }
  }
  // Each blank page is its own page without running head and page number.
  // (Two page breaks in a row are merged by Typst when the page between them is empty,
  // so pagebreak() alone gives too few pages.)
  for _ in range(blank) {
    page(header: none, footer: none)[#metadata(none) <blank-page>]
  }
}

#let answers-part(body) = {
  pagebreak(weak: true)
  blank-pages-for-booklet()
  [#metadata(none) <answers-start>]
  part-title[Answers]
  set text(size: 9pt)
  set par(spacing: 0.6em)
  set enum(spacing: 0.6em)
  // Large fractions (\dfrac) in lines of text and lists get room: the line counts the full
  // height of the formula, so fractions do not overlap the lines above and below.
  show math.equation.where(block: false): set text(top-edge: "bounds", bottom-edge: "bounds")
  context format-columns(layouts.at(booklet-format.get()).answer-columns, body)
}

#let answers-section(nr, title) = block(sticky: true, width: 100%, above: 1.2em, below: 0.5em, {
  text(fill: colour.accent, nr)
  h(0.4em)
  text(weight: "bold", title)
  v(-0.5em)
  line(length: 100%, stroke: 0.4pt + colour.ink)
})

#let answer(nr: "", body) = block(width: 100%, breakable: false, above: 0.9em, {
  text(weight: "bold", fill: colour.accent, nr)
  v(-0.2em)
  body
})

// This file replaces Quarto's default typst-template.typ (template-partials in
// booklets/_quarto.yml), so the table setting from there is included here.
#set table(
  inset: 6pt,
  stroke: none
)

// Tables (and figures with tables) are not split between columns or pages; otherwise,
// for example, a written calculation (carries on top, partial products below) could end
// up in two places.
#show figure: set block(breakable: false)
#show table: set block(breakable: false)

// ---------------------------------------------------------------------
// Sign chart: made by booklet.lua from a table with intervals as column headings
// ($$x < a$$, $$a < x < b$$, $$x > b$$). Solid line where the factor is positive, dashed
// where it is negative, 0 where the sign changes (× where the expression is undefined).
// points: the x values; rows: (name:, signs:, marks:) with marks "", "0" or "x", or
// (name:, text:) for a text row (increasing/decreasing and the like).
// ---------------------------------------------------------------------
#let sign-chart(points: (), rows: ()) = {
  let n = points.len()
  let pos(i) = (i + 1) / (n + 1) * 100%        // x value no. i
  let edge(j) = j / (n + 1) * 100%             // start of interval no. j
  let h = 1.55em
  let solid = (paint: colour.ink, thickness: 0.9pt)
  let dashed = (paint: colour.ink, thickness: 0.9pt, dash: (2.5pt, 2pt))
  let guides = for i in range(n) {
    place(left + top, dx: pos(i),
      line(angle: 90deg, length: h, stroke: (paint: colour.rule, thickness: 0.5pt, dash: "dotted")))
  }
  let cell(body) = box(width: 100%, height: h, body)
  let header-row = cell({
    for i in range(n) {
      place(left + horizon, dx: pos(i), move(dx: -0.5em, box(width: 1em, align(center, box(points.at(i))))))
    }
  })
  let cells = ([], header-row)
  for row in rows {
    let body = if "signs" in row {
      cell({
        guides
        for (j, s) in row.signs.enumerate() {
          place(left + horizon, dx: edge(j) + 0.2em,
            line(length: edge(1) - 0.4em, stroke: if s == "+" { solid } else { dashed }))
        }
        for (i, mark) in row.marks.enumerate() {
          if mark != "" {
            place(left + horizon, dx: pos(i),
              move(dx: -0.5em, box(width: 1em, fill: white, outset: (y: 1pt),
                align(center, if mark == "x" { $$times$$ } else { $$0$$ }))))
          }
        }
      })
    } else {
      cell({
        guides
        for (j, t) in row.text.enumerate() {
          place(left + horizon, dx: edge(j),
            box(width: edge(1), align(center, text(size: 0.85em, t))))
        }
      })
    }
    cells.push(align(left + horizon, row.name))
    cells.push(body)
  }
  block(width: 100%, breakable: false, above: 0.8em, below: 0.8em,
    grid(columns: (auto, 1fr), column-gutter: 0.8em, row-gutter: 0pt,
      ..cells,
      grid.hline(y: 1, stroke: (paint: colour.rule, thickness: 0.5pt)),
    ))
}
