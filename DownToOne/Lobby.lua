-- Starting games with other players: group lobbies (host opens, players join, host starts) and duel
-- challenges (the challenged player accepts by rolling). Addon users stay in sync through addon
-- messages; players without the addon join by typing 1 in group chat and accept a duel with /roll.
-- Rolls never travel in addon messages: every client reads them from the server's roll lines.
local _, ns = ...

local PREFIX = "DownToOne"
local DUEL_TIMEOUT = 60
ns.DUEL_TIMEOUT = DUEL_TIMEOUT
local function Me() return ns.Me() end

local function GroupChannel()
  if IsInRaid() then return "RAID" end
  if IsInGroup() then return "PARTY" end
end

local function Send(msg, chan, target)
  if ns.demo then return end -- the demo tour sends nothing
  if C_ChatInfo and C_ChatInfo.SendAddonMessage then C_ChatInfo.SendAddonMessage(PREFIX, msg, chan, target) end
end

local function Say(msg, chan, target)
  if ns.demo then return end
  SendChatMessage(msg, chan, nil, target)
end

local function NewId() return tostring(math.random(100000, 999999)) end

local function Contains(list, name)
  for i, p in ipairs(list) do if p == name then return i end end
end

local function Busy()
  if ns.game and ns.game.state == "playing" then
    ns.Print("a game is already running. Finish it, or /dto cancel.")
    return true
  end
end

-- The game modes a message may carry; anything else reads as a plain deathroll.
local function ModeOf(s)
  return (s == "elim" or s == "life") and s or "first"
end
ns.ModeOf = ModeOf

-- What a game is, for chat and the window: the wager comes first, so everyone sees it before joining.
local function Describe(start, mode, stake)
  local game = (mode == "life" and "LIFE ROLL (first to 1 wins)") or (mode == "elim" and "DEATHROLL (elimination)")
    or "DEATHROLL (first to 1 loses)"
  local bet = stake > 0 and ("WAGER " .. ns.MoneyText(stake) .. " per person") or "for fun, no wager"
  return ("%s · %s · from %d"):format(bet, game, start)
end
ns.Describe = Describe

-- Group lobby ---------------------------------------------------------------------------------

-- The host opens a lobby; addon users see it with a Join button, others type 1 in group chat.
-- Without opts, the wager prompt asks the host for the game type, start and per-person wager first.
function ns.OpenGroupLobby(opts)
  if ns.DemoBlocks() then return end
  local chan = GroupChannel()
  if not chan then return ns.Print("you need a party or raid for a group deathroll. Try /dto practice.") end
  if Busy() then return end
  if not opts and ns.PromptGame then return ns.PromptGame({ kind = "group" }, ns.OpenGroupLobby) end
  local db = ns.db
  opts = opts or { start = db.start, mode = db.mode, stake = db.stake }
  ns.lobby = { id = NewId(), host = Me(), start = opts.start, mode = ModeOf(opts.mode), stake = opts.stake, players = { Me() }, chan = chan }
  local L = ns.lobby
  Send(("L:%s:%d:%s:%d:%s"):format(L.id, L.start, L.mode, L.stake, ns.MyFullName()), chan)
  Say(("Down to One: %s. Type 1 to join, -1 to leave!"):format(Describe(L.start, L.mode, L.stake)), chan)
  ns.Log("basic", "lobby open: %s", Describe(L.start, L.mode, L.stake))
  ns.UI.Show()
end

-- The host sends the roster; a "+" after a name means that player's buy-in arrived.
local function Roster(L)
  if L.host == Me() then
    local names = {}
    for i, name in ipairs(L.players) do
      names[i] = name .. ((L.paid and (L.paid[name] or 0) >= L.stake and L.stake > 0) and "+" or "")
    end
    Send(("R:%s:%s"):format(L.id, table.concat(names, ",")), L.chan)
  end
  ns.UI.Refresh()
end
ns.SendRoster = Roster

