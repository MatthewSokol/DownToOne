-- Stakes: dues after a loss, the two-click payment, the ledger, and elimination buy-ins.
LOGIN()
local ns = DownToOne
STUB_GROUP = { "Aldren", "Brisa", "Corvin" }
local function btn() return DownToOneRollButton:GetText() end

-- Duel lost with a 5g stake: owe Brisa; open the trade, put the gold in, she gets it.
ns.StartGame(ns.Game.New({ kind = "duel", start = 100, stake = 50000, players = { "Aldren", "Brisa" } }))
STUB_ROLL = 1; DownToOneRollButton:Click()
EXPECT("no pay button while the roll is revealed", btn() == "Rolling...", btn())
SETTLE()
EXPECT("dues: Brisa 5g", ns.dues[1] and ns.dues[1].to == "Brisa" and ns.dues[1].amount == 50000)
EXPECT("ledger: I owe Brisa 5g", DownToOneDB.ledger.Brisa == -50000)
EXPECT("pay button opens the trade", btn() == "Open trade with Brisa", btn())
DownToOneRollButton:Click()
EXPECT("one click: InitiateTrade with her party unit", STUB_TRADE_ASKED == "party1", STUB_TRADE_ASKED)
OPEN_TRADE("Brisa")
EXPECT("the trade opening never touches the forbidden gold box", not STUB_FORBIDDEN_TOUCHED)
EXPECT("then it says what to type", btn() == "Type 5g in the trade", btn())
EXPECT("trade window button shown", DownToOneTradeButton:IsShown())
DownToOneRollButton:Click()
EXPECT("clicking never sets the gold itself", STUB_TRADE.mine == 0)
TYPE_TRADE_GOLD(50000)
EXPECT("once typed: press Trade", btn() == "5g is in: press Trade", btn())
COMPLETE_TRADE(0)
EXPECT("paid: nothing due, ledger clear", #ns.dues == 0 and DownToOneDB.ledger.Brisa == nil)

-- Duel won: Brisa owes me until her gold arrives.
ns.StartGame(ns.Game.New({ kind = "duel", start = 100, stake = 20000, players = { "Brisa", "Aldren" } }))
ROLL_AS("Brisa", 1, 100); SETTLE()
EXPECT("won: Brisa owes me 2g", DownToOneDB.ledger.Brisa == 20000 and #ns.dues == 0)
OPEN_TRADE("Brisa"); COMPLETE_TRADE(20000)
EXPECT("her payment clears it", DownToOneDB.ledger.Brisa == nil)

-- Later: the due goes to the ledger, /dto pay brings it back.
ns.StartGame(ns.Game.New({ kind = "group", mode = "first", start = 100, stake = 10000, players = { "Aldren", "Brisa", "Corvin" } }))
STUB_ROLL = 1; DownToOneRollButton:Click(); SETTLE()
EXPECT("first-to-1 loser owes both", #ns.dues == 2 and DownToOneDB.ledger.Corvin == -10000)
DownToOneAltButton:Click()
EXPECT("Later hides the dues", #ns.dues == 0)
SLASH("pay")
EXPECT("/dto pay brings them back and opens a trade", #ns.dues == 2 and STUB_TRADE_ASKED == "party1")
SLASH("ledger")
ns.dues = {}
SLASH("forgive Brisa"); SLASH("forgive Corvin")

-- Host of an elimination lobby with a 1g buy-in.
ns.db.mode, ns.db.stake = "elim", 10000
STUB_ADDON_SENT = {}
SLASH("group"); START_PROMPT()
FIRE("CHAT_MSG_PARTY", "1", "Brisa"); FIRE("CHAT_MSG_PARTY", "1", "Corvin")
EXPECT("unpaid marks", ns.LobbyMark(ns.lobby, "Brisa"):find("owes"))
SLASH("start")
EXPECT("start waits for buy-ins", ns.lobby ~= nil)
OPEN_TRADE("Brisa"); COMPLETE_TRADE(10000)
EXPECT("Brisa's buy-in counted", ns.LobbyMark(ns.lobby, "Brisa"):find("paid"))
EXPECT("roster marks her paid", STUB_ADDON_SENT[#STUB_ADDON_SENT].msg:find("Brisa+", 1, true))
SLASH("start anyway")
local g = ns.game
EXPECT("started anyway", g and g.mode == "elim" and ns.lobby == nil)
STUB_ROLL = 1; DownToOneRollButton:Click(); SETTLE()
ROLL_AS("Brisa", 1, 1000); SETTLE()
EXPECT("Corvin wins: I (host) owe him the 3g pot", ns.dues[1] and ns.dues[1].to == "Corvin" and ns.dues[1].amount == 30000)
ns.dues = {}

-- Guest in Brisa's elimination lobby: Pay buy-in, then it's marked paid.
ns.game = nil
FIRE("CHAT_MSG_ADDON", "DownToOne", "L:5150:100:elim:10000", "PARTY", "Brisa")
FIRE("CHAT_MSG_ADDON", "DownToOne", "R:5150:Brisa,Aldren", "PARTY", "Brisa")
EXPECT("guest sees Pay buy-in", btn():find("Pay buy-in", 1, true), btn())
OPEN_TRADE("Brisa")
DownToOneRollButton:Click()
TYPE_TRADE_GOLD(10000)
EXPECT("buy-in typed into the trade", STUB_TRADE.mine == 10000)
COMPLETE_TRADE(0)
EXPECT("buy-in done", ns.lobby.myPaid and btn() == "Joined", btn())

-- Life roll lost: I owe the winner the stake.
ns.dues = {}
ns.StartGame(ns.Game.New({ kind = "duel", mode = "life", start = 100, stake = 30000, players = { "Brisa", "Aldren" } }))
ROLL_AS("Brisa", 1, 100); SETTLE()
EXPECT("life roll lost: owe Brisa 3g", ns.dues[1] and ns.dues[1].to == "Brisa" and ns.dues[1].amount == 30000)
