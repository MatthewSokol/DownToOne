-- The deathroll window: a shrinking bar, the current number, the players, and the Roll button.
-- Every roll is revealed with a spin first (the suspense), then the bar shrinks and the screen reacts.
local _, ns = ...

local W, H = 460, 340
local frame, bar, numText, headText, turnText, rollBtn, idle
local rows = {}
local queue, revealing = {}, false
local shown = { max = 1000, start = 1000 } -- what the window shows, which lags the engine during a reveal
ns.UI = {}

local function Me() return ns.Me() end

local function Sound(key)
  local id = SOUNDKIT and SOUNDKIT[key]
  if id and ns.db and ns.db.sound then PlaySound(id, "Master") end
end
ns.Sound = Sound

-- The bar is on a log scale: each roll takes a similar-looking bite, however big the start.
local function Frac(max, start)
  if not max or max <= 1 or not start or start <= 1 then return 0 end
  return math.log(max) / math.log(start)
end

-- Green while there's room, amber, then red as it nears 1.
local function BarColor(f)
  if f > 0.5 then return 0.2, 0.85, 0.35 end
  if f > 0.25 then return 0.95, 0.7, 0.15 end
  return 0.9, 0.2, 0.15
end

local function Font(fs, size, flags)
  fs:SetFont(STANDARD_TEXT_FONT, size, flags or "OUTLINE")
end

