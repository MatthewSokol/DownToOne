-- The show: full-screen color flashes and the big banner (YOU WON 25g, YOU LOST, Brisa is out!).
--   red: an elimination in a group, or you lose a duel (or the final two)
--   blue: you survive your roll
--   green: you win, or someone wins a group game
local _, ns = ...

local COLORS = {
  red = { 1, 0.1, 0.05, peak = 0.45, pulses = 1, dur = 0.9 },
  blue = { 0.15, 0.45, 1, peak = 0.3, pulses = 1, dur = 0.7 },
  green = { 0.2, 1, 0.25, peak = 0.4, pulses = 3, dur = 0.6 },
}
local SOUNDS = {
  red = { "RAID_WARNING" },
  blue = { "IG_MAINMENU_OPTION_CHECKBOX_ON" },
  green = { "UI_BATTLEGROUND_COUNTDOWN_FINISHED", "IG_QUEST_LIST_COMPLETE" },
  won = { "LEVELUPSOUND", "LEVEL_UP", "IG_QUEST_LIST_COMPLETE" },
}

local overlay, solid, edge, banner, bigText, subText

-- Plays the first sound key the client knows (SOUNDKIT names differ between clients).
local function PlayFirst(keys)
  for _, k in ipairs(keys) do
    if SOUNDKIT and SOUNDKIT[k] then return ns.Sound(k) end
  end
end

local function Create()
  overlay = CreateFrame("Frame", "DownToOneFlash", UIParent)
  overlay:SetAllPoints(UIParent)
  overlay:SetFrameStrata("FULLSCREEN_DIALOG")
  overlay:EnableMouse(false)
  overlay:Hide()
  solid = overlay:CreateTexture(nil, "BACKGROUND")
  solid:SetAllPoints()
  solid:SetColorTexture(1, 1, 1, 1)
  edge = overlay:CreateTexture(nil, "ARTWORK")
  edge:SetAllPoints()
  edge:SetTexture("Interface\\FullScreenTextures\\LowHealth")
  edge:SetDesaturated(true)
  edge:SetBlendMode("ADD")

  banner = CreateFrame("Frame", "DownToOneBanner", UIParent)
  banner:SetSize(800, 160)
  banner:SetPoint("TOP", UIParent, "TOP", 0, -140)
  banner:SetFrameStrata("FULLSCREEN_DIALOG")
  banner:EnableMouse(false)
  banner:Hide()
  bigText = banner:CreateFontString(nil, "OVERLAY")
  bigText:SetFont(STANDARD_TEXT_FONT, 64, "THICKOUTLINE")
  bigText:SetPoint("TOP")
  subText = banner:CreateFontString(nil, "OVERLAY")
  subText:SetFont(STANDARD_TEXT_FONT, 40, "THICKOUTLINE")
  subText:SetPoint("TOP", bigText, "BOTTOM", 0, -8)
end

-- One flash: the screen washes over in a color and fades, `pulses` times.
local function Flash(color)
  local c = COLORS[color]
  if not c then return end
  if not overlay then Create() end
  PlayFirst(SOUNDS[color])
  if not ns.db.flash then return end
  solid:SetVertexColor(c[1], c[2], c[3])
  edge:SetVertexColor(c[1], c[2], c[3])
  local t, total = 0, c.dur * c.pulses
  overlay:SetAlpha(0)
  overlay:Show()
  overlay:SetScript("OnUpdate", function(self, elapsed)
    t = t + elapsed
    if t >= total then
      self:SetScript("OnUpdate", nil)
      self:Hide()
      return
    end
    local p = (t % c.dur) / c.dur -- 0..1 within a pulse: fast rise, slow fade
    local a = p < 0.15 and (p / 0.15) or (1 - (p - 0.15) / 0.85)
    solid:SetAlpha(c.peak * a * 0.6)
    edge:SetAlpha(a)
    self:SetAlpha(1)
  end)
end
ns.Flash = Flash

