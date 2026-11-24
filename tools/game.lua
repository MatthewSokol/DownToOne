-- The rules engine and the roll-line parser, without any UI.
LOGIN()
local ns = DownToOne
local Game = ns.Game

-- Parser
local n, r, lo, hi = ns.ParseRoll("Brisa rolls 37 (1-100)")
EXPECT("parse: plain roll", n == "Brisa" and r == 37 and lo == 1 and hi == 100, tostring(n))
n, r = ns.ParseRoll("Brisa-Testrealm rolls 1 (1-10000)")
EXPECT("parse: cross-realm name", n == "Brisa-Testrealm" and r == 1)
EXPECT("parse: short name", ns.ShortName("Brisa-Testrealm") == "Brisa")
EXPECT("parse: not a roll", ns.ParseRoll("Brisa has come online.") == nil)

-- Duel: either player may open, then strict turns; first to 1 loses and pays the stake.
local g = Game.New({ kind = "duel", start = 100, stake = 50000, players = { "Brisa", "Aldren" } })
EXPECT("duel: opening roll open to both", g:IsMyTurn("Aldren") and g:IsMyTurn("Brisa"))
EXPECT("duel: wrong range ignored", g:OnRoll("Aldren", 40, 1, 50) == nil)
EXPECT("duel: stranger ignored", g:OnRoll("Corvin", 40, 1, 100) == nil)
local ev = g:OnRoll("Aldren", 40, 1, 100)
EXPECT("duel: Aldren survives", ev and ev.result == "survive" and g.max == 40 and ev.nextPlayer == "Brisa")
EXPECT("duel: Aldren can't roll twice", g:OnRoll("Aldren", 20, 1, 40) == nil)
local steps = g:Reaction(ev, "Aldren")
EXPECT("duel: blue flash when I survive", steps[1].flash == "blue")
steps = g:Reaction(ev, "Brisa")
EXPECT("duel: no flash when they survive", steps[1].flash == nil)
ev = g:OnRoll("Brisa", 1, 1, 40)
EXPECT("duel: Brisa rolls 1, game over", ev.over and ev.loser == "Brisa" and ev.winners[1] == "Aldren")
steps = g:Reaction(ev, "Aldren")
EXPECT("duel: green YOU WON 5g for the winner", steps[1].flash == "green" and steps[1].text == "YOU WON" and steps[1].amount == 50000)
steps = g:Reaction(ev, "Brisa")
EXPECT("duel: red YOU LOST for the loser", steps[1].flash == "red" and steps[1].text == "YOU LOST")
EXPECT("duel: rolls after the end ignored", g:OnRoll("Aldren", 1, 1, 40) == nil)

-- Group, first to 1 loses: three players, the loser pays each of the others.
g = Game.New({ kind = "group", mode = "first", start = 1000, stake = 10000, players = { "Aldren", "Brisa", "Corvin" } })
EXPECT("first: Brisa can't open", g:OnRoll("Brisa", 500, 1, 1000) == nil)
g:OnRoll("Aldren", 500, 1, 1000)
g:OnRoll("Brisa", 200, 1, 500)
ev = g:OnRoll("Corvin", 1, 1, 200)
EXPECT("first: Corvin's 1 ends it", ev.over and #ev.winners == 2)
EXPECT("first: loser pays 2 x stake", g:Payout().loserPays == 20000)
steps = g:Reaction(ev, "Aldren")
EXPECT("first: red for the elimination, then green YOU WON", steps[1].flash == "red" and steps[2].flash == "green" and steps[2].amount == 10000)
steps = g:Reaction(ev, "Corvin")
EXPECT("first: loser sees YOU'RE OUT then YOU LOST 2g", steps[1].text == "YOU'RE OUT" and steps[2].text == "YOU LOST" and steps[2].amount == 20000)
steps = g:Reaction(ev, "Dagny")
EXPECT("first: spectator sees red then green", steps[1].flash == "red" and steps[2].flash == "green")

-- Group, elimination: out players drop, the number resets, the final two play it as a duel.
g = Game.New({ kind = "group", mode = "elim", start = 100, stake = 10000, players = { "Aldren", "Brisa", "Corvin" } })
g:OnRoll("Aldren", 50, 1, 100)
ev = g:OnRoll("Brisa", 1, 1, 50)
EXPECT("elim: Brisa out, reset to 100, Corvin next", ev.reset and g.max == 100 and ev.nextPlayer == "Corvin")
steps = g:Reaction(ev, "Aldren")
EXPECT("elim: red flash for an elimination in the group", steps[1].flash == "red" and steps[1].text == "Brisa is out!")
EXPECT("elim: Aldren now sees it as a duel", g:ViewFor("Aldren") == "duel" and g:ViewFor("Brisa") == "group")
ev = g:OnRoll("Corvin", 30, 1, 100)
steps = g:Reaction(ev, "Corvin")
EXPECT("elim: blue when Corvin survives (final two)", steps[1].flash == "blue")
ev = g:OnRoll("Aldren", 1, 1, 30)
EXPECT("elim: Corvin is last standing", ev.over and ev.winners[1] == "Corvin" and #ev.winners == 1)
steps = g:Reaction(ev, "Corvin")
EXPECT("elim: winner gets YOU WON with the pot", steps[1].flash == "green" and steps[1].amount == 30000, steps[1].amount)
steps = g:Reaction(ev, "Aldren")
EXPECT("elim: final-two loser gets only red", #steps == 1 and steps[1].flash == "red" and steps[1].text == "YOU LOST")
steps = g:Reaction(ev, "Brisa")
EXPECT("elim: earlier loser sees red then green Corvin wins", steps[1].flash == "red" and steps[2].text == "Corvin wins")

-- No stake: no amount in the banner.
g = Game.New({ kind = "duel", start = 10, players = { "Aldren", "Brisa" } })
g:OnRoll("Aldren", 2, 1, 10)
ev = g:OnRoll("Brisa", 1, 1, 2)
steps = g:Reaction(ev, "Aldren")
EXPECT("free game: YOU WON with no amount", steps[1].text == "YOU WON" and steps[1].amount == nil)

-- Rolls reach the running game through the system chat line.
local seen = {}
ns.On("ROLL", function(_, e) seen[#seen + 1] = e end)
ns.game = Game.New({ kind = "duel", start = 100, players = { "Aldren", "Brisa" } })
STUB_ROLL = 60; RandomRoll(1, 100)
ROLL_AS("Brisa-Testrealm", 5, 60)
EXPECT("chat lines drive the game", #seen == 2 and ns.game.max == 5, #seen)
ROLL_AS("Brisa", 5, 100)
EXPECT("a stray roll is ignored", #seen == 2)
