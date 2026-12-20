-- The demo tour: every step plays in the real frames, and nothing is rolled, sent, traded or saved.
STUB_PLAYER = "Kestrel"
DownToOneDB = { ledger = { Realone = 30000 }, stake = 20000, turnTimer = 0, chatLog = "basic", autoRoll = true }
LOGIN()
local ns = DownToOne
local function Snap(t, out, pre)
  out, pre = out or {}, pre or ""
  for k, v in pairs(t) do
    if type(v) == "table" then Snap(v, out, pre .. tostring(k) .. ".") else out[#out + 1] = pre .. tostring(k) .. "=" .. tostring(v) end
  end
  table.sort(out)
  return table.concat(out, ";")
end
local before = Snap(DownToOneDB)
local function Nothing(label)
  EXPECT(label .. ": no roll, chat, addon message or trade",
    #STUB_ROLLS == 0 and #STUB_SENT == 0 and #STUB_ADDON_SENT == 0 and STUB_TRADE_ASKED == nil)
end
local function Play() for _ = 1, 30 do UPDATE(DownToOneDemo, 0.5); SETTLE() end end

SLASH("demo")
EXPECT("the tour starts at step 1", ns.demo and ns.demo.step == 1 and DownToOneTourPanel:IsShown())
EXPECT("automatic features pause", ns.db.autoRoll == false)
UPDATE(DownToOneDemo, 0.1); SETTLE(); UPDATE(DownToOneDemo, 0.1)
local g = ns.game
EXPECT("duel: a 10g wager, my turn at 64", g and g.demo and g.stake == 100000 and g.max == 64 and g:IsMyTurn("Kestrel"))
EXPECT("duel: the turn countdown runs (timer off in settings)", ns.TurnSecondsLeft(GetTime()) ~= nil)
EXPECT("duel: made-up names show", ns.Display("DemoAldren") == "Demo Aldren" and ns.Display("Kestrel") == "You")
EXPECT("the window wears the DEMO marker", DownToOneFrame:IsShown())
DownToOneRollButton:Click(); Play()
Nothing("rolling in the tour")

SLASH("demo next"); Play()
EXPECT("won: YOU WON 25g", ns.lastBanner and ns.lastBanner.text == "YOU WON" and ns.lastBanner.amount == 250000)
EXPECT("won: the game is over", ns.game.state == "over")

SLASH("demo group"); UPDATE(DownToOneDemo, 0.1); SETTLE()
g = ns.game
EXPECT("group: elimination, 4 players, Brisa out, my turn", g.mode == "elim" and #g.players == 4 and g.out.DemoBrisa and g:IsMyTurn("Kestrel"))
SLASH("demo life"); UPDATE(DownToOneDemo, 0.1); SETTLE()
EXPECT("life: a life roll at 12", ns.game.mode == "life" and ns.game.max == 12)

SLASH("demo wager")
EXPECT("wager: the prompt is open", DownToOneWagerFrame:IsShown())
DownToOneWagerStart:Click()
Nothing("Start in the wager prompt")

SLASH("demo owe"); Play()
EXPECT("owe: the window offers to pay", ns.dues[1] and ns.dues[1].to == "DemoBrisa")
DownToOneRollButton:Click()
Nothing("Open trade in the tour")

SLASH("demo ledger")
EXPECT("ledger: four made-up rows", DownToOneLedgerFrame:IsShown() and DownToOneForgive4 ~= nil)
DownToOneForgive1:Click(); DownToOneForgive1:Click()

-- The guard: real actions are refused while the demo is on.
SLASH("practice"); SLASH("duel Somebody"); SLASH("group"); SLASH("pay")
ns.RollMine()
Nothing("practice, duel, group and pay")
EXPECT("the real saved data is untouched", Snap(DownToOneDB) == before)

SLASH("demo shots")
EXPECT("screenshot mode hides the tour panel", not DownToOneTourPanel:IsShown())
SLASH("demo group"); SLASH("demo won"); SLASH("demo owe")
EXPECT("screenshot mode lasts through step changes", not DownToOneTourPanel:IsShown())
EXPECT("screenshot mode makes the window solid", select(4, DownToOneFrame:GetBackdropColor()) == 1)
EXPECT("the pay hint is short and says to type the gold", ns.UI.w.turn:GetText() == "Open the trade, type the gold, press Trade.", ns.UI.w.turn:GetText())
SLASH("demo ledger")
EXPECT("the ledger is solid too", select(4, DownToOneLedgerFrame:GetBackdropColor()) == 1)
SLASH("demo shots")
EXPECT("screenshot mode off puts the window's own alpha back", math.abs(select(4, DownToOneFrame:GetBackdropColor()) - 0.92) < 1e-6)
SLASH("demo next")
EXPECT("after the ledger comes history", ns.demo and ns.demo.step == #ns.Demo.STEPS and DownToOneHistoryFrame:IsShown())
SLASH("demo next")
EXPECT("Finish ends the tour", ns.demo == nil and not DownToOneTourPanel:IsShown())
EXPECT("everything is back", ns.db == DownToOneDB and ns.db.autoRoll == true and ns.db.ledger.Realone == 30000
  and ns.Display("DemoAldren") == "DemoAldren" and ns.game == nil)
EXPECT("still nothing saved", Snap(DownToOneDB) == before)

-- A running game keeps the tour away.
ns.StartGame(ns.Game.New({ kind = "duel", players = { "Brisa", "Kestrel" } }))
SLASH("demo")
EXPECT("no tour during a real game", ns.demo == nil)

-- The tour panel: the step's lines, beside the frame the step shows; once dragged, it stays put.
SLASH("demo off"); ns.game = nil
SLASH("demo ledger")
EXPECT("the panel shows the step's lines", (ns.Demo.PanelText() or ""):find("Forgive", 1, true) ~= nil)
DownToOneTourPanel:GetScript("OnDragStop")(DownToOneTourPanel)
EXPECT("a dragged panel stays put", ns.demo.panelMoved)
SLASH("demo off")
