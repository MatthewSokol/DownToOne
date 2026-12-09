-- Stakes: who pays whom when a game ends, buy-ins for elimination pots, a ledger of what's still
-- owed, and one-click payments. Each click does one thing: open the trade, or put the gold in.
-- The player always presses Trade themselves; the addon never accepts a trade.
local ADDON, ns = ...

local function Me() return ns.Me() end
local trade -- the open trade: { with = short name, mine = copper, theirs = copper }

ns.dues = {} -- what I still have to pay: { to = name, amount = copper, why = "..." }, in order

local function Ledger()
  ns.db.ledger = ns.db.ledger or {}
  return ns.db.ledger
end
-- ledger[name] > 0: they owe me; < 0: I owe them.
local function Book(name, amount)
  local l = Ledger()
  l[name] = (l[name] or 0) + amount
  if l[name] == 0 then l[name] = nil end
end
ns.Book = Book

local function Due(to, amount, why)
  ns.dues[#ns.dues + 1] = { to = to, amount = amount, why = why }
end

local function Contains(list, name)
  for _, p in ipairs(list or {}) do if p == name then return true end end
end

-- When a game with a stake ends: duel and first-to-1 losers pay each winner the stake; in a life roll,
-- everyone the winner beat pays them the stake; in an
-- elimination game the host, who holds the buy-ins, pays the pot to the winner.
ns.On("GAME_OVER", function(g, ev)
  local me = Me()
  if g.stake <= 0 or g.kind == "solo" or not g:IsIn(me) then return end
  if g.mode == "life" then
    -- A life roll: everyone the winner beat pays them the stake.
    local winner = ev.winners[1]
    if winner == me then
      for _, l in ipairs(ev.losers or {}) do Book(l, g.stake) end
    elseif Contains(ev.losers, me) then
      Book(winner, -g.stake)
      Due(winner, g.stake, "life roll")
    end
  elseif g.mode == "elim" then
    local winner, pot = ev.winners[1], g.stake * #g.players
    if g.host == me and winner ~= me then
      Book(winner, -pot)
      Due(winner, pot, "the pot")
    elseif winner == me and g.host ~= me then
      Book(g.host, pot)
    end
  elseif ev.loser == me then
    for _, w in ipairs(ev.winners) do
      Book(w, -g.stake)
      Due(w, g.stake, "you lost")
    end
  elseif Contains(ev.winners, me) then
    Book(ev.loser, g.stake)
  end
  ns.UI.Refresh()
end)

-- A guest in an elimination lobby with a stake owes the host the buy-in until it arrives.
local function BuyInDue()
  local L = ns.lobby
  if L and L.mode == "elim" and L.stake > 0 and L.host ~= Me() and Contains(L.players, Me())
    and not (L.paid and (L.paid[Me()] or 0) >= L.stake) and not L.myPaid then
    return { to = L.host, amount = L.stake, why = "buy-in" }
  end
end

local function FirstDue()
  return BuyInDue() or ns.dues[1]
end

-- The unit to trade with: the target, focus or a group member with that name.
local function UnitFor(name)
  local units = { "target", "focus" }
  for i = 1, 4 do units[#units + 1] = "party" .. i end
  for i = 1, 40 do units[#units + 1] = "raid" .. i end
  for _, u in ipairs(units) do
    if UnitExists(u) and ns.ShortName(UnitName(u)) == name then return u end
  end
end

-- The game forbids addons from setting a trade's gold (SetTradeMoney is protected, even on a click), so
-- the addon puts the cursor in the trade window's gold box and says what to type; the player types it.
local function FocusGold(d)
  local box = _G.TradePlayerInputMoneyFrameGold
  if box and box.SetFocus then box:SetFocus() end
  ns.Print("type |cffffd100%s|r in the trade window's money boxes, then press Trade.", ns.MoneyText(d.amount))
end

function ns.PayLabel(d)
  if trade and trade.with == d.to then
    if trade.mine >= d.amount then return ns.MoneyText(d.amount) .. " is in: press Trade" end
    return "Type " .. ns.MoneyText(d.amount) .. " in the trade"
  end
  return "Open trade with " .. ns.Display(d.to)
end

-- One step of paying `d`: open the trade, or (when it's open with them) point at the gold box.
function ns.PayStep(d)
  d = d or FirstDue()
  if not d then return ns.Print("you don't owe anyone.") end
  if trade and trade.with == d.to then
    return FocusGold(d)
  end
  local unit = UnitFor(d.to)
  if not unit then
    return ns.Print("target %s (stand close), then click again. Or right-click their portrait → Trade.", ns.Display(d.to))
  end
  InitiateTrade(unit)
end

-- A finished trade: money that went out pays my dues; money in pays a buy-in or what they owed me.
local function Completed(t)
  local me = Me()
  if t.mine > 0 then
    local left = t.mine
    local L = ns.lobby
    local buy = BuyInDue()
    if buy and buy.to == t.with and left >= buy.amount then
      L.myPaid, left = true, left - buy.amount
      ns.Log("basic", "buy-in paid to %s", t.with)
    end
    local i = 1
    while left > 0 and i <= #ns.dues do
      local d = ns.dues[i]
      if d.to == t.with then
        local part = math.min(left, d.amount)
        d.amount, left = d.amount - part, left - part
        Book(t.with, part)
        if d.amount <= 0 then table.remove(ns.dues, i) else i = i + 1 end
        ns.Log("basic", "paid %s %s", t.with, ns.MoneyText(part))
      else
        i = i + 1
      end
    end
  end
  if t.theirs > 0 then
    local L = ns.lobby
    if L and L.host == me and L.mode == "elim" and Contains(L.players, t.with) then
      L.paid = L.paid or {}
      L.paid[t.with] = (L.paid[t.with] or 0) + t.theirs
      ns.Print("%s paid the %s buy-in.", ns.Display(t.with), ns.MoneyText(t.theirs))
      ns.SendRoster(L)
    elseif (Ledger()[t.with] or 0) > 0 then
      local part = math.min(t.theirs, Ledger()[t.with])
      Book(t.with, -part)
      ns.Print("%s paid you %s.", ns.Display(t.with), ns.MoneyText(part))
    end
  end
  ns.UI.Refresh()
  if ns.RefreshLedger then ns.RefreshLedger() end
end

-- The trade window gets a button too: the second way to put the gold in.
local tradeBtn
local function TradeButton()
  if not TradeFrame then return end
  if not tradeBtn then
    tradeBtn = CreateFrame("Button", "DownToOneTradeButton", TradeFrame, "UIPanelButtonTemplate")
    tradeBtn:SetSize(200, 24)
    tradeBtn:SetPoint("TOP", TradeFrame, "BOTTOM", 0, -4)
    tradeBtn:SetScript("OnClick", function() ns.PayStep(tradeBtn.due) end)
  end
  local d = FirstDue()
  if trade and d and d.to == trade.with then
    tradeBtn.due = d
    tradeBtn:SetText("Down to One: " .. ns.PayLabel(d))
    tradeBtn:Show()
  else
    tradeBtn:Hide()
  end
end

local f = CreateFrame("Frame")
for _, e in ipairs({ "TRADE_SHOW", "TRADE_CLOSED", "TRADE_MONEY_CHANGED", "TRADE_ACCEPT_UPDATE", "UI_INFO_MESSAGE",
  "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN" }) do f:RegisterEvent(e) end
f:SetScript("OnEvent", function(_, event, a1, a2)
  if event == "TRADE_SHOW" then
    trade = { with = ns.ShortName(UnitName("NPC")), mine = 0, theirs = 0 }
    TradeButton()
    -- A trade with someone you owe: the cursor goes to the gold box, ready for the amount.
    local d = FirstDue()
    if d and d.to == trade.with then FocusGold(d) end
    ns.UI.Refresh()
  elseif event == "TRADE_MONEY_CHANGED" or event == "TRADE_ACCEPT_UPDATE" then
    if trade then
      trade.mine, trade.theirs = GetPlayerTradeMoney(), GetTargetTradeMoney()
      TradeButton()
      ns.UI.Refresh()
    end
  elseif event == "UI_INFO_MESSAGE" then
    if trade and a2 == ERR_TRADE_COMPLETE then
      local t = trade
      trade = nil
      Completed(t)
    end
  elseif event == "TRADE_CLOSED" then
    -- "Trade complete" can arrive just after the window closes: keep the trade a moment.
    local t = trade
    C_Timer.After(1, function() if trade == t then trade = nil; ns.UI.Refresh() end end)
    if tradeBtn then tradeBtn:Hide() end
  elseif (event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN") and a1 == ADDON then
    ns.Print("the game blocked %s: open the trade yourself (right-click their portrait → Trade) and type the gold in.", tostring(a2))
  end
end)

-- The window: after a game you lost, it shows who you owe and the pay button. In an elimination
-- lobby, the host sees who has paid the buy-in and guests get a Pay buy-in button.
local baseView, baseClick, baseAlt = ns.LobbyView, ns.LobbyClick, ns.LobbyAlt

function ns.LobbyMark(L, name)
  if L.mode ~= "elim" or L.stake <= 0 or name == L.host then return "" end
  if L.paid and (L.paid[name] or 0) >= L.stake then return "  |cff40ff40paid|r" end
  return "  |cffff8040owes " .. ns.MoneyText(L.stake) .. "|r"
end

function ns.CanStart(L)
  if L.mode ~= "elim" or L.stake <= 0 or L.force then return true end
  local unpaid = {}
  for _, name in ipairs(L.players) do
    if name ~= L.host and not (L.paid and (L.paid[name] or 0) >= L.stake) then unpaid[#unpaid + 1] = name end
  end
  if #unpaid == 0 then return true end
  ns.Print("waiting for buy-ins from %s. Type /dto start anyway to start without them.", ns.DisplayList(unpaid))
  return false
end

ns.LobbyView = function(w)
  if not ns.incoming and not ns.lobby and ns.dues[1] then
    local d = ns.dues[1]
    w.idle:Hide()
    w.layout(nil)
    w.head:SetText("You owe " .. ns.Display(d.to) .. " " .. ns.MoneyText(d.amount) .. " (" .. d.why .. ")")
    w.turn:SetText("Click to open the trade, click again for the gold, then press Trade.")
    w.roll:SetText(ns.PayLabel(d))
    w.roll:Enable()
    w.alt:SetText("Later")
    w.alt:Show()
    return true
  end
  local shown = baseView(w)
  local buy = BuyInDue()
  if shown and buy then
    w.roll:SetText("Pay buy-in: " .. ns.PayLabel(buy))
    w.roll:Enable()
  end
  return shown
end

ns.LobbyClick = function()
  if not ns.incoming and not ns.lobby and ns.dues[1] then ns.PayStep(ns.dues[1]) return true end
  local buy = BuyInDue()
  if buy then ns.PayStep(buy) return true end
  return baseClick()
end

ns.LobbyAlt = function()
  if not ns.incoming and not ns.lobby and ns.dues[1] then
    ns.Print("it's in your ledger (/dto ledger). /dto pay picks it up again.")
    ns.laterDues = ns.dues
    ns.dues = {}
    return ns.UI.Refresh()
  end
  return baseAlt()
end

ns.commands.pay = { function()
  if not FirstDue() and ns.laterDues then ns.dues, ns.laterDues = ns.laterDues, nil end
  ns.PayStep()
  ns.UI.Show()
end, "pay what you owe: opens the trade, then puts the gold in" }
ns.commands.ledger = { function()
  local any
  for name, amount in pairs(Ledger()) do
    any = true
    if amount > 0 then ns.Print("%s owes you %s", ns.Display(name), ns.MoneyText(amount))
    else ns.Print("you owe %s %s", ns.Display(name), ns.MoneyText(-amount)) end
  end
  if not any then ns.Print("nobody owes anybody.") end
end, "who owes whom (the Ledger button lists it with Forgive buttons)" }
ns.commands.forgive = { function(name)
  if name == "" then return ns.Print("use /dto forgive <name> to clear what they owe you or you owe them.") end
  name = ns.ShortName(name) or name -- "Name Surname" or "Name-Realm" both find the entry
  if ns.Forgive then return ns.Forgive(name) end
  Ledger()[name] = nil
  ns.Print("cleared %s from the ledger.", name)
end, "clear a name from the ledger" }

-- "/dto start anyway" starts an elimination lobby before every buy-in has arrived.
local start = ns.commands.start[1]
ns.commands.start[1] = function(rest)
  if rest == "anyway" and ns.lobby then ns.lobby.force = true end
  start(rest)
end