local function AddPlayer(L, name)
  if Contains(L.players, name) then return end
  L.players[#L.players + 1] = name
  ns.Log("basic", "%s joined", name)
  Roster(L)
end

local function RemovePlayer(L, name)
  local i = Contains(L.players, name)
  if not i or name == L.host then return end
  table.remove(L.players, i)
  Roster(L)
end

function ns.StartLobby()
  local L = ns.lobby
  if not L or L.host ~= Me() then return end
  if #L.players < 2 then return ns.Print("you need at least two players.") end
  if ns.CanStart and not ns.CanStart(L) then return end
  Send(("S:%s:%d:%s:%d:%s"):format(L.id, L.start, L.mode, L.stake, table.concat(L.players, ",")), L.chan)
  Say(("Down to One: rolling order %s. %s, /roll %d!"):format(ns.DisplayList(L.players, " > "), ns.Display(L.players[1]), L.start), L.chan)
  ns.lobby = nil
  ns.StartGame(ns.Game.New({ kind = "group", mode = L.mode, start = L.start, stake = L.stake, players = L.players,
    host = L.host, id = L.id }))
end

function ns.CancelLobby(quiet)
  local L = ns.lobby
  if not L then return end
  if L.host == Me() then
    Send("C:" .. L.id, L.chan)
    if not quiet then Say("Down to One: deathroll cancelled.", L.chan) end
  end
  ns.lobby = nil
  ns.UI.Refresh()
end

-- Duels ---------------------------------------------------------------------------------------

-- Full name for whispers (Name-Realm for other realms), short name for the game.
local function UnitFullName(unit)
  local name, realm = UnitName(unit)
  if not name then return end
  local own = GetRealmName and GetRealmName()
  return (realm and realm ~= "" and realm ~= own) and (name .. "-" .. realm) or name, ns.ShortName(name)
end

-- Challenge a unit (or a name from a chat menu). The challenged player rolls first: that roll accepts.
function ns.ChallengeDuel(unit, fullName, opts)
  if ns.DemoBlocks() then return end
  local full, short = fullName, fullName and ns.ShortName(fullName)
  if unit then
    if not UnitExists(unit) or not UnitIsPlayer(unit) or UnitIsUnit(unit, "player") then
      return ns.Print("target another player to challenge them.")
    end
    full, short = UnitFullName(unit)
  end
  if not short then return ns.Print("target another player to challenge them.") end
  if Busy() then return end
  if not opts and ns.PromptGame then
    return ns.PromptGame({ kind = "duel", target = short }, function(o) ns.ChallengeDuel(nil, full, o) end)
  end
  ns.CancelLobby(true)
  local db = ns.db
  opts = opts or { start = db.start, stake = db.stake, mode = db.duelMode }
  local g = ns.Game.New({ kind = "duel", mode = ModeOf(opts.mode), start = opts.start, stake = opts.stake,
    players = { short, Me() }, host = Me() })
  g.waiting, g.whisper, g.expires = true, full, GetTime() + DUEL_TIMEOUT
  ns.StartGame(g)
  Send(("D:%s:%d:%d:%s:%s"):format(g.id, g.start, g.stake, ns.MyFullName(), g.mode), "WHISPER", full)
  Say(("Down to One: duel? %s. /roll %d to accept."):format(Describe(g.start, g.mode, g.stake), g.start), "WHISPER", full)
  C_Timer.After(DUEL_TIMEOUT, function()
    if ns.ChallengePending() == g then ns.CancelChallenge(ns.Display(short) .. " didn't roll in time") end
  end)
end

-- My challenge that nobody has accepted yet (nil when there is none).
function ns.ChallengePending()
  local g = ns.game
  if g and g.waiting and g.host == Me() and g.state == "playing" and #g.history == 0 then return g end
end

-- Withdraw my challenge (the Cancel button, /dto cancel, or the timeout): the other player's prompt
-- goes away too, and a player without the addon gets a whisper.
function ns.CancelChallenge(why)
  local g = ns.ChallengePending()
  if not g then return end
  g.state, g.why = "cancelled", why or "Challenge cancelled"
  Send("N:" .. g.id, "WHISPER", g.whisper)
  Say("Down to One: duel cancelled.", "WHISPER", g.whisper)
  ns.UI.Refresh()
end

-- An incoming challenge from an addon user: the window offers Roll to accept, or Decline.
-- While I'm in another game the challenge still shows (it used to be turned down unseen, so a game stuck on
-- someone who logged out hid every new challenge). Accepting it leaves that game.
local function Incoming(from, id, start, stake, mode)
  local g = ns.game
  if g and g.state == "playing" then
    -- A new challenge from the player I'm in a duel with means they left that game: drop it.
    if g.kind == "duel" and Contains(g.players, ns.ShortName(from)) then
      g.state, g.why = "cancelled", ns.Display(ns.ShortName(from)) .. " started a new duel"
    else
      Send("B:" .. id, "WHISPER", from) -- tells the challenger I'm in a game but can see it
      ns.Print("%s challenges you to a duel (%s). Accepting leaves your current game.",
        ns.Display(ns.ShortName(from)), Describe(start, ModeOf(mode), stake))
    end
  end
  ns.incoming = { from = from, short = ns.ShortName(from), id = id, start = start, stake = stake, mode = ModeOf(mode),
    at = GetTime() }
  local c = ns.incoming
  ns.Sound("READY_CHECK")
  ns.UI.Show()
  C_Timer.After(DUEL_TIMEOUT, function()
    if ns.incoming == c then ns.incoming = nil; ns.UI.Refresh() end
  end)