local function GameTitle(g)
  local stake = g.stake > 0 and ("  ·  stake " .. ns.MoneyText(g.stake)) or ""
  if g.kind == "solo" then return "Practice from " .. g.start end
  if g.kind == "duel" then
    local other = g.players[1] == Me() and g.players[2] or g.players[1]
    return "Duel vs " .. (other or "?") .. stake
  end
  local mode = g.mode == "elim" and "Elimination" or "First to 1 loses"
  local pot = g.mode == "elim" and g.stake > 0 and ("  ·  pot " .. ns.MoneyText(g.stake * #g.players)) or stake
  return "Group  ·  " .. mode .. pot
end

-- Player rows: up to 10 per column, as many columns as the group needs.
local function LayoutRows(g)
  local n = g and #g.players or 0
  local cols = math.max(1, math.ceil(n / 10))
  local colW = (W - 40) / cols
  for i = 1, math.max(n, #rows) do
    local r = rows[i]
    if not r and i <= n then
      r = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      r:SetJustifyH("LEFT")
      rows[i] = r
    end
    if r then
      if i <= n then
        local c, line = math.floor((i - 1) / 10), (i - 1) % 10
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", frame, "TOPLEFT", 20 + c * colW, -170 - line * 14)
        r:SetWidth(colW - 6)
        r:Show()
      else
        r:Hide()
      end
    end
  end
end

local function LastRoll(g, name)
  for i = #g.history, 1, -1 do
    if g.history[i].player == name then return g.history[i].roll end
  end
end

function ns.UI.Refresh()
  if not frame then return end
  local g = ns.game
  -- A lobby or an incoming challenge takes the window over while no game is being played.
  -- (Not while rolls are still being revealed: the engine is ahead of the screen until they play out.)
  local busy = revealing or #queue > 0
  if ns.LobbyView and not (g and (g.state == "playing" or busy)) and ns.LobbyView(ns.UI.w) then return end
  ns.UI.w.alt:Hide()
  idle:SetShown((not g or g.state ~= "playing") and not busy)
  if not g then
    headText:SetText("No game running")
    turnText:SetText("Right-click a portrait to start one")
    rollBtn:Disable()
    rollBtn:SetText("Roll")
    LayoutRows(nil)
    return
  end
  headText:SetText(GameTitle(g))
  LayoutRows(g)
  local who = g:Expect()
  for i, name in ipairs(g.players) do
    local last = LastRoll(g, name)
    local text = name .. (last and ("  " .. last) or "")
    if g.out[name] then
      text = "|cff777777" .. text .. "  (out)|r"
    elseif g.state == "playing" and name == who and not revealing then
      text = "|cffffd100> " .. text .. "|r"
    end
    rows[i]:SetText(text)
  end
  local mine = g:IsMyTurn(Me()) and not revealing
  rollBtn:SetEnabled(mine)
  if busy then rollBtn:SetText("Rolling...")
  else rollBtn:SetText(g.state == "playing" and ("Roll 1-" .. g.max) or "Game over") end
  if revealing then
    turnText:SetText("...")
  elseif g.state == "cancelled" then
    turnText:SetText(g.why or "Cancelled")
  elseif g.state ~= "playing" then
    turnText:SetText("Game over")
  elseif g.waiting and #g.history == 0 then
    turnText:SetText("Waiting for " .. g.players[1] .. " to roll " .. g.start .. "...")
  elseif mine then
    turnText:SetText("|cff7fff3fYOUR TURN|r")
  else
    turnText:SetText((who or "Anyone") .. " is rolling...")
  end
end

-- Moves the bar and the big number to a value (the bar glides there in OnUpdate).
local function ShowNumber(n, start)
  shown.max, shown.start = n, start or shown.start
  numText:SetText(n)
  local f = Frac(n, shown.start)
  bar.target = f
  local r, g, b = BarColor(f)
  if n <= 10 then numText:SetTextColor(1, 0.3, 0.3) else numText:SetTextColor(1, 1, 1) end
  bar:SetStatusBarColor(r, g, b)
end

-- The spin: random numbers that slow down, ticking, before the real roll appears.
local function Spin(max, duration, done)
  if duration <= 0 then return done() end
  local t, nextTick = 0, 0
  frame:SetScript("OnUpdate", function(_, elapsed)
    t = t + elapsed
    if t >= duration then
      frame:SetScript("OnUpdate", nil)
      return done()
    end
    if t >= nextTick then
      local p = t / duration
      nextTick = t + 0.03 + p * p * 0.3
      numText:SetText(math.random(1, math.max(1, max)))
      Sound("UI_BATTLEGROUND_COUNTDOWN_TIMER")
    end
  end)
end

-- Auto-roll (off by default, under Advanced): once nothing is left to reveal and it's my turn, roll
-- after a short pause. It only rolls in a game the player already started, joined or accepted.
local AUTO_DELAY = 0.8
function ns.UI.MaybeAutoRoll()
  if not ns.db.autoRoll then return end
  local g = ns.game
  if not (g and g:IsMyTurn(Me())) or revealing or #queue > 0 then return end
  local max = g.max
  C_Timer.After(AUTO_DELAY, function()
    -- Still the same turn, nothing revealing, setting still on: roll.
    if ns.db.autoRoll and ns.game == g and g.max == max and g:IsMyTurn(Me()) and not revealing and #queue == 0 then
      ns.Log("basic", "auto-roll 1-%d", max)
      ns.RollMine()
    end
  end)
end

local function Finish()
  revealing = false
  ns.UI.Refresh()
  ns.UI.Pump()
  ns.UI.MaybeAutoRoll()
end

local function Reveal(item)
  local g, ev = item.g, item.ev
  numText:SetText(ev.roll)
  if ev.result == "survive" then
    ShowNumber(ev.roll, g.start)
  else
    numText:SetText(1)
    bar.target = 0
    numText:SetTextColor(1, 0.2, 0.2)
  end
  if ns.React then ns.React(item.steps, g, ev) end
  local hold = ns.db.fast and 0.2 or (ev.result == "out" and 1.6 or 0.5)
  C_Timer.After(hold, function()
    if ev.reset then ShowNumber(g.start, g.start) end
    Finish()
  end)
end

function ns.UI.Pump()
  if revealing or #queue == 0 then return end
  local item = table.remove(queue, 1)
  revealing = true
  ns.UI.Refresh()
  local max = item.ev.max
  local duration = ns.db.fast and 0 or (max <= 20 and 2.4 or 1.4)
  Spin(max, duration, function() Reveal(item) end)
end

local function Create()
  frame = CreateFrame("Frame", "DownToOneFrame", UIParent, "BackdropTemplate")
  frame:SetSize(W, H)
  local pos = ns.db.pos
  if pos then
    frame:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
  else
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
  end
  frame:SetFrameStrata("HIGH")
  frame:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
  frame:SetBackdropColor(0.04, 0.06, 0.04, 0.92)
  frame:SetBackdropBorderColor(0.5, 1, 0.25, 0.9)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    ns.db.pos = { p, rp, x, y }
  end)
  frame:SetClampedToScreen(true)
  frame:Hide()
  tinsert(UISpecialFrames, "DownToOneFrame")

  local icon = frame:CreateTexture(nil, "ARTWORK")
  icon:SetSize(36, 36)
  icon:SetPoint("TOPLEFT", 12, -10)
  icon:SetTexture(ns.ICON)
  local title = frame:CreateFontString(nil, "OVERLAY")
  Font(title, 18)
  title:SetPoint("LEFT", icon, "RIGHT", 8, 6)
  title:SetText("|cff7fff3fDown to One|r")
  headText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  headText:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)

  local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -2, -2)

  bar = CreateFrame("StatusBar", nil, frame)
  bar:SetSize(W - 40, 44)
  bar:SetPoint("TOP", 0, -60)
  bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
  bar:SetMinMaxValues(0, 1)
  bar:SetValue(1)
  bar.target = 1
  local bg = bar:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.12, 0.12, 0.12, 0.9)
  bar:SetScript("OnUpdate", function(self, elapsed)
    local v = self:GetValue()
    local nv = v + (self.target - v) * math.min(1, elapsed * 5)
    if math.abs(nv - self.target) < 0.001 then nv = self.target end
    self:SetValue(nv)
  end)
  numText = bar:CreateFontString(nil, "OVERLAY")
  Font(numText, 30, "THICKOUTLINE")
  numText:SetPoint("CENTER")

  turnText = frame:CreateFontString(nil, "OVERLAY")
  Font(turnText, 16)
  turnText:SetPoint("TOP", bar, "BOTTOM", 0, -10)

  rollBtn = CreateFrame("Button", "DownToOneRollButton", frame, "UIPanelButtonTemplate")
  rollBtn:SetSize(180, 34)
  rollBtn:SetPoint("TOP", turnText, "BOTTOM", 0, -8)
  rollBtn:SetScript("OnClick", function()
    if ns.LobbyClick and ns.LobbyClick() then return end
    ns.RollMine()
  end)
  -- The second button: Cancel, Leave or Decline, depending on what the lobby shows.
  local alt = CreateFrame("Button", "DownToOneAltButton", frame, "UIPanelButtonTemplate")
  alt:SetSize(90, 24)
  alt:SetPoint("LEFT", rollBtn, "RIGHT", 10, 0)
  alt:SetScript("OnClick", function() if ns.LobbyAlt then ns.LobbyAlt() end end)
  alt:Hide()

  -- What shows when no game is running: ways to start one. Lobby.lua adds the group and duel buttons.
  idle = CreateFrame("Frame", nil, frame)
  idle:SetPoint("BOTTOMLEFT", 16, 12)
  idle:SetSize(W - 32, 26)
  local practice = CreateFrame("Button", nil, idle, "UIPanelButtonTemplate")
  practice:SetSize(100, 24)
  practice:SetPoint("LEFT")
  practice:SetText("Practice")
  practice:SetScript("OnClick", function() ns.StartPractice() end)
  local group = CreateFrame("Button", nil, idle, "UIPanelButtonTemplate")
  group:SetSize(130, 24)
  group:SetPoint("LEFT", practice, "RIGHT", 8, 0)
  group:SetText("Group deathroll")
  group:SetScript("OnClick", function() if ns.OpenGroupLobby then ns.OpenGroupLobby() end end)
  local duel = CreateFrame("Button", nil, idle, "UIPanelButtonTemplate")
  duel:SetSize(110, 24)
  duel:SetPoint("LEFT", group, "RIGHT", 8, 0)
  duel:SetText("Duel target")
  duel:SetScript("OnClick", function() if ns.ChallengeDuel then ns.ChallengeDuel("target") end end)
  ns.UI.idle, ns.UI.frame = idle, frame
  ns.UI.w = { head = headText, turn = turnText, roll = rollBtn, alt = alt, rows = rows, idle = idle,
    layout = LayoutRows, number = ShowNumber }
  ShowNumber(ns.db.start, ns.db.start)
