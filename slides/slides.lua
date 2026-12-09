-- Rules, definitions and solutions as open boxes on the slides. In the book, examples and
-- solutions are collapsed (filters/callouts.lua), but on a slide they should be shown.
local types = {
  ["callout-rule"] = { type = "rule" },
  ["callout-definition"] = { type = "definition" },
  ["callout-solution"] = { type = "solution", title = "Solution" },
}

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
        collapse = false,
      })
    end
  end
end