end

-- Tells the other players' addons that I left a game (E:id): in the group for a group game, a whisper in a duel.
local function Notify(g, msg)
  if g.kind == "solo" or g.demo then return end
  if g.kind == "group" then
    local chan = GroupChannel()
    if chan then Send(msg, chan) end
  else
    local other
    for _, p in ipairs(g.players) do if p ~= Me() then other = p end end
    local to = g.whisper or other
    if to then Send(msg, "WHISPER", to) end
  end
end

-- Stop playing the current game (End game, /dto cancel, or accepting another duel). Nobody pays: stakes
-- only go on the ledger when a game finishes. Players with the addon see that I left.
function ns.LeaveGame(why)
  local g = ns.game
  if not (g and g.state == "playing") then return end
  Notify(g, "E:" .. g.id)
  g.state, g.why = "cancelled", why or "Game ended: nobody pays"
  ns.Log("basic", "left the game: %s", g.why)
  ns.UI.Refresh()
end

local function AcceptIncoming()
  if ns.DemoBlocks() then return end
  local c = ns.incoming
  ns.incoming = nil
  if not c then return end
  ns.LeaveGame("You left for a duel with " .. ns.Display(c.short))
  local g = ns.Game.New({ kind = "duel", mode = c.mode, start = c.start, stake = c.stake, players = { Me(), c.short },
    host = c.short, id = c.id })
  g.whisper = c.from
  ns.StartGame(g)
  g.sentAt, g.sentTime = 0, GetTime()
  RandomRoll(1, c.start) -- this click is the roll: rolling is accepting
end

local function DeclineIncoming()
  local c = ns.incoming
  ns.incoming = nil
  if c then Send("N:" .. c.id, "WHISPER", c.from) end
  ns.UI.Refresh()
end

-- Addon messages ------------------------------------------------------------------------------

