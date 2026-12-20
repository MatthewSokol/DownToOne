-- Recovery: a game that can't go on (someone offline, out of the group, gone, or not rolling) offers
-- End game, which ends it for me, tells the other addons, and moves no gold.
LOGIN()
local ns = DownToOne
local function reset()
  ns.game, ns.lobby, ns.incoming = nil, nil, nil
  STUB_SENT, STUB_ADDON_SENT, STUB_OFFLINE = {}, {}, {}
end
local function tick(seconds) STUB_NOW = STUB_NOW + seconds; UPDATE(DownToOneRecover, 1.1) end
local function turn() return ns.UI.w.turn:GetText() or "" end
local function sentTo(msg)
  for _, m in ipairs(STUB_ADDON_SENT) do if m.msg == msg then return m end end
end

-- A group game: Brisa goes offline on her turn.
STUB_GROUP = { "Aldren", "Brisa", "Corvin" }
reset()
ns.StartGame(ns.Game.New({ kind = "group", players = { "Brisa", "Aldren", "Corvin" }, host = "Aldren", id = "901",
  stake = 10000 }))
ns.UI.Show()
tick(1)
EXPECT("a running game with everyone here has no trouble", ns.GameTrouble() == nil and not DownToOneAltButton:IsShown())
STUB_OFFLINE.Brisa = true
tick(1)
EXPECT("offline is noticed", ns.GameTrouble() == "Brisa went offline", ns.GameTrouble())
EXPECT("the window says so and offers End game", turn():find("Brisa went offline", 1, true)
  and DownToOneAltButton:IsShown() and DownToOneAltButton:GetText() == "End game", turn())
STUB_OFFLINE.Brisa = nil
tick(1)
EXPECT("back online: the trouble clears", ns.GameTrouble() == nil and not DownToOneAltButton:IsShown())

-- She leaves the group instead.
STUB_GROUP = { "Aldren", "Corvin" }
tick(1)
EXPECT("leaving the group is noticed", ns.GameTrouble() == "Brisa left the group", ns.GameTrouble())
DownToOneAltButton:Click()
EXPECT("End game ends it, nobody pays", ns.game.state == "cancelled" and ns.game.why:find("nobody pays")
  and next(ns.dues or {}) == nil, ns.game.why)
EXPECT("the others' addons hear I left", sentTo("E:901") and sentTo("E:901").chan == "PARTY")
EXPECT("the ledger is untouched", next(ns.db.ledger or {}) == nil)

-- A stall: Corvin's turn, and he doesn't roll for the turn time.
STUB_GROUP = { "Aldren", "Brisa", "Corvin" }
reset()
ns.db.turnTimer = 20
ns.StartGame(ns.Game.New({ kind = "group", players = { "Corvin", "Aldren", "Brisa" }, host = "Aldren", id = "902" }))
tick(1)
tick(10)
EXPECT("10 s in: no trouble yet", ns.GameTrouble() == nil)
tick(15)
EXPECT("past the turn time: Corvin hasn't rolled", ns.GameTrouble() == "Corvin hasn't rolled", ns.GameTrouble())
EXPECT("End game offered", DownToOneAltButton:IsShown() and DownToOneAltButton:GetText() == "End game")
ROLL_AS("Corvin", 500, 1000)
SETTLE()
tick(1)
EXPECT("his roll clears it", ns.GameTrouble() == nil, ns.GameTrouble())
EXPECT("my own turn is never a stall", (tick(60) or true) and ns.GameTrouble() == nil)

-- Someone's addon says they left: in a group game they're marked gone, in a duel the game ends.
FIRE("CHAT_MSG_ADDON", "DownToOne", "E:902", "PARTY", "Brisa")
EXPECT("a group player who left the game", ns.GameTrouble() == "Brisa left the game", ns.GameTrouble())
FIRE("CHAT_MSG_ADDON", "DownToOne", "E:999", "PARTY", "Corvin")
EXPECT("another game's message is ignored", ns.game.state == "playing")
reset()
ns.StartGame(ns.Game.New({ kind = "duel", players = { "Aldren", "Brisa" }, host = "Brisa", id = "903" }))
FIRE("CHAT_MSG_ADDON", "DownToOne", "E:903", "WHISPER", "Brisa")
EXPECT("a duel ends when the other player leaves", ns.game.state == "cancelled" and ns.game.why == "Brisa left the game", ns.game.why)

-- /dto cancel leaves the game the same way.
reset()
ns.StartGame(ns.Game.New({ kind = "duel", players = { "Brisa", "Aldren" }, host = "Aldren", id = "904" }))
ns.game.whisper = "Brisa"
SLASH("cancel")
EXPECT("/dto cancel leaves, nobody pays", ns.game.state == "cancelled" and ns.game.why:find("nobody pays"))
EXPECT("and tells Brisa's addon", sentTo("E:904") and sentTo("E:904").target == "Brisa")

-- Practice and the demo never get trouble.
reset()
ns.StartGame(ns.Game.New({ kind = "solo", players = { "Aldren" } }))
tick(120)
EXPECT("practice never stalls", ns.GameTrouble() == nil)
ns.db.turnTimer = 20
