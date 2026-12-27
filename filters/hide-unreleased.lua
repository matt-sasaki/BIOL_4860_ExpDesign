-- Turns links to UNRELEASED weeks into plain text.
--
-- "Unreleased" is defined once, by the "!lectures/..." and "!assignments/..."
-- lines under project.render in _quarto.yml (the same lines scripts/build-templates.R
-- reads). Files on that list are not rendered, so links to them would 404.
-- This filter handles:
--   * Markdown links:   [Slides](lectures/week01-slides.qmd)
--   * Raw HTML anchors: <a href="templates/week01-assignment.qmd" download="...">PS1</a>
-- In both cases the link text is kept and the link is dropped.

local hidden = {}  -- list of { dir = "lectures", prefix = "week01-" }

local function load_hidden()
  local f = io.open("_quarto.yml", "r")
  if not f then return end
  for line in f:lines() do
    local dir, prefix = line:match('^%s*%-%s*"!(%a+)/([%w%-_]-)%*%.qmd"')
    if dir and (dir == "lectures" or dir == "assignments") then
      table.insert(hidden, { dir = dir, prefix = prefix })
    end
  end
  f:close()
end
load_hidden()

if #hidden == 0 then return {} end

local function is_hidden(target)
  local t = target:gsub("#.*$", ""):gsub("%.qmd$", "")
  t = t:gsub("^%./", "")
  while t:sub(1, 3) == "../" do t = t:sub(4) end
  local dir, base = t:match("^(%a+)/([^/]+)$")
  if not dir then return false end
  if dir == "templates" then dir = "assignments" end
  for _, h in ipairs(hidden) do
    if h.dir == dir and base:sub(1, #h.prefix) == h.prefix then
      return true
    end
  end
  return false
end

local function Link(link)
  if link.target:match("%.qmd") and is_hidden(link.target) then
    return link.content
  end
  return nil
end

-- Raw HTML anchors: drop the opening <a ...> tag and its closing </a>
local function Inlines(inlines)
  local out = pandoc.List()
  local drop_close = 0
  local changed = false
  for _, el in ipairs(inlines) do
    if el.t == "RawInline" and el.format:match("html") then
      local href = el.text:match('^<a%s[^>]-href="([^"]+)"')
      if href and href:match("%.qmd") and is_hidden(href) then
        drop_close = drop_close + 1
        changed = true
      elseif el.text:match("^</a>") and drop_close > 0 then
        drop_close = drop_close - 1
        changed = true
      else
        out:insert(el)
      end
    else
      out:insert(el)
    end
  end
  if changed then return out end
  return nil
end

return { { Link = Link }, { Inlines = Inlines } }