local function Split(msg)
  local t = {}
  for part in (msg .. ":"):gmatch("([^:]*):") do t[#t + 1] = part end
  return t
end

local function OnAddonMessage(msg, chan, sender)
  local from = ns.ShortName(sender)
  ns.LearnName(sender)
  if from == Me() then return end
  local p = Split(msg)
  local kind, id = p[1], p[2]
  local L = ns.lobby
  -- The last field of L, J and D carries the sender's full name (with a surname, where there is one).
  local fullField = (kind == "L" and p[6]) or (kind == "J" and p[3]) or (kind == "D" and p[5])
  if fullField and ns.ShortName(fullField) == from then ns.LearnName(fullField) end
  if kind == "L" and not (ns.game and ns.game.state == "playing") then
    ns.lobby = { id = id, host = from, start = tonumber(p[3]) or 1000, mode = ModeOf(p[4]),
      stake = tonumber(p[5]) or 0, players = { from }, chan = chan }
    ns.UI.Show()
  elseif kind == "R" and L and L.id == id and L.host == from then
    L.players, L.paid = {}, {}
    for name in (p[3] or ""):gmatch("[^,]+") do
      local short, paid = name:match("^(.-)(%+?)$")
      L.players[#L.players + 1] = short
      if paid == "+" then L.paid[short] = L.stake end
    end
    ns.UI.Refresh()
  elseif kind == "J" and L and L.id == id and L.host == Me() then
    AddPlayer(L, from)
  elseif kind == "X" and L and L.id == id and L.host == Me() then
    RemovePlayer(L, from)
  elseif kind == "C" and L and L.id == id and L.host == from then
    ns.lobby = nil
    ns.UI.Refresh()
  elseif kind == "S" and (not L or L.id == id) then
    if ns.game and ns.game.state == "playing" then return end
    local players = {}
    for name in (p[6] or ""):gmatch("[^,]+") do players[#players + 1] = name end
    ns.lobby = nil
    ns.StartGame(ns.Game.New({ kind = "group", mode = ModeOf(p[4]), start = tonumber(p[3]),
      stake = tonumber(p[5]) or 0, players = players, host = from, id = id }))
  elseif kind == "D" and chan == "WHISPER" then
    Incoming(sender, id, tonumber(p[3]) or 1000, tonumber(p[4]) or 0, p[6])
  elseif kind == "B" then
    local g = ns.ChallengePending()
    if g and g.id == id then
      ns.Print("%s is in another game. They see your challenge and can leave that game to accept.", ns.Display(from))
    end
  elseif kind == "E" then
    local g = ns.game
    if g and g.id == id and g.state == "playing" and g:IsIn(from) then
      if g.kind == "duel" then
        g.state, g.why = "cancelled", ns.Display(from) .. " left the game"
      else
        g.gone = g.gone or {}
        g.gone[from] = "left the game"
      end
      ns.Print("%s left the game.", ns.Display(from))
      ns.UI.Refresh()
    end
  elseif kind == "N" and ns.incoming and ns.incoming.id == id and ns.incoming.short == from then
    ns.incoming = nil
    ns.Print("%s withdrew the duel challenge.", ns.Display(from))
    ns.UI.Refresh()
  elseif kind == "N" then
    local g = ns.game
    if g and g.id == id and g.state == "playing" and g.host == from and g.host ~= Me() then
      -- The challenger withdrew a challenge I had already accepted.
      g.state, g.why = "cancelled", ns.Display(from) .. " cancelled the duel"
      ns.Print("%s cancelled the duel.", ns.Display(from))
      ns.UI.Refresh()
    elseif g and g.id == id and g.state == "playing" and #g.history == 0 then
      local busy = p[3] == "busy"
      g.state, g.why = "cancelled", ns.Display(from) .. (busy and " is in another game" or " declined")
      ns.Print(busy and "%s is in another game." or "%s declined the duel.", ns.Display(from))
      ns.UI.Refresh()
    end
  end
end

-- Group chat: "1" joins the open lobby, "-1" leaves it (for players without the addon).
local function OnGroupChat(text, sender)
  local L = ns.lobby
  if not (L and L.host == Me()) then return end
  if issecretvalue and (issecretvalue(text) or issecretvalue(sender)) then return end
  text = (text or ""):match("^%s*(.-)%s*$")
  ns.LearnName(sender)
  if text == "1" then AddPlayer(L, ns.ShortName(sender))
  elseif text == "-1" then RemovePlayer(L, ns.ShortName(sender)) end
end

-- What the window shows for a lobby or an incoming challenge --------------------------------

function ns.LobbyView(w)
  local c, L = ns.incoming, ns.lobby
  if c then
    w.idle:Hide()
    w.layout(nil)
    w.head:SetText(ns.Display(c.short) .. " challenges you to a " .. (c.mode == "life" and "life roll" or "deathroll") .. " duel")
    w.turn:SetText(Describe(c.start, c.mode, c.stake))
    w.wager(c.stake, c.mode, 2)
    local g = ns.game
    if g and g.state == "playing" then
      w.turn:SetText(Describe(c.start, c.mode, c.stake) .. "\nAccepting leaves your current game.")
      w.roll:SetText("Leave game, roll 1-" .. c.start)
    else
      w.roll:SetText("Roll 1-" .. c.start .. " to accept")
    end
    w.roll:Enable()
    w.alt:SetText("Decline")
    w.alt:Show()
    return true
  end
  if not L then return false end
  w.idle:Hide()
  w.head:SetText((L.host == Me() and "Your lobby: " or (ns.Display(L.host) .. "'s lobby: ")) .. Describe(L.start, L.mode, L.stake))
  w.wager(L.stake, L.mode, #L.players)
  w.layout(L)
  for i, name in ipairs(L.players) do
    local mark = ns.LobbyMark and ns.LobbyMark(L, name) or ""
    w.rows[i]:SetText(ns.Display(name) .. (name == L.host and "  (host)" or "") .. mark)
  end
  w.number(L.start, L.start)
  local joined = Contains(L.players, Me())
  if L.host == Me() then
    w.turn:SetText(#L.players .. " in. Others type 1 in chat to join.")
    w.roll:SetText("Start")
    w.roll:SetEnabled(#L.players >= 2)
    w.alt:SetText("Cancel")
  else
    w.turn:SetText("Waiting for " .. ns.Display(L.host) .. " to start")
    w.roll:SetText(joined and "Joined" or "Join")
    w.roll:SetEnabled(not joined)
    w.alt:SetText("Leave")
  end
  w.alt:Show()
  return true
end

function ns.LobbyClick()
  if ns.incoming then AcceptIncoming() return true end
  local L = ns.lobby
  if not L then return false end
  if L.host == Me() then ns.StartLobby()
  elseif not Contains(L.players, Me()) then Send("J:" .. L.id .. ":" .. ns.MyFullName(), L.chan) end
  return true
end

function ns.LobbyAlt()
  if ns.incoming then return DeclineIncoming() end
  if ns.ChallengePending() then return ns.CancelChallenge() end
  if ns.GameTrouble and ns.GameTrouble() then return ns.LeaveGame() end
  local L = ns.lobby
  if not L then return end
  if L.host == Me() then return ns.CancelLobby() end
  Send("X:" .. L.id, L.chan)
  ns.lobby = nil
  ns.UI.Refresh()
end

-- Events and commands ---------------------------------------------------------------------------

local f = CreateFrame("Frame")
f:RegisterEvent("CHAT_MSG_ADDON")
for _, e in ipairs({ "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER" }) do f:RegisterEvent(e) end
f:SetScript("OnEvent", function(_, event, a1, a2, a3, a4)
  if event == "CHAT_MSG_ADDON" then
    if a1 == PREFIX and not (issecretvalue and issecretvalue(a2)) then OnAddonMessage(a2, a3, a4) end
  else
    OnGroupChat(a1, a2)
  end
end)
ns.Init(function()
  if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then C_ChatInfo.RegisterAddonMessagePrefix(PREFIX) end
end)

ns.commands.group = { function() ns.OpenGroupLobby() end, "open a group deathroll lobby" }
ns.commands.duel = { function(rest)
  if rest ~= "" then return ns.ChallengeDuel(nil, rest) end
  ns.ChallengeDuel("target")
end, "challenge your target (or a name) to a duel" }
ns.commands.start = { function() ns.StartLobby() end, "start your lobby" }
ns.commands.cancel = { function()
  if ns.lobby then return ns.CancelLobby() end
  if ns.incoming then return DeclineIncoming() end
  if ns.ChallengePending() then return ns.CancelChallenge() end
  ns.LeaveGame("Cancelled: nobody pays")
end, "cancel the lobby or your challenge, decline one, or leave the game (nobody pays)" }
