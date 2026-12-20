-- History: finished games are recorded with their result and gold, and summed by session, week, month, all time.
LOGIN()
FIRE("PLAYER_ENTERING_WORLD", true, false)
local ns = DownToOne
STUB_GROUP = { "Aldren", "Brisa", "Corvin" }
local G = 10000
EXPECT("a session starts at login", type(DownToOneDB.sessionStart) == "number")

-- Practice doesn't count.
ns.StartGame(ns.Game.New({ kind = "solo", start = 5, players = { "Aldren" } }))
STUB_ROLL = 1; DownToOneRollButton:Click(); SETTLE()
EXPECT("practice isn't recorded", #(DownToOneDB.history or {}) == 0)

-- A 5g duel I lose, then a 2g duel I win.
ns.StartGame(ns.Game.New({ kind = "duel", start = 100, stake = 5 * G, players = { "Aldren", "Brisa" } }))
STUB_ROLL = 1; DownToOneRollButton:Click(); SETTLE()
local h = DownToOneDB.history
EXPECT("lost duel recorded: -5g with Brisa", #h == 1 and h[1].won == false and h[1].net == -5 * G and h[1].vs[1] == "Brisa")
ns.StartGame(ns.Game.New({ kind = "duel", start = 100, stake = 2 * G, players = { "Brisa", "Aldren" } }))
ROLL_AS("Brisa", 1, 100); SETTLE()
EXPECT("won duel recorded: +2g", #h == 2 and h[2].won == true and h[2].net == 2 * G)

-- Group games: first-to-1 winner, elimination winner, life-roll loser.
local won, net = ns.HistoryResult({ mode = "first", stake = G, players = { "Aldren", "Brisa", "Corvin" } },
  { loser = "Brisa", winners = { "Aldren", "Corvin" } })
EXPECT("first to 1: a winner collects one stake", won and net == G)
won, net = ns.HistoryResult({ mode = "first", stake = G, players = { "Aldren", "Brisa", "Corvin" } },
  { loser = "Aldren", winners = { "Brisa", "Corvin" } })
EXPECT("first to 1: the loser pays everyone", not won and net == -2 * G)
won, net = ns.HistoryResult({ mode = "elim", stake = G, players = { "Aldren", "Brisa", "Corvin", "Dalla" } },
  { winners = { "Aldren" } })
EXPECT("elimination: the winner nets the pot minus their buy-in", won and net == 3 * G)
won, net = ns.HistoryResult({ mode = "life", stake = G, players = { "Aldren", "Brisa", "Corvin" } },
  { winners = { "Brisa" }, losers = { "Aldren", "Corvin" } })
EXPECT("life roll: a loser pays the winner", not won and net == -G)

-- Summaries: old games count in all time only.
table.insert(h, 1, { t = time() - 40 * 86400, kind = "duel", mode = "first", stake = G, won = true, net = G, vs = { "Corvin" } })
local s = ns.HistorySummary()
EXPECT("session: 2 games, 1 won", s.session.games == 2 and s.session.won == 1 and s.session.lost == 1)
EXPECT("session net -3g", s.session.gold - s.session.paid == -3 * G)
EXPECT("the 40-day-old game isn't in this month", s.month.games == 2)
EXPECT("all time counts what was recorded", s.all.games == 2 and s.all.gold == 2 * G and s.all.paid == 5 * G)
DownToOneDB.sessionStart = time() + 10
EXPECT("a new session starts empty", ns.HistorySummary().session.games == 0)

-- The window: /dto history, and the Ledger's History button.
SLASH("history")
EXPECT("/dto history opens the window", DownToOneHistoryFrame:IsShown())
SLASH("history")
EXPECT("and closes it", not DownToOneHistoryFrame:IsShown())
SLASH("ledger")
ns.ShowLedger()
DownToOneHistoryButton:Click()
EXPECT("the Ledger's History button opens it", DownToOneHistoryFrame:IsShown())
SLASH("history chat")

-- Pruning keeps all time.
table.insert(h, 1, { t = time() - 90 * 86400, kind = "duel", mode = "first", stake = G, won = true, net = G, vs = { "Corvin" } })
ns.StartGame(ns.Game.New({ kind = "duel", start = 100, stake = 0, players = { "Brisa", "Aldren" } }))
ROLL_AS("Brisa", 1, 100); SETTLE()
EXPECT("games past 62 days are pruned", h[1].t > time() - 62 * 86400)
EXPECT("all time still counts every game", DownToOneDB.historyTotals.games == 3)

-- The tour's history step uses made-up games and leaves mine alone.
SLASH("demo history")
EXPECT("tour: the history window shows", DownToOneHistoryFrame:IsShown() and ns.db ~= DownToOneDB)
SLASH("demo off")
EXPECT("tour off: my own history is back", ns.db == DownToOneDB and DownToOneDB.historyTotals.games == 3)
