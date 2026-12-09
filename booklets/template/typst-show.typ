// Template partial for Quarto: replaces Quarto's default typst-show.typ.
// Applies the look from typst-template.typ (the booklet function) to the whole booklet.
#show: booklet.with(
$if(title)$
  title: "$title$",
$endif$
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(chapter)$
  chapter: "$chapter$",
$endif$
$if(formula-booklet)$
  formula-booklet: true,
$endif$
$if(booklet-format)$
  format: "$booklet-format$",
$endif$
$if(booklet-no-blank-pages)$
  no-blank-pages: true,
$endif$
$if(subject)$
  subject: "$subject$",
$endif$
$if(booklet-logo)$
  logo: "$booklet-logo$",
$endif$
$if(lang)$
  lang: "$lang$",
$endif$
)
