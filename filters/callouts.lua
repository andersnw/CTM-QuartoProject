-- Callout types for rules, definitions and examples:
--
--   ::: {.callout-rule}
--   ## The laws of exponents
--   ...
--   :::
--
-- The first heading becomes the title (maths is allowed). The label "Rule"/"Definition"/
-- "Example" and the colours come from style/styles.css.
--
-- Examples are collapsed at first. Inside an example, hints go in .callout-hint and the
-- solution in .callout-solution, which is collapsed too.
--
-- Runnable Python cells (```{pyodide-python}, pyodide-interaktiv in CTM) are put in a
-- collapsed box, "Run the code in Python". Exception: cells with `#| open: true` as their
-- first line are shown open (the line is removed). Coding exercises with checks
-- (```{py-exercise}) are never put in the box.

local types = {
  ["callout-rule"] = { type = "rule" },
  ["callout-definition"] = { type = "definition" },
  ["callout-example"] = { type = "example", collapse = true },
  ["callout-solution"] = { type = "solution", collapse = true, title = "Solution" },
  ["callout-code"] = { type = "code", collapse = true, title = "Run the code in Python" },
}

local function is_pyodide(block)
  return block.t == "CodeBlock"
    and (block.classes:includes("{pyodide-python}") or block.classes:includes("pyodide-python"))
end

function CodeBlock(block)
  if is_pyodide(block) then
    local text, n = block.text:gsub("^#|%s*open:%s*true%s*\n", "")
    if n == 0 then
      text, n = block.text:gsub("\n#|%s*open:%s*true%s*\n", "\n")
    end
    if n > 0 then
      block.text = text
      return block
    end
    return pandoc.Div({ block }, pandoc.Attr("", { "callout-code" }))
  end
end

function Div(div)
  for class, setup in pairs(types) do
    if div.classes:includes(class) then
      local title = setup.title
      if div.content[1] ~= nil and div.content[1].t == "Header" then
        title = div.content[1].content
        div.content:remove(1)
      end
      return quarto.Callout({
        type = setup.type,
        title = title,
        content = div.content,
        icon = false,
        collapse = setup.collapse,
      })
    end
  end
end

-- The Python cells are wrapped first, then the boxes are turned into callouts.
return {
  { CodeBlock = CodeBlock },
  { Div = Div },
}
