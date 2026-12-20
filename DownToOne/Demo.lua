-- The demo tour: /dto demo walks through every feature with made-up players, in the addon's real frames.
-- Rolls are made up and fed to the real game engine (never /roll); nothing is sent, traded or saved.
-- While it's on (ns.demo), ns.db is an in-memory copy of the saved data, and ns.DemoBlocks() (Core.lua)
-- refuses every real action. /dto demo off, /reload or logging out puts everything back.
local _, ns = ...

local Demo = {}
ns.Demo = Demo

-- Made-up players. The keys can't be real character names (a capital letter mid-word), and every one
-- shows as "Demo <name>". The player shows as "You".
local A, B, C, D = "DemoAldren", "DemoBrisa", "DemoCorvin", "DemoDalla"
local FULL = { [A] = "Demo Aldren", [B] = "Demo Brisa", [C] = "Demo Corvin", [D] = "Demo Dalla" }
local G = 10000 -- copper per gold

local function Me() return ns.Me() end
-- A frame another file makes later, by its global name (nil until it exists).
local function F(name) return rawget(_G, name) end
local function Say(msg, ...) ns.Print("|cffff8020Tour|r " .. msg, ...) end

local function Copy(t)
  if type(t) ~= "table" then return t end
  local c = {}
  for k, v in pairs(t) do c[k] = Copy(v) end
  return c
end

