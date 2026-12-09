-- Auto-roll (Advanced, off by default): rolls my turn after the reveal, never twice, never to accept.
LOGIN()
local ns = DownToOne
EXPECT("auto-roll off by default", ns.db.autoRoll == false)

-- Off: nothing rolls by itself.
ns.StartGame(ns.Game.New({ kind = "duel", start = 100, players = { "Aldren", "Brisa" } }))
SETTLE()
EXPECT("off: no roll on my turn", #STUB_ROLLS == 0)
STUB_ROLL = 50; DownToOneRollButton:Click()
DownToOneRollButton:Click()
EXPECT("double click: still one roll", #STUB_ROLLS == 1)

-- On: my turns roll themselves after each reveal, until the game ends.
ns.db.autoRoll = true
ns.StartGame(ns.Game.New({ kind = "duel", start = 100, players = { "Aldren", "Brisa" } }))
STUB_ROLL = 60; SETTLE()
EXPECT("on: my opening roll happened", #STUB_ROLLS == 2 and STUB_ROLLS[2].high == 100)
ROLL_AS("Brisa", 30, 60)
STUB_ROLL = 1; SETTLE()
EXPECT("on: rolled again after her reveal", #STUB_ROLLS == 3 and STUB_ROLLS[3].high == 30)
SETTLE()
EXPECT("game over: no more rolls", #STUB_ROLLS == 3 and ns.game.state == "over")

-- A challenger waits: auto-roll doesn't roll before the opponent accepts.
STUB_TARGET = "Brisa"
SLASH("duel"); START_PROMPT(); SETTLE()
EXPECT("waiting on Brisa: no roll", #STUB_ROLLS == 3)
-- Accepting a challenge takes my click; auto-roll doesn't add a second roll for that turn.
ns.game = nil
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:900:200:0", "WHISPER", "Corvin")
SETTLE()
EXPECT("incoming challenge: no roll without the click", #STUB_ROLLS == 3)
