-- The ladder: one bar per roll, each starting at the width of the one above and shrinking to the roll.
LOGIN()
local ns = DownToOne
local B = ns.Bars
local function last() local e = B.Entries(); return e[#e] end

SLASH("practice 1000")
EXPECT("ladder starts with the start bar", B.Count() == 1 and last().label == "Start" and last().value == 1000)
STUB_ROLL = 300; DownToOneRollButton:Click()
UPDATE(DownToOneFrame, 0.3)
EXPECT("a new bar appears as the roll spins", B.Count() == 2 and last().pending and last().text ~= nil)
SETTLE()
EXPECT("revealed: the bar holds the roll", last().value == 300 and not last().pending and last().text == nil)
STUB_ROLL = 40; DownToOneRollButton:Click(); SETTLE()
STUB_ROLL = 1; DownToOneRollButton:Click(); SETTLE()
EXPECT("every roll kept: start, 300, 40, 1", B.Count() == 4 and last().out)

-- Elimination: an out bar, then a "Back to" bar for the reset.
ns.StartGame(ns.Game.New({ kind = "group", mode = "elim", start = 100, players = { "Aldren", "Brisa", "Corvin" } }))
EXPECT("new game: fresh ladder", B.Count() == 1)
STUB_ROLL = 1; DownToOneRollButton:Click(); SETTLE()
EXPECT("out bar, then a reset bar", B.Count() == 3 and B.Entries()[2].out and last().reset and last().value == 100)

-- Long games: the window shows the last 10 bars, and the ladder keeps counting.
ns.StartGame(ns.Game.New({ kind = "solo", start = 100000, players = { "Aldren" } }))
local v = 100000
for _ = 1, 12 do v = math.floor(v * 0.8); STUB_ROLL = v; DownToOneRollButton:Click(); SETTLE() end
EXPECT("13 bars in a long game", B.Count() == 13)

-- A life roll's winning 1 is a WIN bar.
SLASH("practice 50 life")
EXPECT("practice life roll", ns.game.mode == "life" and ns.game.kind == "solo")
STUB_ROLL = 1; DownToOneRollButton:Click(); SETTLE()
EXPECT("the 1 is a WIN bar", last().won and not last().out and ns.game.state == "over")

-- The final countdown: rolls from 10 or less count 3, 2, 1 before the reveal.
ns.db.fast = false
ns.StartGame(ns.Game.New({ kind = "solo", start = 8, players = { "Aldren" } }))
STUB_ROLL = 5; DownToOneRollButton:Click()
UPDATE(DownToOneFrame, 0.1)
EXPECT("countdown shows 3 first", last().text == "3...", last().text)
UPDATE(DownToOneFrame, 1.0)
EXPECT("then 2", last().text == "2...", last().text)
EXPECT("not revealed during the countdown", last().pending)
SETTLE()
EXPECT("revealed after 1", last().value == 5 and not last().pending)

-- Players in the game also see the countdown as a pull timer in the middle of the screen.
ns.lastPull = nil
ns.StartGame(ns.Game.New({ kind = "solo", start = 8, players = { "Aldren" } }))
STUB_ROLL = 4; DownToOneRollButton:Click()
UPDATE(DownToOneFrame, 0.1)
EXPECT("pull timer shows 3 for a player", ns.lastPull == 3 and DownToOnePullTimer:IsShown(), ns.lastPull)
UPDATE(DownToOneFrame, 1.0)
EXPECT("pull timer then 2", ns.lastPull == 2, ns.lastPull)
SETTLE()

-- Spectators keep the countdown in the window only: no pull timer.
ns.lastPull = nil
ns.StartGame(ns.Game.New({ kind = "duel", start = 8, players = { "Brisa", "Corvin" } }))
ROLL_AS("Brisa", 6, 8)
UPDATE(DownToOneFrame, 0.1)
EXPECT("spectator sees the window countdown", last().text == "3...", last().text)
EXPECT("spectator gets no pull timer", ns.lastPull == nil, ns.lastPull)
SETTLE()

-- The player list doesn't give the result away: during the countdown, a knockout roll isn't shown yet.
ns.StartGame(ns.Game.New({ kind = "duel", start = 8, players = { "Brisa", "Aldren" } }))
ROLL_AS("Brisa", 1, 8)
UPDATE(DownToOneFrame, 0.1)
local row = ns.UI.w.rows[1]:GetText() or ""
EXPECT("countdown running", last().text == "3...", last().text)
EXPECT("no (out) or 1 in the list before the reveal", not row:find("out") and not row:find(" 1"), row)
UPDATE(DownToOneFrame, 3.0)
row = ns.UI.w.rows[1]:GetText() or ""
EXPECT("the knockout shows the moment the 1 is revealed", row:find("out") ~= nil, row)
SETTLE()
row = ns.UI.w.rows[1]:GetText() or ""
EXPECT("after the reveal the list shows the knockout", row:find("out") ~= nil, row)
