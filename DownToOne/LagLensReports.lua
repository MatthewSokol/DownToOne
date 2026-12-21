-- LagLens (optional): what Down to One is doing when LagLens takes a lag snapshot. Read only, nothing
-- scanned: the running game, the lobby, a challenge, what's owed, and whether the window is animating.
-- No player names. Counts and marks are in Core.lua (ns.LagCount, ns.LagMark).
local _, ns = ...

ns.On("GAME_OVER", function(g) if not g.demo then ns.LagMark("game over") end end)

local function State()
  local g, db = ns.game, ns.db or {}
  local owed = 0
  for _ in pairs(db.ledger or {}) do owed = owed + 1 end
  return {
    game = g and g.state == "playing" and g.kind or "none",
    mode = g and g.state == "playing" and g.mode or "none",
    players = g and g.state == "playing" and #g.players or 0,
    number = g and g.state == "playing" and g.max or 0,
    animating = ns.UI and ns.UI.Busy and ns.UI.Busy() or false,
    lobby = ns.lobby ~= nil,
    challenge = ns.incoming ~= nil,
    dues = #(ns.dues or {}),
    ledger = owed,
    history = #(db.history or {}),
    demo = ns.demo ~= nil,
    autoRoll = db.autoRoll == true,
  }
end
ns.LagState = State

local LL = LagLens
if LL and LL.Provide then LL.Provide("DownToOne", State) end
