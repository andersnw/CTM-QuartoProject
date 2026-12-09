-- The shortcode {{< animation name "alt text" >}} embeds a Manim animation.
--
-- The videos are in the project's animations/ folder as <name>-light.mp4 and
-- <name>-dark.mp4, with the posters <name>-light.png and <name>-dark.png (made with
-- animations/make.sh). Both videos are inserted, and style/styles.css shows the one that
-- matches light or dark mode. The alt text describes what the animation shows, for screen
-- readers. In formats other than HTML (e.g. the booklets) the shortcode disappears.

local function attr(s)
  return (s:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function root()
  -- Relative path from the page to the project root, e.g. ".." for materials/chapter.qmd.
  local offset = quarto.project and quarto.project.offset
  if type(offset) == "function" then offset = offset() end
  if offset == nil or offset == "" then return "." end
  return offset
end

return {
  ["animation"] = function(args)
    if not quarto.doc.is_format("html") then
      return pandoc.Null()
    end
    if #args < 1 then
      error("animation: missing name, use {{< animation name \"alt text\" >}}")
    end
    local name = attr(pandoc.utils.stringify(args[1]))
    local alt = args[2] and attr(pandoc.utils.stringify(args[2])) or ""
    local path = root() .. "/animations/" .. name
    local function video(theme)
      return '  <video class="animation-' .. theme .. '" controls playsinline muted preload="none"\n'
        .. '         poster="' .. path .. '-' .. theme .. '.png" aria-label="' .. alt .. '">\n'
        .. '    <source src="' .. path .. '-' .. theme .. '.mp4" type="video/mp4">\n'
        .. '  </video>'
    end
    return pandoc.RawBlock("html",
      '<figure class="animation">\n' .. video("light") .. "\n" .. video("dark") .. "\n</figure>")
  end
}
