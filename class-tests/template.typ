// =====================================================================
// template.typ – shared setup for the class tests
// =====================================================================
//
// A test imports the template with
//
//   #import "template.typ": *
//
// and uses the functions `test`, `problem` and `part` (see the explanations below). The
// same file gives both the test and the answer key:
//
//   quarto typst compile test.typ                       → the test
//   quarto typst compile test.typ --input answers=yes   → answer key with marking guide
//
// Typst in brief:
//   #let name = value     creates a variable or function
//   #function(...)[...]   calls a function; [ ... ] is content (text)
//   $ ... $               mathematics (with spaces inside: on its own line)
//   context { ... }       code that needs to know "where we are" in the document,
//                         for example the page number or the sum of the points
//   state(...)            a value that is updated through the document
//
// The look comes from the package clean-math-paper from Typst Universe
// (https://typst.app/universe/package/clean-math-paper, MIT licence): the title between two
// rules, the New Computer Modern font and justified text. Typst downloads the package the
// first time a test is built, and keeps it locally afterwards.

#import "@preview/clean-math-paper:0.2.8": template

// ---------------------------------------------------------------------
// Answer key or test?
// ---------------------------------------------------------------------
// `sys.inputs` holds the values given with `--input name=value` on the command line.
// Without --input answers=yes we make the test.
#let is-key = sys.inputs.at("answers", default: "no") == "yes"

// ---------------------------------------------------------------------
// Points
// ---------------------------------------------------------------------
// Each part adds its points to a dictionary with the problem number as key:
// (1: 10, 2: 14). With `.final()` we can read the sum already on the first page, before the
// parts have been written.
#let points = state("points", (:))

#let problem-nr = counter("problem")
#let part-nr = counter("part")

// The sum of all the points in the test
#let total-points() = context points.final().values().sum(default: 0)

// ---------------------------------------------------------------------
// test: setup of the whole document
// ---------------------------------------------------------------------
// Used as a "show rule" at the top of the test:
//
//   #show: test.with(title: "...", time: "45 minutes", ...)
//
// The rest of the document is then passed in as `body`.
#let test(
  subject: "TODO: Subject name",
  title: "",
  date: none,
  time: "",
  aids: "",
  note: none,
  lang: "en",
  body,
) = {
  let full-title = title + if is-key { " – answer key" } else { "" }

  // The basic setup from clean-math-paper. A test has no authors, so the author field is
  // used for the subject and the date field for the date.
  show: template.with(
    title: full-title,
    authors: ((name: subject),),
    affiliations: (),
    date: if date != none { date } else { "" },
    lang: lang,
    page-args: (
      paper: "a4",
      margin: (x: 25mm, top: 22mm, bottom: 25mm),
      // Footer with page numbers: "Page 1 of 2"
      footer: context {
        set text(size: 9pt)
        subject + " – " + full-title
        h(1fr)
        "Page " + str(counter(page).get().first()) + " of " + str(counter(page).final().first())
      },
    ),
  )
  set text(size: 11pt)
  // The template turns hyphenation off. With narrow columns it is useful.
  set text(hyphenate: true)

  // --- Information about the test --------------------------------------
  v(0.6em)
  block(
    width: 100%,
    stroke: (y: 0.5pt),
    inset: (y: 8pt),
    grid(
      columns: (auto, 1fr),
      column-gutter: 1.2em,
      row-gutter: 0.6em,
      [*Time*], time,
      [*Aids*], aids,
      [*Points*], [The test has #total-points() points in total. The points are given at each part.],
      ..if note != none { ([*Note*], note) } else { () },
    ),
  )

  // Name field only on the test, not on the answer key
  if not is-key {
    v(0.8em)
    [*Name:* #box(width: 1fr, line(length: 100%, stroke: 0.5pt))]
  } else {
    v(0.4em)
    text(size: 10pt)[The answer key shows one complete solution and what each point is given for. Accept other correct methods.]
  }
  v(0.6em)

  body

  // Points table at the end of the answer key (for the teacher)
  if is-key {
    v(1.5em)
    heading(level: 1, numbering: none, outlined: false)[Points]
    context {
      let p = points.final()
      table(
        columns: (auto, auto),
        align: (left, right),
        stroke: none,
        inset: 6pt,
        table.hline(),
        [*Problem*], [*Points*],
        table.hline(stroke: 0.5pt),
        ..p.pairs().map(((nr, sum)) => ([Problem #nr], [#sum])).flatten(),
        table.hline(stroke: 0.5pt),
        [*Total*], [*#p.values().sum(default: 0)*],
        table.hline(),
      )
    }
  }
}

// ---------------------------------------------------------------------
// problem: a numbered problem with a title and a point total
// ---------------------------------------------------------------------
//   #problem("The laws of logarithms")[
//     Introductory text ...
//     #part(2)[...]
//   ]
//
// The point total in the heading is computed from the parts.
#let problem(title, body) = {
  problem-nr.step()
  part-nr.update(0)
  v(0.8em)
  context {
    let nr = str(problem-nr.get().first())
    let sum = points.final().at(nr, default: 0)
    heading(level: 1, numbering: none, outlined: false)[
      Problem #nr: #title
      #h(1fr)
      #text(size: 10pt, weight: "regular")[#sum points]
    ]
  }
  body
}

// ---------------------------------------------------------------------
// part: a part a), b), ... with the points in the right margin
// ---------------------------------------------------------------------
//   #part(2, answer: [Solution ...])[The problem text]
//
// `answer` is shown only in the answer key. `space` leaves empty room for the answer below
// the part in the test (default: none).
#let part(p, body, answer: none, space: 0em) = {
  part-nr.step()
  // Add the points to the sum for this problem
  context {
    let nr = str(problem-nr.get().first())
    points.update(d => {
      d.insert(nr, d.at(nr, default: 0) + p)
      d
    })
  }
  // Letter, text and points on one line. The block is not split over two pages.
  block(breakable: false, below: 0.9em, {
    grid(
      columns: (1.6em, 1fr, auto),
      column-gutter: 0.4em,
      context [#numbering("a)", part-nr.get().first())],
      body,
      text(size: 9pt, fill: gray.darken(30%))[#p p],
    )
    if is-key and answer != none {
      pad(left: 2em, block(
        width: 100%,
        stroke: (left: 1.5pt + gray),
        inset: (left: 0.9em, y: 5pt),
        above: 0.5em,
        answer,
      ))
    }
    if not is-key and space != 0em { v(space) }
  })
}

// Marking guide in the answer key: what each point is given for
//   #marking[1 p: ...][1 p: ...]
#let marking(..items) = {
  set text(size: 9.5pt)
  v(0.3em)
  [_Marking:_]
  list(..items.pos())
}
