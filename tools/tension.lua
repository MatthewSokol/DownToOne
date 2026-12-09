-- Tension: the pulse near 1 and the turn countdown (which only shows time, never acts).
LOGIN()
local ns = DownToOne
EXPECT("no pulse at the start", ns.PulseLevel(1000, 1000) == nil)
EXPECT("no pulse in the top half", ns.PulseLevel(200, 1000) == nil)
local p1, a1 = ns.PulseLevel(15, 1000)
local p2, a2 = ns.PulseLevel(3, 1000)
EXPECT("pulsing near 1", p1 ~= nil and p2 ~= nil)
EXPECT("faster and brighter closer to 1", p2 < p1 and a2 > a1, tostring(p1) .. " " .. tostring(p2))
EXPECT("no pulse once it's 1", ns.PulseLevel(1, 1000) == nil)

-- Countdown: 20 s per turn by default, restarting each turn.
ns.StartGame(ns.Game.New({ kind = "duel", start = 100, players = { "Aldren", "Brisa" } }))
UPDATE(DownToOneTension, 0.1)
local now = GetTime()
EXPECT("countdown starts at 20 s", ns.TurnSecondsLeft(now) == 20)
EXPECT("counts down", ns.TurnSecondsLeft(now + 7) == 13)
STUB_NOW = now + 25
UPDATE(DownToOneTension, 0.1)
EXPECT("time's up nudges me with a banner", ns.lastBanner and ns.lastBanner.text == "YOUR ROLL!")
EXPECT("time's up never rolls for me", #STUB_ROLLS == 0)
STUB_ROLL = 40; DownToOneRollButton:Click(); SETTLE()
EXPECT("a new turn restarts the countdown", ns.TurnSecondsLeft(GetTime()) == 20)
SLASH("timer off")
EXPECT("timer off: no countdown", ns.db.turnTimer == 0 and ns.TurnSecondsLeft(GetTime()) == nil)
SLASH("timer 30")
EXPECT("/dto timer 30", ns.db.turnTimer == 30)
SLASH("timer banana")
EXPECT("bad value refused", ns.db.turnTimer == 30)
-- Practice has no countdown.
SLASH("practice 100")
EXPECT("no countdown in practice", ns.TurnSecondsLeft(GetTime()) == nil)
