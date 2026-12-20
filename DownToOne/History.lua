-- History: every game I finish (not practice, not the tour) is kept with its result and the gold it moved,
-- and a window sums it up side by side: this session, this week, this month and all time, with the latest
-- games below. All time lives in running totals, so pruning old games (past ~62 days) loses nothing.
local _, ns = ...

local KEEP_SECONDS = 62 * 86400
local RECENT = 8
local DAY = 86400

local function Me() return ns.Me() end
local function Contains(list, name)
  for _, p in ipairs(list or {}) do if p == name then return true end end
end

local function Store()
  local db = ns.db
  db.history = db.history or {}
  db.historyTotals = db.historyTotals or { games = 0, won = 0, lost = 0, gold = 0, paid = 0 }
  return db.history, db.historyTotals
end

-- My result in a finished game: won or not, and the gold it moved for me (+ I collect, - I pay).
function ns.HistoryResult(g, ev)
  local me, stake = Me(), g.stake or 0
  local won, net
  if g.mode == "life" then
    won = ev.winners and ev.winners[1] == me
    net = won and stake * #(ev.losers or {}) or -stake
  elseif g.mode == "elim" then
    won = ev.winners and ev.winners[1] == me
    net = won and stake * (#g.players - 1) or -stake
  else
    won = ev.loser ~= me and Contains(ev.winners, me) or false
    net = won and stake or -stake * #(ev.winners or {})
  end
  return won, net
end

local function Add(t, won, net)
  t.games = t.games + 1
  if won then t.won = t.won + 1 else t.lost = t.lost + 1 end
  if net > 0 then t.gold = t.gold + net elseif net < 0 then t.paid = t.paid - net end
end

function ns.RecordGame(g, ev)
  local me = Me()
  if g.kind == "solo" or g.demo or not g:IsIn(me) then return end
  local list, totals = Store()
  local won, net = ns.HistoryResult(g, ev)
  local vs = {}
  for _, p in ipairs(g.players) do if p ~= me then vs[#vs + 1] = p end end
  list[#list + 1] = { t = time(), kind = g.kind, mode = g.mode, stake = g.stake, won = won, net = net, vs = vs }
  Add(totals, won, net)
  local cutoff = time() - KEEP_SECONDS
  while list[1] and list[1].t < cutoff do table.remove(list, 1) end
  if ns.RefreshHistory then C_Timer.After(0, ns.RefreshHistory) end
end
ns.On("GAME_OVER", ns.RecordGame)

-- When each period starts: the session at login, the week on Monday 00:00, the month on the 1st.
local function Starts(now)
  local d = date("*t", now)
  local midnight = now - (d.hour * 3600 + d.min * 60 + d.sec)
  local weekday = (d.wday + 5) % 7 -- Monday 0 ... Sunday 6
  return { session = ns.db.sessionStart or now, week = midnight - weekday * DAY,
    month = midnight - (d.day - 1) * DAY }
end

-- The four summaries: { session, week, month, all }, each { games, won, lost, gold, paid }.
function ns.HistorySummary(now)
  now = now or time()
  local list, totals = Store()
  local s = Starts(now)
  local out = {}
  for _, k in ipairs({ "session", "week", "month" }) do
    local t = { games = 0, won = 0, lost = 0, gold = 0, paid = 0 }
    for _, e in ipairs(list) do if e.t >= s[k] then Add(t, e.won, e.net) end end
    out[k] = t
  end
  out.all = totals
  return out
end

-- A new session starts at login, not at /reload.
local boot = CreateFrame("Frame")
boot:RegisterEvent("PLAYER_ENTERING_WORLD")
boot:SetScript("OnEvent", function(self, _, isLogin, isReload)
  self:UnregisterEvent("PLAYER_ENTERING_WORLD")
  if isLogin or not isReload or not ns.db.sessionStart then ns.db.sessionStart = time() end
end)

-- The window -------------------------------------------------------------------------------------------
local COLS = { { "session", "Session" }, { "week", "This week" }, { "month", "This month" }, { "all", "All time" } }
local ROWS = { "Games", "Won", "Lost", "Win rate", "Gold won", "Gold paid", "Net" }
local frame, cells, recent, none = nil, {}, {}, nil

local function Net(copper)
  if copper > 0 then return "|cff40ff40+" .. ns.MoneyText(copper) .. "|r" end
  if copper < 0 then return "|cffff6040-" .. ns.MoneyText(-copper) .. "|r" end
  return "0"
end

local function Values(t)
  return { tostring(t.games), tostring(t.won), tostring(t.lost),
    t.games > 0 and (math.floor(t.won * 100 / t.games + 0.5) .. "%") or "-",
    ns.MoneyText(t.gold), ns.MoneyText(t.paid), Net(t.gold - t.paid) }
end

local function GameLine(e)
  local names = {}
  for i, p in ipairs(e.vs or {}) do
    if i > 2 then names[#names + 1] = "+" .. (#e.vs - 2) break end
    names[#names + 1] = ns.Display(p)
  end
  local what = e.mode == "life" and "Life roll" or e.kind == "duel" and "Duel" or e.mode == "elim" and "Elimination" or "Group"
  return ("%s  %s with %s  %s  %s"):format(date("%b %d %H:%M", e.t), what, table.concat(names, ", "),
    e.won and "|cff40ff40won|r" or "|cffff6040lost|r", (e.stake or 0) > 0 and Net(e.net) or "for fun")
end

function ns.RefreshHistory()
  if not (frame and frame:IsShown()) then return end
  local sum = ns.HistorySummary()
  for c, col in ipairs(COLS) do
    local v = Values(sum[col[1]])
    for r = 1, #ROWS do cells[r][c]:SetText(v[r]) end
  end
  local list = Store()
  none:SetShown(#list == 0)
  for i = 1, RECENT do
    local e = list[#list - i + 1]
    recent[i]:SetText(e and GameLine(e) or "")
  end
end

local function Create()
  frame = CreateFrame("Frame", "DownToOneHistoryFrame", UIParent, "BackdropTemplate")
  frame:SetSize(470, 200 + #ROWS * 18 + RECENT * 16)
  frame:SetPoint("CENTER", UIParent, "CENTER", -260, 80)
  frame:SetFrameStrata("HIGH")
  frame:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
  frame:SetBackdropColor(0.04, 0.06, 0.04, 0.92)
  frame:SetBackdropBorderColor(0.5, 1, 0.25, 0.9)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  frame:SetClampedToScreen(true)
  frame:Hide()
  tinsert(UISpecialFrames, "DownToOneHistoryFrame")
  local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 14, -12)
  title:SetText("|cff7fff3fDown to One|r history")
  local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -2, -2)

  local LEFT, COLW, TOP = 14, 88, -44
  for c, col in ipairs(COLS) do
    local h = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    h:SetPoint("TOPRIGHT", frame, "TOPLEFT", LEFT + 90 + c * COLW, TOP)
    h:SetText(col[2])
  end
  for r, label in ipairs(ROWS) do
    local y = TOP - 4 - r * 18
    local l = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    l:SetPoint("TOPLEFT", LEFT, y)
    l:SetText(label)
    cells[r] = {}
    for c = 1, #COLS do
      local v = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      v:SetPoint("TOPRIGHT", frame, "TOPLEFT", LEFT + 90 + c * COLW, y)
      cells[r][c] = v
    end
  end
  local y = TOP - 16 - (#ROWS + 1) * 18
  local head = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  head:SetPoint("TOPLEFT", LEFT, y)
  head:SetText("Latest games")
  none = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  none:SetPoint("TOPLEFT", LEFT, y - 20)
  none:SetText("No games yet: duels and group games you finish show here (practice doesn't count).")
  for i = 1, RECENT do
    local fs = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("TOPLEFT", LEFT, y - 4 - i * 16)
    fs:SetJustifyH("LEFT")
    recent[i] = fs
  end
end

function ns.ToggleHistory()
  if not frame then Create() end
  frame:SetShown(not frame:IsShown())
  ns.RefreshHistory()
end

function ns.ShowHistory()
  if not frame then Create() end
  frame:Show()
  ns.RefreshHistory()
end

ns.commands.history = { function(rest)
  if (rest or ""):lower() == "chat" then
    local sum = ns.HistorySummary()
    for _, col in ipairs(COLS) do
      local t = sum[col[1]]
      ns.Print("%s: %d games, %d won, %d lost, net %s", col[2], t.games, t.won, t.lost, Net(t.gold - t.paid))
    end
    return
  end
  ns.ToggleHistory()
end, "your games this session, week, month and all time (history chat prints it)" }
