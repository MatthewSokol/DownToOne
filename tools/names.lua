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

-- Full names are shown: mine from UnitName's second value, others from roll lines and addon messages.
EXPECT("my full name known at login", ns.Display("Aldren") == "Aldren Vale")
EXPECT("saved for next time", DownToOneDB.names.Aldren == "Aldren Vale")
ns.StartGame(ns.Game.New({ kind = "duel", start = 100, players = { "Aldren", "Brisa" } }))
STUB_ROLL_NAME = "Aldren Vale"; STUB_ROLL = 50; DownToOneRollButton:Click(); SETTLE()
EXPECT("opponent short until seen", ns.Display("Brisa") == "Brisa")
ROLL_AS("Brisa Thornwood-Testrealm", 20, 50); SETTLE()
EXPECT("learned from her roll line", ns.Display("Brisa") == "Brisa Thornwood")
local labels = {}
for _, e in ipairs(ns.Bars.Entries()) do labels[#labels + 1] = e.label end
EXPECT("ladder labels use full names", labels[2] == "Aldren Vale" and labels[3] == "Brisa Thornwood", table.concat(labels, ","))
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:31:100:0:Corvin Ashby", "WHISPER", "Corvin")
EXPECT("learned from a challenge", ns.Display("Corvin") == "Corvin Ashby")
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:32:100:0:Mallory Fake", "WHISPER", "Dagny")
EXPECT("a name that isn't the sender's is ignored", ns.Display("Dagny") == "Dagny" and ns.Display("Mallory") == "Mallory")
EXPECT("ShortName still keys games", ns.ShortName("Brisa Thornwood") == "Brisa")
