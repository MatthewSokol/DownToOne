-- The deathroll window: the ladder of bars (Bars.lua), the current number, the players, and the Roll
-- button. Every roll adds a bar that spins first (the suspense), then shrinks, and the screen reacts.
local _, ns = ...

local W, H = 460, 520
local ROWS_TOP = -(60 + ns.Bars.HEIGHT + 122) -- the player list sits under the Roll button
local frame, wagerText, wagerSub, numText, headText, turnText, rollBtn, idle
local rows = {}
local queue, revealing = {}, false
ns.UI = {}

local function Me() return ns.Me() end

local function Sound(key)
  local id = SOUNDKIT and SOUNDKIT[key]
  if id and ns.db and ns.db.sound then PlaySound(id, "Master") end
end
ns.Sound = Sound

local function Font(fs, size, flags)
  fs:SetFont(STANDARD_TEXT_FONT, size, flags or "OUTLINE")
end

-- The wager, shown big at the top right: what each player puts in, and what it comes to.
function ns.WagerLine(stake, mode, n)
  if not stake or stake <= 0 then return "For fun", "no wager" end
  local main = "WAGER " .. ns.MoneyText(stake)
  if mode == "elim" then return main, "each · pot " .. ns.MoneyText(stake * n) end
  if mode == "life" then return main, "each · winner takes " .. ns.MoneyText(stake * math.max(1, n - 1)) end
  return main, "each · the loser pays everyone"
end

local function ShowWager(stake, mode, n)
  if not wagerText then return end
  local main, sub = ns.WagerLine(stake, mode, n)
  wagerText:SetText(main)
  wagerSub:SetText(sub)
end