end

-- One click, one roll: the range is the game's current number.
-- One roll per turn: a roll already sent (its line not back from the server yet) blocks another,
-- so a double click or a late auto-roll can't roll twice.
function ns.RollMine()
  local g = ns.game
  if not (g and g:IsMyTurn(Me())) or revealing then return end
  -- (A roll whose line never comes back, or that the game didn't count, frees the button after 3 s.)
  if g.sentAt == #g.history and GetTime() - (g.sentTime or 0) < 3 then return end
  g.sentAt, g.sentTime = #g.history, GetTime()
  RandomRoll(1, g.max)
end

function ns.StartGame(g)
  ns.game = g
  wipe(queue)
  revealing = false
  if not frame then Create() end
  frame:SetScript("OnUpdate", nil)
  ShowNumber(g.start, g.start)
  frame:Show()
  ns.UI.Refresh()
  ns.Fire("GAME_START", g)
  ns.UI.MaybeAutoRoll()
  Sound("READY_CHECK")
end

function ns.StartPractice(start)
  ns.StartGame(ns.Game.New({ kind = "solo", start = start or ns.db.start, players = { Me() } }))
end

function ns.UI.Show()
  if not frame then Create() end
  frame:Show()
  ns.UI.Refresh()
end

function ns.ToggleWindow()
  if not frame then Create() end
  frame:SetShown(not frame:IsShown())
  ns.UI.Refresh()
end

ns.On("ROLL", function(g, ev)
  if g ~= ns.game then return end
  queue[#queue + 1] = { g = g, ev = ev, steps = g:Reaction(ev, Me()) }
  if not frame then Create() end
  frame:Show()
  ns.UI.Pump()
end)

ns.commands.roll = { function() ns.RollMine() end, "roll your turn (also a keybinding)" }
ns.commands.practice = { function(rest) ns.StartPractice(tonumber(rest)) end, "practice alone: roll down to 1" }

BINDING_HEADER_DOWNTOONE = "Down to One"
BINDING_NAME_DOWNTOONE_ROLL = "Roll my turn"
