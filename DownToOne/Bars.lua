-- The ladder: one bar per roll, stacked top to bottom, so the whole fall stays on screen. The top
-- bar is the starting number; each roll adds a bar under it that starts as wide as the bar above
-- and shrinks to the roll. Widths are on a log scale, so every roll takes a visible bite.
local _, ns = ...

local Bars = {}
ns.Bars = Bars

local ROW_H, GAP, MAX_ROWS = 20, 3, 10
local area, width
local entries, rows = {}, {}
local start = 1000
local life = false -- a life roll: the bars turn green, not red, as they near 1

local function Frac(v)
  if not v or v <= 1 or start <= 1 then return 0 end
  return math.min(1, math.log(v) / math.log(start))
end

-- The widest a bar gets: the row, less room for the number that sits at the bar's end.
local function Full() return (width or 0) - 60 end

-- Green while there's room, amber, then red as it nears 1. In a life roll the colors run the other way:
-- blue while there's room, teal, then green near the winning 1.
local function Color(f)
  if life then
    if f > 0.5 then return 0.3, 0.5, 0.9 end
    if f > 0.25 then return 0.25, 0.75, 0.65 end
    return 0.2, 0.95, 0.3
  end
  if f > 0.5 then return 0.2, 0.85, 0.35 end
  if f > 0.25 then return 0.95, 0.7, 0.15 end
  return 0.9, 0.2, 0.15
end

local function TargetWidth(e)
  if e.out or e.won then return 2 end
  return math.max(2, Frac(e.value) * Full())
end

local function NewRow(i)
  local r = CreateFrame("Frame", nil, area)
  r:SetSize(width, ROW_H)
  r:SetPoint("TOPLEFT", area, "TOPLEFT", 0, -(i - 1) * (ROW_H + GAP))
  local bg = r:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.1, 0.1, 0.1, 0.8)
  r.fill = r:CreateTexture(nil, "ARTWORK")
  r.fill:SetPoint("TOPLEFT")
  r.fill:SetPoint("BOTTOMLEFT")
  r.fill:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
  r.fill:SetWidth(Full())
  r.label = r:CreateFontString(nil, "OVERLAY")
  r.label:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
  r.label:SetPoint("LEFT", r, "LEFT", 4, 0)
  r.value = r:CreateFontString(nil, "OVERLAY")
  r.value:SetFont(STANDARD_TEXT_FONT, 14, "THICKOUTLINE")
  r.value:SetPoint("LEFT", r.fill, "RIGHT", 6, 0)
  -- Each bar glides to its width.
  r:SetScript("OnUpdate", function(self, elapsed)
    local e = self.entry
    if not e then return end
    local t = TargetWidth(e)
    if math.abs(t - e.w) > 0.5 then
      e.w = e.w + (t - e.w) * math.min(1, elapsed * 6)
    else
      e.w = t
    end
    self.fill:SetWidth(math.max(1, e.w))
  end)
  return r
end

-- Shows the last MAX_ROWS entries; older ones scroll off the top.
function Bars.Render()
  if not area then return end
  local first = math.max(1, #entries - MAX_ROWS + 1)
  for i = 1, MAX_ROWS do
    local e = entries[first + i - 1]
    local r = rows[i]
    if e then
      r = r or NewRow(i)
      rows[i] = r
      r.entry = e
      r.fill:SetWidth(math.max(1, e.w))
      local f = (e.out or e.won) and 0 or Frac(e.value)
      local cr, cg, cb = Color(f)
      if e.reset or e.first then cr, cg, cb = 0.35, 0.6, 0.35 end
      r.fill:SetVertexColor(cr, cg, cb)
      r.label:SetText(e.label or "")
      -- The number sits at the bar's end, but never on top of the name: a bar shorter than the name
      -- (near 1, or OUT) puts its number after the name instead.
      r.value:ClearAllPoints()
      if TargetWidth(e) < r.label:GetStringWidth() + 8 then
        r.value:SetPoint("LEFT", r.label, "RIGHT", 6, 0)
      else
        r.value:SetPoint("LEFT", r.fill, "RIGHT", 6, 0)
      end
      local v = e.text or (e.out and "1  OUT") or (e.won and "1  WIN") or tostring(e.value)
      r.value:SetText(v)
      if e.won then r.value:SetTextColor(0.3, 1, 0.35)
      elseif e.out then r.value:SetTextColor(1, 0.25, 0.2)
      elseif e.pending then r.value:SetTextColor(1, 0.85, 0.1)
      else r.value:SetTextColor(1, 1, 1) end
      r:Show()
    elseif r then
      r.entry = nil
      r:Hide()
    end
  end
end

-- A fresh ladder: just the starting bar.
function Bars.Reset(s, isLife)
  start = math.max(2, s or 1000)
  life = isLife and true or false
  wipe(entries)
  entries[1] = { label = "Start", value = start, w = Full(), first = true }
  Bars.Render()
end

-- Adds a bar under the last one, starting at the last one's width. opts: pending, reset.
function Bars.Add(label, value, opts)
  local last = entries[#entries]
  local e = { label = label, value = value, w = last and last.w or Full() }
  for k, v in pairs(opts or {}) do e[k] = v end
  entries[#entries + 1] = e
  Bars.Render()
  return e
end

-- Changes a bar: its value (it glides there), whether it's out, or the text shown instead of the value.
function Bars.Set(e, fields)
  for k, v in pairs(fields) do e[k] = v end
  if fields.text == false then e.text = nil end
  Bars.Render()
end

function Bars.Count() return #entries end
function Bars.Entries() return entries end

function Bars.Create(parent, w)
  width = w
  area = CreateFrame("Frame", nil, parent)
  area:SetSize(w, MAX_ROWS * (ROW_H + GAP))
  return area
end
Bars.HEIGHT = MAX_ROWS * (ROW_H + GAP)