local function GameTitle(g)
  local stake = ""
  local life = g.mode == "life"
  if g.kind == "solo" then return (life and "Practice life roll" or "Practice") .. " from " .. g.start end
  if g.kind == "duel" then
    local other = g.players[1] == Me() and g.players[2] or g.players[1]
    return (life and "Life roll duel" or "Duel") .. " vs " .. ns.Display(other) .. stake
  end
  local mode = (g.mode == "elim" and "Elimination") or (life and "Life roll: first to 1 wins") or "First to 1 loses"
  local pot = g.mode == "elim" and g.stake > 0 and ("  ·  pot " .. ns.MoneyText(g.stake * #g.players)) or stake
  return "Group  ·  " .. mode .. pot
end

-- Player rows: up to 5 per column, as many columns as the group needs.
local function LayoutRows(g)
  local n = g and #g.players or 0
  local cols = math.max(1, math.ceil(n / 5))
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
        local c, line = math.floor((i - 1) / 5), (i - 1) % 5
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", frame, "TOPLEFT", 20 + c * colW, ROWS_TOP - line * 14)
        r:SetWidth(colW - 6)
        r:Show()
      else
        r:Hide()
      end
    end
  end
end

-- What the screen has revealed so far: the engine runs ahead of the spin and the countdown, so while
-- rolls are still being revealed the player list shows only revealed rolls and knockouts.
local shown = { last = {}, out = {} }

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
  -- An incoming challenge shows even during a game (accepting it leaves that game).
  if ns.LobbyView and not (g and busy) and (ns.incoming or not (g and g.state == "playing"))
    and ns.LobbyView(ns.UI.w) then return end
  ns.UI.w.alt:Hide()
  idle:SetShown((not g or g.state ~= "playing") and not busy)
  if not g then
    ShowWager(0)
    headText:SetText("No game running")
    turnText:SetText("Right-click a portrait to start one")
    rollBtn:Disable()
    rollBtn:SetText("Roll")
    LayoutRows(nil)
    return
  end
  headText:SetText(GameTitle(g))
  ShowWager(g.kind ~= "solo" and g.stake or 0, g.mode, #g.players)
  LayoutRows(g)
  local who = g:Expect()
  for i, name in ipairs(g.players) do
    local last; if busy then last = shown.last[name] else last = LastRoll(g, name) end
    local text = ns.Display(name) .. (last and ("  " .. last) or "")
    if (busy and shown.out[name]) or (not busy and g.out[name]) then
      text = "|cff777777" .. text .. "  (out)|r"
    elseif g.state == "playing" and name == who and not revealing then
      text = "|cffffd100> " .. text .. "|r"
    end
    rows[i]:SetText(text)
  end
  local mine = g:IsMyTurn(Me()) and not revealing
  rollBtn:SetEnabled(mine)
  -- My challenge that nobody has accepted yet can be withdrawn.
  if ns.ChallengePending and ns.ChallengePending() == g then
    ns.UI.w.alt:SetText("Cancel")
    ns.UI.w.alt:Show()
  end
  -- A game that can't go on (someone offline, gone or not rolling) can be ended: nobody pays.
  local trouble = g.state == "playing" and not busy and ns.GameTrouble and ns.GameTrouble()
  if trouble then
    ns.UI.w.alt:SetText("End game")
    ns.UI.w.alt:Show()
  end
  if busy then rollBtn:SetText("Rolling...")
  else rollBtn:SetText(g.state == "playing" and ("Roll 1-" .. g.max) or "Game over") end
  if revealing then
    turnText:SetText("...")
  elseif g.state == "cancelled" then
    turnText:SetText(g.why or "Cancelled")
  elseif g.state ~= "playing" then
    turnText:SetText("Game over")
  elseif g.waiting and #g.history == 0 then
    turnText:SetText("Waiting for " .. ns.Display(g.players[1]) .. " to roll " .. g.start .. "...")
  elseif mine then
    turnText:SetText("|cff7fff3fYOUR TURN|r")
  elseif trouble then
    turnText:SetText(trouble .. ". Wait, or End game (nobody pays).")
  else
    turnText:SetText((who and ns.Display(who) or "Anyone") .. " is rolling...")
  end
end

-- The big number under the ladder: the range of the next roll, red near the end.
local function ShowNumber(n)
  ns.UI.shownMax = n
  numText:SetText(n)
  if n <= 10 then numText:SetTextColor(1, 0.3, 0.3) else numText:SetTextColor(1, 1, 1) end
end

-- The final countdown: for rolls from 10 or less, a big 3 · 2 · 1 instead of the spin, each beat louder
-- and bigger, then the reveal. Players in the game also get it as a pull timer in the middle of the screen.
local COUNT_BEAT = 1.0
local COUNT_SOUNDS = { "UI_BATTLEGROUND_COUNTDOWN_TIMER", "UI_BATTLEGROUND_COUNTDOWN_TIMER", "RAID_WARNING" }
local function Countdown(life, done, entry, pullTimer)
  local t, shown = 0, 0
  frame:SetScript("OnUpdate", function(_, elapsed)
    t = t + elapsed
    local beat = math.floor(t / COUNT_BEAT) + 1
    if beat > 3 then
      frame:SetScript("OnUpdate", nil)
      numText:SetFont(STANDARD_TEXT_FONT, 30, "THICKOUTLINE")
      return done()
    end
    if beat ~= shown then
      shown = beat
      local n = 4 - beat
      numText:SetFont(STANDARD_TEXT_FONT, 30 + beat * 10, "THICKOUTLINE")
      if life then numText:SetTextColor(0.3, 1, 0.35) else numText:SetTextColor(1, 0.25, 0.2) end
      numText:SetText(n)
      if entry then ns.Bars.Set(entry, { text = n .. "..." }) end
      if pullTimer and ns.PullTimer then ns.PullTimer(n, life) end
      Sound(COUNT_SOUNDS[beat])
    end
  end)
end
ns.UI.COUNTDOWN_FROM = 10

-- The spin: random numbers that slow down, ticking, before the real roll appears.
local function Spin(max, duration, done, entry)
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
      local v = math.random(1, math.max(1, max))
      numText:SetText(v)
      if entry then ns.Bars.Set(entry, { text = tostring(v) }) end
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
  local g, ev, e = item.g, item.ev, item.entry
  shown.last[ev.player] = ev.roll
  if ev.result ~= "survive" and ev.result ~= "win" then shown.out[ev.player] = true end
  ns.UI.Refresh() -- the list catches up with the reveal, not after the hold
  if ev.result == "survive" then
    ShowNumber(ev.roll)
    ns.Bars.Set(e, { value = ev.roll, pending = false, text = false })
  elseif ev.result == "win" then
    numText:SetText(1)
    numText:SetTextColor(0.3, 1, 0.35)
    ns.Bars.Set(e, { value = 1, won = true, pending = false, text = false })
  else
    numText:SetText(1)
    numText:SetTextColor(1, 0.2, 0.2)
    ns.Bars.Set(e, { value = 1, out = true, pending = false, text = false })
  end
  if ns.React then ns.React(item.steps, g, ev) end
  local hold = ns.db.fast and 0.2 or (ev.result == "survive" and 0.5 or 1.6)
  C_Timer.After(hold, function()
    if ev.reset then
      ShowNumber(g.start)
      ns.Bars.Add("Back to " .. g.start, g.start, { reset = true })
    end
    Finish()
  end)
end

-- True while rolls are still being revealed (the engine is ahead of the screen).
function ns.UI.Busy() return revealing or #queue > 0 end

function ns.UI.Pump()
  if revealing or #queue == 0 then return end
  local item = table.remove(queue, 1)
  revealing = true
  ns.UI.Refresh()
  local max = item.ev.max
  -- The new bar starts as wide as the one above it, then shrinks to the roll when it's revealed.
  item.entry = ns.Bars.Add(ns.Display(item.ev.player), max, { pending = true })
  if not ns.db.fast and max <= ns.UI.COUNTDOWN_FROM then
    return Countdown(item.g.mode == "life", function() Reveal(item) end, item.entry, item.g:IsIn(Me()))
  end
  local duration = ns.db.fast and 0 or (max <= 20 and 2.4 or 1.4)
  Spin(max, duration, function() Reveal(item) end, item.entry)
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
  wagerText = frame:CreateFontString(nil, "OVERLAY")
  Font(wagerText, 20, "THICKOUTLINE")
  wagerText:SetTextColor(1, 0.82, 0.1)
  wagerText:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -34, -10)
  wagerSub = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  wagerSub:SetPoint("TOPRIGHT", wagerText, "BOTTOMRIGHT", 0, -2)

  local ladder = ns.Bars.Create(frame, W - 40)
  ladder:SetPoint("TOP", frame, "TOP", 0, -60)
  numText = frame:CreateFontString(nil, "OVERLAY")
  Font(numText, 30, "THICKOUTLINE")
  numText:SetPoint("TOP", ladder, "BOTTOM", 0, -8)

  turnText = frame:CreateFontString(nil, "OVERLAY")
  Font(turnText, 16)
  turnText:SetPoint("TOP", numText, "BOTTOM", 0, -6)
  turnText:SetWidth(W - 40) -- long lines wrap instead of running past the window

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
  local ledger = CreateFrame("Button", "DownToOneLedgerButton", idle, "UIPanelButtonTemplate")
  ledger:SetSize(64, 24)
  ledger:SetPoint("LEFT", duel, "RIGHT", 8, 0)
  ledger:SetText("Ledger")
  ledger:SetScript("OnClick", function() if ns.ToggleLedger then ns.ToggleLedger() end end)
  ns.UI.idle, ns.UI.frame = idle, frame
  ns.UI.num = numText
  ns.UI.w = { head = headText, turn = turnText, roll = rollBtn, alt = alt, rows = rows, idle = idle,
    layout = LayoutRows, number = function(n) ShowNumber(n); ns.Bars.Reset(n) end, wager = ShowWager }
  ShowNumber(ns.db.start)
  ns.Bars.Reset(ns.db.start)
end

-- One click, one roll: the range is the game's current number.
-- One roll per turn: a roll already sent (its line not back from the server yet) blocks another,
-- so a double click or a late auto-roll can't roll twice.
function ns.RollMine()
  if ns.demo then return ns.Demo.Roll() end -- the tour rolls made-up numbers; nothing reaches the server
  local g = ns.game
  if not (g and g:IsMyTurn(Me())) or revealing then return end
  -- (A roll whose line never comes back, or that the game didn't count, frees the button after 3 s.)
  if g.sentAt == #g.history and GetTime() - (g.sentTime or 0) < 3 then return end
  g.sentAt, g.sentTime = #g.history, GetTime()
  RandomRoll(1, g.max)
end

function ns.StartGame(g)
  ns.game = g
  shown = { last = {}, out = {} }
  wipe(queue)
  revealing = false
  if not frame then Create() end
  frame:SetScript("OnUpdate", nil)
  ShowNumber(g.start)
  ns.Bars.Reset(g.start, g.mode == "life")
  frame:Show()
  ns.UI.Refresh()
  ns.Fire("GAME_START", g)
  ns.UI.MaybeAutoRoll()
  Sound("READY_CHECK")
end

function ns.StartPractice(start, mode)
  if ns.DemoBlocks() then return end
  ns.StartGame(ns.Game.New({ kind = "solo", mode = mode, start = start or ns.db.start, players = { Me() } }))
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
ns.commands.practice = { function(rest)
  local life = rest:lower():find("life", 1, true) ~= nil
  ns.StartPractice(tonumber(rest:match("%d+")), life and "life" or nil)
end, "practice alone: roll down to 1 (add 'life' for a life roll)" }

BINDING_HEADER_DOWNTOONE = "Down to One"
BINDING_NAME_DOWNTOONE_ROLL = "Roll my turn"
