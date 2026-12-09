-- Problem booklet: numbers the problems as <chapter>.<running number> and collects the
-- answers at the back. The formula sheet (the chapter's summary) and the worked examples are
-- taken from the chapter in the book (../materials/<same file name>), so they are always the
-- same as in the book.
--
-- Use in a booklet:
--   ---
--   chapter: 1
--   ---
--   ## 1.1.1 The laws of exponents
--
--   ::: {.problem}
--   Problem text.
--
--   ::: {.answer}
--   Answer.
--   :::
--   :::
--
-- Under the heading "## 1.1.1 …" the examples from section 1.1.1 of the book are inserted
-- before the problems. Examples with code are left out, since the booklet is for work
-- without a computer. Exception: with `code-examples: true` in the front matter (e.g. an
-- appendix on Python) they are included. Runnable cells (```{pyodide-python}) then become
-- plain Python code without #| lines, and code that is identical in the problem text is not
-- repeated in the solution.
--
-- Formula booklet for the whole subject: `formula-booklet: true` in the front matter. See
-- make_formula_booklet further down.
--
-- The look of the PDF (Typst) is defined by the functions in typst-template.typ. The filter
-- only produces calls to them: #formula-sheet[…], #problems-part[…], #section(…),
-- #example(…)[…][…], #problem(…)[…], #answers-part[…] and #answer(…)[…]. The HTML version of
-- the booklet uses ordinary headings and paragraphs.

local TYPST = FORMAT:match("typst") ~= nil

-- The heading of the chapter's summary in the book (the formula sheet).
local SUMMARY_HEADING = "Summary"

local function has_class(block, class)
  return block.t == "Div" and block.classes:includes(class)
end

local function raw(text)
  return pandoc.RawBlock("typst", text)
end

-- A decimal comma is written 6{,}0 for MathJax (books in languages that use a decimal
-- comma). Typst inserts a space after the comma, so there the number is written as text
-- instead: \text{6,0}. Repeating decimals (0{,}\overline{36}) get the comma in the text in
-- front of the bar, and are written as finished Typst without a space before overline,
-- otherwise a visible space appears: "0,"overline(36).
local function fix_decimal_comma(m)
  m.text = m.text:gsub("(%d+){,}(%d+)", "\\text{%1,%2}")
  local count
  m.text, count = m.text:gsub("(%d+){,}\\overline", "\\text{%1,}\\overline")
  if count > 0 or m.text:match("\\text{[%d,]+}\\overline") then
    local typ = pandoc.write(pandoc.Pandoc({ pandoc.Plain({ m }) }), "typst")
    typ = typ:gsub('(upright%("[%d,]+"%)) overline', "%1overline"):gsub("%s+$", "")
    return pandoc.RawInline("typst", typ)
  end
  return m
end

-- Text (inlines) as Typst markup, for use inside [ … ] in a function call.
local function typst_text(inlines)
  local d = pandoc.Pandoc({ pandoc.Plain(inlines) }):walk({ Math = fix_decimal_comma })
  return (pandoc.write(d, "typst"):gsub("%s+$", ""))
end

-- A function call around content: #name(arguments)[content]
local function call(start, content)
  local out = pandoc.List({ raw(start .. "[") })
  out:extend(content)
  out:insert(raw("]"))
  return out
end

-- "1.1.1 The laws of exponents" → "1.1.1", inlines for "The laws of exponents"
local function section_number(header)
  local inl = header.content
  local nr = pandoc.utils.stringify(inl[1] or "")
  if nr:match("^%w+%.%d+%.%d+$") then
    local rest = pandoc.List()
    for i = 3, #inl do rest:insert(inl[i]) end
    return nr, rest
  end
  return "", inl
end

-- A runnable cell from the book (```{pyodide-python}) as plain Python code, without #| lines.
local function as_python(block)
  if block.t ~= "CodeBlock" or not block.classes:includes("pyodide-python") then
    return block
  end
  local lines = pandoc.List()
  for line in (block.text .. "\n"):gmatch("(.-)\n") do
    if not line:match("^#|") then lines:insert(line) end
  end
  return pandoc.CodeBlock(table.concat(lines, "\n"), pandoc.Attr("", { "python" }))
end

-- An example from the book: the problem text and the whole solution, without hints.
local function example(div)
  local title, problem, solution = pandoc.List(), pandoc.List(), pandoc.List()
  for i, block in ipairs(div.content) do
    if i == 1 and block.t == "Header" then
      title = block.content
    elseif has_class(block, "callout-solution") then
      solution:extend(block.content)
    elseif not has_class(block, "callout-hint") then
      problem:insert(block)
    end
  end
  local in_problem = {}
  for _, block in ipairs(problem) do
    if block.t == "CodeBlock" then in_problem[block.text] = true end
  end
  local sol = pandoc.List()
  for _, block in ipairs(solution) do
    block = as_python(block)
    if not (block.t == "CodeBlock" and in_problem[block.text]) then
      sol:insert(block)
    end
  end

  if TYPST then
    local out = pandoc.List({ raw("#example(title: [" .. typst_text(title) .. "])[") })
    out:extend(problem)
    out:insert(raw("]["))
    out:extend(sol)
    out:insert(raw("]"))
    return out
  end
  local head = pandoc.List({ pandoc.Str("Example:"), pandoc.Space() })
  head:extend(title)
  local out = pandoc.List({ pandoc.Header(3, head, pandoc.Attr("", { "unnumbered" })) })
  out:extend(problem)
  out:insert(pandoc.Para({ pandoc.Strong({ pandoc.Str("Solution") }) }))
  out:extend(sol)
  return out
end

-- One formula from the formula sheet: the label in bold and the formula below.
local function formula(div)
  local name, out = nil, pandoc.List()
  for i, block in ipairs(div.content) do
    if i == 1 and (block.t == "Para" or block.t == "Plain") then
      name = block.content
    else
      out:insert(block)
    end
  end
  if TYPST then
    return call("#formula(name: [" .. (name and typst_text(name) or "") .. "])", out)
  end
  local html = pandoc.List()
  if name then html:insert(pandoc.Para({ pandoc.Strong(name) })) end
  html:extend(out)
  return html
end

-- One block of a formula sheet added to out: a topic heading (####), formulas
-- (.formula-sheet) or notes (.formula-note). Anything else (e.g. an introductory sentence)
-- is skipped.
local function formula_sheet_block(block, out)
  if block.t == "Header" and block.level == 4 then
    if TYPST then
      out:insert(raw("#formula-topic[" .. typst_text(block.content) .. "]"))
    else
      out:insert(pandoc.Header(3, block.content, pandoc.Attr("", { "unnumbered" })))
    end
  elseif has_class(block, "formula-sheet") then
    for _, f in ipairs(block.content) do
      if has_class(f, "formula") then
        out:extend(formula(f))
      end
    end
  elseif has_class(block, "formula-note") then
    out:extend(TYPST and call("#formula-note", block.content) or block.content)
  end
end

-- Reads the chapter in the book and collects the examples per section and the formula sheet.
local function read_book(chapter, code_examples)
  local booklet = quarto.doc.input_file
  local book_file = pandoc.path.join({ pandoc.path.directory(booklet), "..", "materials", pandoc.path.filename(booklet) })
  local file = io.open(book_file, "r")
  if not file then
    quarto.log.warning("Could not find the chapter in the book: " .. book_file)
    return {}, pandoc.List()
  end
  -- Executable Quarto cells (```{python}, ```{pyodide-python}, ```{math-exercise} …) become
  -- ordinary code blocks, which pandoc understands.
  local text = file:read("a"):gsub("```{([%w%-]+)}", "```%1")
  local book = pandoc.read(text, "markdown")
  file:close()

  local examples, sheet = {}, pandoc.List()
  local part, section, in_summary = 0, 0, false
  for _, block in ipairs(book.blocks) do
    if block.t == "Header" and block.level == 2 then
      part, section = part + 1, 0
      in_summary = pandoc.utils.stringify(block) == SUMMARY_HEADING
    elseif block.t == "Header" and block.level == 3 then
      section = section + 1
    elseif in_summary then
      formula_sheet_block(block, sheet)
    elseif has_class(block, "callout-example") then
      local has_code = false
      block:walk({ CodeBlock = function() has_code = true end })
      if code_examples or not has_code then
        local key = chapter .. "." .. part .. "." .. section
        examples[key] = examples[key] or pandoc.List()
        examples[key]:extend(example(block))
      end
    end
  end
  return examples, sheet
end

-- Heading for a topic in the formula booklet, e.g. "Differentiation".
local function formula_chapter(nr, title)
  if TYPST then
    return raw('#formula-chapter("' .. nr .. '", [' .. typst_text(title) .. "])")
  end
  local head = pandoc.List()
  if nr ~= "" then head:extend({ pandoc.Str(nr), pandoc.Space() }) end
  head:extend(title)
  return pandoc.Header(2, head, pandoc.Attr("", { "unnumbered" }))
end

-- Formula booklet: the formulas are in the booklet itself, written as in the summary of a
-- chapter. "##" is a large topic (e.g. "Differentiation"), "####" a subtopic, and the
-- formulas are in .formula-sheet with .formula boxes (and possibly .formula-note). Text
-- before the first "##" is kept as it is.
local function make_formula_booklet(doc)
  local intro, content = pandoc.List(), pandoc.List()
  local in_topic = false
  for _, block in ipairs(doc.blocks) do
    if block.t == "Header" and block.level == 2 then
      in_topic = true
      content:insert(formula_chapter("", block.content))
    elseif in_topic then
      formula_sheet_block(block, content)
    else
      intro:insert(block)
    end
  end

  doc.blocks = intro
  if TYPST then
    doc.blocks:extend(call("#formula-collection", content))
    doc = doc:walk({ Math = fix_decimal_comma })
  else
    doc.blocks:extend(content)
  end
  return doc
end

local function cell_inlines(cell)
  local inl = pandoc.List()
  for _, b in ipairs(cell.contents) do
    if b.content then inl:extend(b.content) end
  end
  return inl
end

local function only_math(inl)
  if #inl == 1 and inl[1].t == "Math" then return inl[1].text end
  return nil
end

local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

-- Sign chart: a table whose column headings are intervals ($x < a$, $a < x < b$, …,
-- $x > b$) and whose cells are $+$/$-$ (or text, such as "increasing") is drawn as a sign
-- chart with a solid line for + and a dashed line for −, and 0 where the sign changes. See
-- #sign-chart in the template. Zeros without a sign change (double roots) and points where
-- the expression is undefined are written as attributes on a span around the row name. The
-- values are separated by semicolons (or spaces) and written as in the column headings. The
-- span is invisible in the book:
--   | [$(x - 2)^2$]{zeros="2"} | $+$ | $+$ |
--   | [$f'(x)$]{zeros="-1; 2" undefined="1"} | $+$ | $-$ | …
-- An undefined point gets × instead of 0.
local function point_list(text)
  local out = {}
  if not text then return out end
  local sep = text:find(";") and "[^;]+" or "%S+"
  for v in text:gmatch(sep) do
    out[(v:gsub("%s", ""))] = true
  end
  return out
end

-- The row name and the attributes from a span around it, if any
local function row_name(cell)
  local inl = cell_inlines(cell)
  local attr = {}
  local out = pandoc.List()
  for _, el in ipairs(inl) do
    if el.t == "Span" and (el.attributes.zeros or el.attributes.undefined) then
      attr.zeros = el.attributes.zeros
      attr.undefined = el.attributes.undefined
      out:extend(el.content)
    else
      out:insert(el)
    end
  end
  return out, point_list(attr.zeros), point_list(attr.undefined)
end

-- Written calculation (addition, subtraction, multiplication, division as a table, marked
-- `: {.arithmetic}` below the table): thin lines around the cells, centred digits. An empty
-- table head (used for tables without column names) is removed. Other tables get no lines.
local function arithmetic(tbl)
  if not tbl.attr.classes:includes("arithmetic") then return nil end
  local empty = true
  for _, row in ipairs(tbl.head.rows) do
    for _, c in ipairs(row.cells) do
      if #c.contents > 0 then empty = false end
    end
  end
  if empty then tbl.head.rows = pandoc.List() end
  return { raw("#[#set table(stroke: 0.5pt + luma(150), inset: 5pt, align: center + horizon)"), tbl, raw("]") }
end

local function sign_chart(tbl)
  local head = tbl.head.rows
  if #head ~= 1 or #tbl.bodies ~= 1 then return nil end
  local hc = head[1].cells
  if #hc < 3 then return nil end
  -- The column headings: x < a, a < x < b, …, x > b
  local points = pandoc.List()
  for k = 2, #hc do
    local m = only_math(cell_inlines(hc[k]))
    if not m then return nil end
    m = trim(m)
    if k == 2 then
      local a = m:match("^x%s*<%s*(.-)$")
      if not a or a:find("<") then return nil end
      points:insert(trim(a))
    elseif k == #hc then
      local b = m:match("^x%s*>%s*(.-)$")
      if not b or trim(b) ~= points[#points] then return nil end
    else
      local a, b = m:match("^(.-)%s*<%s*x%s*<%s*(.-)$")
      if not a or trim(a) ~= points[#points] then return nil end
      points:insert(trim(b))
    end
  end
  local rows = pandoc.List()
  for _, row in ipairs(tbl.bodies[1].body) do
    local c = row.cells
    if #c ~= #hc then return nil end
    local name_inl, extra_zeros, undefined = row_name(c[1])
    local name = typst_text(name_inl)
    local signs, texts = pandoc.List(), pandoc.List()
    for k = 2, #c do
      local inl = cell_inlines(c[k])
      local m = only_math(inl)
      m = m and trim(m)
      if m == "+" or m == "-" or m == "−" then
        signs:insert(m == "+" and "+" or "-")
      end
      texts:insert("[" .. typst_text(inl) .. "]")
    end
    if #signs == #c - 1 then
      local s, marks = pandoc.List(), pandoc.List()
      for j, sign in ipairs(signs) do
        s:insert('"' .. sign .. '"')
        if j > 1 then
          local x = points[j - 1]:gsub("%s", "")
          local mark = ""
          if undefined[x] then
            mark = "x"
          elseif extra_zeros[x] or sign ~= signs[j - 1] then
            mark = "0"
          end
          marks:insert('"' .. mark .. '"')
        end
      end
      rows:insert("(name: [" .. name .. "], signs: (" .. table.concat(s, ", ")
        .. ",), marks: (" .. table.concat(marks, ", ") .. ",))")
    elseif #signs == 0 then
      rows:insert("(name: [" .. name .. "], text: (" .. table.concat(texts, ", ") .. ",))")
    else
      return nil
    end
  end
  local p = pandoc.List()
  for _, x in ipairs(points) do
    p:insert("[" .. typst_text({ pandoc.Math("InlineMath", x) }) .. "]")
  end
  return raw("#sign-chart(points: (" .. table.concat(p, ", ") .. ",), rows: ("
    .. table.concat(rows, ", ") .. ",))")
end

function Pandoc(doc)
  if doc.meta["formula-booklet"] then
    return make_formula_booklet(doc)
  end
  local chapter = doc.meta.chapter and pandoc.utils.stringify(doc.meta.chapter) or "?"
  local examples, sheet = read_book(chapter, doc.meta["code-examples"] == true)
  local counter = 0
  local blocks = pandoc.List()
  local answers = pandoc.List()
  local heading = nil  -- section heading not yet added to the answers
  local in_problems = false

  for _, block in ipairs(doc.blocks) do
    if block.t == "Header" and block.level == 2 then
      -- The formula sheet comes before the first section heading
      if #sheet > 0 then
        if TYPST then
          blocks:extend(call("#formula-sheet", sheet))
        else
          blocks:insert(pandoc.Header(2, "Formula sheet", pandoc.Attr("formula-sheet", { "unnumbered" })))
          blocks:extend(sheet)
        end
        sheet = pandoc.List()
      end
      if TYPST and not in_problems then
        blocks:insert(raw("#problems-part["))
        in_problems = true
      end
      heading = block
      if TYPST then
        local nr, title = section_number(block)
        blocks:insert(raw('#section("' .. nr .. '", [' .. typst_text(title) .. "])"))
      else
        blocks:insert(block)
      end
      local number = pandoc.utils.stringify(block):match("^(%w+%.%d+%.%d+)")
      if number and examples[number] then
        blocks:extend(examples[number])
      end
    elseif has_class(block, "problem") then
      counter = counter + 1
      local number = chapter .. "." .. counter

      local problem, code = pandoc.List(), false
      for _, part in ipairs(block.content) do
        if has_class(part, "answer") then
          if heading then
            if TYPST then
              local nr, title = section_number(heading)
              answers:insert(raw('#answers-section("' .. nr .. '", [' .. typst_text(title) .. "])"))
            else
              answers:insert(pandoc.Header(3, heading.content, pandoc.Attr("", { "unnumbered" })))
            end
            heading = nil
          end
          if TYPST then
            answers:extend(call('#answer(nr: "' .. number .. '")', part.content))
          else
            local answer = pandoc.List({ pandoc.Para({ pandoc.Strong({ pandoc.Str(number) }) }) })
            answer:extend(part.content)
            answers:extend(answer)
          end
        else
          problem:insert(part)
        end
      end
      -- Coding problems (with Python code somewhere in the problem) get the label PYTHON
      pandoc.Div(problem):walk({ CodeBlock = function() code = true end })
      if TYPST then
        blocks:extend(call('#problem(nr: "' .. number .. '", code: ' .. tostring(code) .. ")", problem))
      else
        blocks:insert(pandoc.Header(3, { pandoc.Str("Problem"), pandoc.Space(), pandoc.Str(number) },
          pandoc.Attr("problem-" .. number:gsub("%.", "-"), { "unnumbered" })))
        blocks:extend(problem)
      end
    else
      blocks:insert(block)
    end
  end

  if TYPST and in_problems then
    blocks:insert(raw("#content-end()"))  -- used to pad to a page count divisible by 4
    blocks:insert(raw("]"))
  end
  if #answers > 0 then
    if TYPST then
      blocks:extend(call("#answers-part", answers))
    else
      blocks:insert(pandoc.Header(2, "Answers", pandoc.Attr("answers", { "unnumbered" })))
      blocks:extend(answers)
    end
  end

  doc.blocks = blocks
  if TYPST then
    doc = doc:walk({ Table = sign_chart })
    doc = doc:walk({ Table = arithmetic })
    doc = doc:walk({ Math = fix_decimal_comma })
  end
  return doc
end
