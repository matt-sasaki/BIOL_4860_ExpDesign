-- Turns links to UNRELEASED weeks into plain text.
--
-- "Unreleased" is defined once, by the "!course_material/..." lines under
-- project.render in _quarto.yml (the same lines scripts/build-templates.R reads):
--     - "!course_material/week04_*/*.qmd"                 (a whole week)
--     - "!course_material/project/project-01-*.qmd"       (a project checkpoint)
-- Only the week NUMBER (week04) or project number (project-01) matters, so
-- folders can be renamed freely. Unreleased files are not rendered, so links to
-- them would 404. This filter handles:
--   * Markdown links:   [Slides](course_material/week01_intro/week01-slides.qmd)
--   * Raw HTML anchors: <a href="templates/week01-assignment.qmd" download="...">PS1</a>
-- In both cases the link text is kept and the link is dropped.

local hidden_weeks = {}     -- e.g. hidden_weeks["04"] = true
local hidden_projects = {}  -- e.g. hidden_projects["01"] = true

local function load_hidden()
  local f = io.open("_quarto.yml", "r")
  if not f then return end
  for line in f:lines() do
    local wk = line:match('^%s*%-%s*"!course_material/week(%d%d)_')
    if wk then hidden_weeks[wk] = true end
    local pj = line:match('^%s*%-%s*"!course_material/project/project%-(%d%d)')
    if pj then hidden_projects[pj] = true end
  end
  f:close()
end
load_hidden()

local any_hidden = next(hidden_weeks) ~= nil or next(hidden_projects) ~= nil
if not any_hidden then return {} end

local function is_hidden(target)
  if not target:match("%.qmd") then return false end
  local t = target:gsub("#.*$", "")
  -- course_material/weekNN_topic/... (or ../weekNN_topic/... from another week)
  local wk = t:match("week(%d%d)_[^/]*/")
  if wk and hidden_weeks[wk] then return true end
  -- templates/weekNN-assignment.qmd, templates/weekNN-data-safari.qmd
  wk = t:match("templates/week(%d%d)%-")
  if wk and hidden_weeks[wk] then return true end
  -- project checkpoints, in templates/ or course_material/project/
  local pj = t:match("project%-(%d%d)%-[^/]*%.qmd$")
  if pj and hidden_projects[pj] then return true end
  return false
end

local function Link(link)
  if is_hidden(link.target) then return link.content end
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
      if href and is_hidden(href) then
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
