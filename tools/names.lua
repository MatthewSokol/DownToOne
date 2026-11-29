-- Regression: a client that shows a full name with a surname in roll lines ("Aldren Vale rolls 24"),
-- and whose UnitName("player") returns a second value. The practice game must count the roll.
STUB_PLAYER_SECOND = "Vale"
STUB_ROLL_NAME = "Aldren Vale"
LOGIN()
local ns = DownToOne
EXPECT("short names drop surname and realm", ns.ShortName("Aldren Vale") == "Aldren" and ns.ShortName("Aldren-Testrealm") == "Aldren")
EXPECT("Me() is one short name", ns.Me() == "Aldren")
SLASH("practice 100")
EXPECT("practice has just me", #ns.game.players == 1 and ns.game.players[1] == "Aldren", table.concat(ns.game.players, ","))
STUB_ROLL = 24; DownToOneRollButton:Click(); SETTLE()
EXPECT("my roll counted: the bar is at 24", ns.game.max == 24 and #ns.game.history == 1)

-- A roll the game never counts (wrong range typed by hand) doesn't lock the button for good.
ns.StartGame(ns.Game.New({ kind = "solo", start = 100, players = { "Aldren" } }))
STUB_ROLL_NAME = "Someone Else"
DownToOneRollButton:Click(); SETTLE()
EXPECT("lost roll: nothing counted", #ns.game.history == 0)
DownToOneRollButton:Click()
EXPECT("right after it, the button still waits", #STUB_ROLLS == 2)
STUB_ROLL_NAME = nil
STUB_NOW = STUB_NOW + 5 -- three seconds pass
DownToOneRollButton:Click(); SETTLE()
EXPECT("button free again after the lost roll", #ns.game.history == 1)