-- A made-up roll, fed in as if the server had posted it (it hasn't: nobody else sees anything).
local function FakeRoll(name, roll)
  local g = ns.game
  if g then ns.Fire("RAW_ROLL", name, roll, 1, g.max) end
end

-- The Roll button, keybinding and /dto roll while the demo is on (UI.lua routes ns.RollMine here).
function Demo.Roll()
  local g = ns.game
  if not (g and g.demo and g:IsMyTurn(Me())) or ns.UI.Busy() then return end
  FakeRoll(Me(), math.random(1, g.max))
end

-- Stages a game: its opening rolls play out at once, quietly, then `after` runs and the player's
-- display settings (fast mode, flashes, sound) are theirs again.
local function Stage(opts, rolls, after)
  local d = ns.demo
  local db = ns.db
  db.fast, db.flash, db.sound = true, false, false
  local g = ns.Game.New(opts)
  g.demo = true
  ns.StartGame(g)
  for _, r in ipairs(rolls) do FakeRoll(r[1], r[2]) end
  d.next = function()
    db.fast, db.flash, db.sound = d.display.fast, d.display.flash, d.display.sound
    if after then after(g) end
  end
end

-- The scenarios, in the README's feature order. Each stages its screen and says 1-3 lines.
local STEPS = {
  { key = "duel", title = "A wagered duel", frame = "DownToOneFrame", run = function()
    Stage({ kind = "duel", mode = "first", start = 1000, stake = 10 * G, players = { A, Me() }, host = Me() },
      { { A, 742 }, { Me(), 318 }, { A, 64 } })
    return { "Duels: a 10g duel against a made-up player. The wager sits big at the top right, every roll adds a shorter bar, and the clock next to the number counts down your turn.",
      "Click |cffffd100Roll|r (or /dto roll) to take your turn, and Demo Aldren answers. For real: right-click a player's portrait → Deathroll duel." }
  end },
  { key = "won", title = "The finish", frame = "DownToOneFrame", run = function()
    Stage({ kind = "duel", mode = "first", start = 1000, stake = 25 * G, players = { A, Me() }, host = Me() },
      { { A, 431 }, { Me(), 96 }, { A, 23 }, { Me(), 7 } },
      function() FakeRoll(A, 1) end)
    return { "The finish: from 10 or less, everyone in the game counts down 3 · 2 · 1 before the number lands.",
      "Demo Aldren rolls a 1, so you get the YOU WON banner with the 25g you won." }
  end },
  { key = "group", title = "A group game", frame = "DownToOneFrame", run = function()
    Stage({ kind = "group", mode = "elim", start = 1000, stake = 5 * G, players = { A, B, Me(), C }, host = A },
      { { A, 640 }, { B, 1 }, { Me(), 512 }, { C, 233 }, { A, 97 } })
    return { "Group games: four players in an Elimination game, 5g each into a 20g pot. A 1 knocks a player out (Demo Brisa) and the number goes back to 1000.",
      "Click |cffffd100Roll|r on your turn. For real: right-click your own portrait → Start group deathroll, or /dto group." }
  end },
  { key = "life", title = "A life roll", frame = "DownToOneFrame", run = function()
    Stage({ kind = "group", mode = "life", start = 1000, stake = 5 * G, players = { D, Me(), C }, host = D },
      { { D, 820 }, { Me(), 270 }, { C, 41 }, { D, 12 } })
    return { "Life rolls turn it around: the first 1 wins, and everyone else pays the winner. The bars run blue to green, and the window pulses green near 1." }
  end },
  { key = "wager", title = "The wager prompt", frame = "DownToOneWagerFrame", run = function()
    ns.game = nil
    ns.UI.Show()
    ns.db.stake, ns.db.start, ns.db.duelMode = 10 * G, 1000, "first"
    ns.PromptGame({ kind = "duel", target = A }, function()
      Say("in the tour, Start doesn't challenge anyone. Click Next.")
    end)
    return { "Every game starts here: pick the game type, the starting number and the wager per person. Players see the wager before they accept." }
  end },
  { key = "owe", title = "Paying up", frame = "DownToOneFrame", run = function()
    Stage({ kind = "duel", mode = "first", start = 1000, stake = 10 * G, players = { B, Me() }, host = Me() },
      { { B, 512 }, { Me(), 88 }, { B, 9 }, { Me(), 1 } })
    return { "Paying up: after a loss, the window says who you owe. In real play |cffffd100Open trade|r opens the trade; you type the gold in and press Trade yourself.",
      "The addon never accepts a trade. In the tour the button does nothing." }
  end },
  { key = "ledger", title = "The ledger", frame = "DownToOneLedgerFrame", run = function()
    ns.game = nil
    ns.db.ledger = { [A] = 25 * G, [B] = -10 * G, [C] = 5 * G + 75 * 100, [D] = -3 * G }
    ns.UI.Show()
    ns.ShowLedger()
    return { "The Ledger keeps what's still owed, both ways, with a |cffffd100Forgive|r button per row (it asks Sure? first)." }
  end },
  { key = "history", title = "Your history", frame = "DownToOneHistoryFrame", run = function()
    ns.game = nil
    local now, H = time(), 3600
    local function E(ago, kind, mode, stake, won, net, vs)
      return { t = now - ago, kind = kind, mode = mode, stake = stake, won = won, net = net, vs = vs }
    end
    ns.db.sessionStart = now - 2 * H
    ns.db.history = {
      E(20 * 86400, "group", "elim", 5 * G, false, -5 * G, { A, B, C }),
      E(9 * 86400, "duel", "first", 10 * G, true, 10 * G, { B }),
      E(3 * 86400, "group", "life", 5 * G, true, 10 * G, { D, C }),
      E(26 * H, "duel", "first", 0, false, 0, { C }),
      E(H, "duel", "first", 25 * G, true, 25 * G, { A }),
      E(H / 2, "duel", "first", 10 * G, false, -10 * G, { B }),
    }
    ns.db.historyTotals = { games = 41, won = 23, lost = 18, gold = 310 * G, paid = 245 * G }
    ns.UI.Show()
    ns.ShowHistory()
    return { "History sums up your games side by side: this session, this week, this month and all time, with your latest games below. Open it with the Ledger's |cffffd100History|r button, /dto history, or right-click your portrait.",
      "That's the tour. To play for real: /dto practice to roll alone, or right-click a portrait. /dto demo plays the tour again." }
  end },
}
Demo.STEPS = STEPS

local function Find(key)
  for i, s in ipairs(STEPS) do if s.key == key then return i end end
end

-- Turning the demo on: everything the tour touches is swapped for a copy, kept in ns.demo to put back.
local function Begin()
  if ns.demo then return true end
  local g = ns.game
  if (g and g.state == "playing") or ns.lobby or ns.incoming then
    ns.Print("finish or cancel your game first (/dto cancel), then start the tour.")
    return false
  end
  local db = ns.db
  local d = {
    db = db, names = ns.fullNames, dues = ns.dues, laterDues = ns.laterDues, game = g,
    display = { fast = db.fast, flash = db.flash, sound = db.sound },
    window = ns.UI.frame and ns.UI.frame:IsShown(), ledger = F("DownToOneLedgerFrame") and F("DownToOneLedgerFrame"):IsShown(),
    history = F("DownToOneHistoryFrame") and F("DownToOneHistoryFrame"):IsShown(),
  }
  local copy = Copy(db)
  copy.autoRoll = false -- automatic features pause
  if (copy.turnTimer or 0) <= 0 then copy.turnTimer = 20 end
  ns.db = copy
  ns.fullNames = Copy(ns.fullNames)
  for k, v in pairs(FULL) do ns.fullNames[k] = v end
  ns.fullNames[Me()] = "You"
  ns.dues, ns.laterDues = {}, nil
  ns.demo = d
  ns.Print("demo on: made-up players and rolls; nothing is saved, sent or traded. /dto demo off ends it.")
  return true
end

function Demo.Stop(quiet)
  local d = ns.demo
  if not d then return end
  ns.demo = nil
  ns.db, ns.fullNames, ns.dues, ns.laterDues = d.db, d.names, d.dues, d.laterDues
  if ns.game and ns.game.demo then ns.game.state = "cancelled" end
  ns.game = d.game
  if F("DownToOneWagerFrame") then F("DownToOneWagerFrame"):Hide() end
  if F("DownToOneLedgerFrame") and not d.ledger then F("DownToOneLedgerFrame"):Hide() end
  if F("DownToOneHistoryFrame") and not d.history then F("DownToOneHistoryFrame"):Hide() end
  if ns.RefreshHistory then ns.RefreshHistory() end
  if ns.UI.frame and not d.window then ns.UI.frame:Hide() end
  if ns.RefreshLedger then ns.RefreshLedger() end
  ns.UI.Refresh()
  if Demo.OnChange then Demo.OnChange() end
  if not quiet then ns.Print("demo off: your own games and ledger are back.") end
end

function Demo.Show(i)
  local step = STEPS[i]
  if not step or not Begin() then return end
  local d = ns.demo
  d.step, d.next, d.wait = i, nil, 0
  local db = ns.db
  db.fast, db.flash, db.sound = d.display.fast, d.display.flash, d.display.sound
  ns.dues, ns.laterDues = {}, nil
  if F("DownToOneWagerFrame") then F("DownToOneWagerFrame"):Hide() end
  if F("DownToOneLedgerFrame") then F("DownToOneLedgerFrame"):Hide() end
  if F("DownToOneHistoryFrame") then F("DownToOneHistoryFrame"):Hide() end
  local lines = step.run()
  d.lines = lines -- the tour panel shows them too; chat keeps them to scroll back
  for n, line in ipairs(lines) do
    if n == 1 then Say(("%d/%d "):format(i, #STEPS) .. line) else ns.Print(line) end
  end
  if Demo.OnChange then Demo.OnChange() end
end

function Demo.Next()
  local d = ns.demo
  local i = (d and d.step or 0) + 1
  if i > #STEPS then return Demo.Stop() end
  Demo.Show(i)
end

function Demo.Back()
  local d = ns.demo
  Demo.Show(math.max(1, (d and d.step or 2) - 1))
end

-- Runs the staged steps, and lets the made-up players take their turns once the screen has caught up.
local driver = CreateFrame("Frame", "DownToOneDemo")
driver:SetScript("OnUpdate", function(_, elapsed)
  local d = ns.demo
  if not d then return end
  if Demo.OnTick then Demo.OnTick() end
  if ns.UI.Busy() then d.wait = 0 return end
  if d.next then
    local fn = d.next
    d.next = nil
    return fn()
  end
  local g = ns.game
  if not (g and g.demo and g.state == "playing") then return end
  local who = g:Expect()
  if who and who ~= Me() then
    d.wait = (d.wait or 0) + elapsed
    if d.wait >= 1.5 then
      d.wait = 0
      FakeRoll(who, math.random(1, g.max))
    end
  end
end)

ns.commands.demo = { function(rest)
  local word = (rest or ""):lower()
  if word == "" or word == "start" then return Demo.Show(ns.demo and ns.demo.step or 1)
  elseif word == "next" then return Demo.Next()
  elseif word == "back" then return Demo.Back()
  elseif word == "off" or word == "end" or word == "stop" then
    if not ns.demo then return ns.Print("the demo isn't on.") end
    return Demo.Stop()
  elseif word == "list" then
    local t = {}
    for i, s in ipairs(STEPS) do t[i] = s.key end
    return ns.Print("demo steps: %s. /dto demo <step> jumps to one.", table.concat(t, ", "))
  elseif Demo.Command and Demo.Command(word) then
    return
  end
  local i = Find(word)
  if i then return Demo.Show(i) end
  ns.Print("no demo step '%s': /dto demo list shows them.", word)
end, "a tour of every feature with made-up players (next, back, off, list)" }
