-- The window: practice game, click-to-roll, the reveal queue, and a duel seen from both sides.
LOGIN()
local ns = DownToOne

-- Practice: roll down alone; the Roll button is the only way a roll happens.
SLASH("practice 50")
EXPECT("window shown", DownToOneFrame:IsShown())
EXPECT("practice game started", ns.game and ns.game.kind == "solo" and ns.game.max == 50)
EXPECT("no roll until clicked", #STUB_ROLLS == 0)
STUB_ROLL = 20
DownToOneRollButton:Click()
EXPECT("click rolls 1-50", #STUB_ROLLS == 1 and STUB_ROLLS[1].high == 50)
DownToOneRollButton:Click()
EXPECT("no second roll during the reveal", #STUB_ROLLS == 1)
SETTLE()
EXPECT("after the reveal: max 20, my turn again", ns.game.max == 20 and DownToOneRollButton:IsEnabled())
STUB_ROLL = 1
SLASH("roll")
SETTLE()
EXPECT("practice over at 1", ns.game.state == "over" and not DownToOneRollButton:IsEnabled())

-- Duel: the opponent's roll lines arrive while my reveal runs; they queue and play in order.
ns.StartGame(ns.Game.New({ kind = "duel", start = 100, stake = 10000, players = { "Brisa", "Aldren" } }))
ROLL_AS("Brisa", 70, 100)
EXPECT("not my roll button during their reveal", not DownToOneRollButton:IsEnabled())
SETTLE()
EXPECT("my turn after their reveal", DownToOneRollButton:IsEnabled())
STUB_ROLL = 1
DownToOneRollButton:Click()
SETTLE()
EXPECT("I rolled a 1: game over, Brisa won", ns.game.state == "over" and ns.game.winners[1] == "Brisa")
ns.db.fast = true
ns.StartGame(ns.Game.New({ kind = "duel", start = 10, players = { "Brisa", "Aldren" } }))
STUB_ROLL = 3; SLASH("roll")
RUN_TIMERS()
EXPECT("fast mode: reveal without a spin", ns.game.max == 3)
SLASH("")
EXPECT("/dto toggles the window", not DownToOneFrame:IsShown())