-- The banner. Big ones (YOU WON, YOU LOST) pulse in size; YOU WON also flashes gold and green.
local function Banner(step)
  ns.lastBanner = step
  if not banner then Create() end
  local won = step.text == "YOU WON"
  local lost = step.text == "YOU LOST" or step.text == "YOU'RE OUT"
  bigText:SetFont(STANDARD_TEXT_FONT, step.big and 72 or 36, "THICKOUTLINE")
  bigText:SetText(step.text)
  local sub = step.amount and ns.MoneyText(step.amount) or step.sub
  subText:SetText(sub or "")
  if lost then bigText:SetTextColor(1, 0.2, 0.15) else bigText:SetTextColor(1, 0.85, 0.1) end
  subText:SetTextColor(1, 0.85, 0.1)
  local hold = step.big and 4 or 1.6
  local t = 0
  banner:SetAlpha(1)
  banner:SetScale(1)
  banner:Show()
  if won then PlayFirst(SOUNDS.won) end
  banner:SetScript("OnUpdate", function(self, elapsed)
    t = t + elapsed
    if t >= hold + 1 then
      self:SetScript("OnUpdate", nil)
      self:Hide()
      return
    end
    if t > hold then self:SetAlpha(1 - (t - hold)) end
    if step.big then
      self:SetScale(1 + 0.08 * math.sin(t * 9))
    end
    if won then
      if math.floor(t * 6) % 2 == 0 then bigText:SetTextColor(1, 0.85, 0.1) else bigText:SetTextColor(0.3, 1, 0.3) end
    end
  end)
end
ns.Banner = Banner

-- The pull timer: the final countdown's 3 · 2 · 1 as a huge number in the middle of the screen, like a
-- raid pull timer. Only players in the game see it (UI.lua decides); spectators keep the window's number.
-- Each beat pops in large and settles, then fades before the next.
local pull, pullText
function ns.PullTimer(n, life)
  ns.lastPull = n
  if not pull then
    pull = CreateFrame("Frame", "DownToOnePullTimer", UIParent)
    pull:SetSize(400, 300)
    pull:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
    pull:SetFrameStrata("FULLSCREEN_DIALOG")
    pull:EnableMouse(false)
    pull:Hide()
    pullText = pull:CreateFontString(nil, "OVERLAY")
    pullText:SetFont(STANDARD_TEXT_FONT, 160, "THICKOUTLINE")
    pullText:SetPoint("CENTER")
  end
  pullText:SetText(n)
  if life then pullText:SetTextColor(0.3, 1, 0.35) else pullText:SetTextColor(1, 0.25, 0.2) end
  local t = 0
  pull:SetScale(1.8)
  pull:SetAlpha(1)
  pull:Show()
  pull:SetScript("OnUpdate", function(self, elapsed)
    t = t + elapsed
    if t >= 0.95 then
      self:SetScript("OnUpdate", nil)
      self:Hide()
      return
    end
    if t < 0.2 then self:SetScale(1.8 - 0.8 * (t / 0.2)) else self:SetScale(1) end
    if t > 0.7 then self:SetAlpha(1 - (t - 0.7) / 0.25) end
  end)
end

-- Plays the reaction steps from Game:Reaction one after another, about a second apart.
function ns.React(steps)
  for i, step in ipairs(steps or {}) do
    local function play()
      if step.flash then Flash(step.flash) end
      if step.text and (step.big or step.flash) then Banner(step) end
    end
    if i == 1 then play() else C_Timer.After(1.1 * (i - 1), play) end
  end
end

ns.commands.flash = { function(rest)
  local color = rest ~= "" and rest or "green"
  if color == "won" then
    Flash("green")
    return Banner({ text = "YOU WON", big = true, amount = 250000 })
  end
  if not COLORS[color] then return ns.Print("try /dto flash red, blue, green or won") end
  Flash(color)
end, "preview a flash: red, blue, green or won" }
