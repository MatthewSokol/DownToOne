-- The deathroll rules, with no UI: who rolls next, what range, who is out, who won and what they get.
-- One game at a time lives in ns.game; Rolls.lua feeds it every roll line it reads.
local _, ns = ...

local Game = {}
Game.__index = Game
ns.Game = Game

-- opts: kind "duel"|"group"|"solo" (practice: roll down alone), mode "first"|"elim"|"life" (duels: "first" or
-- "life"; a life roll is won by the first player to roll a 1), start, stake (copper per player),
-- players (short names, in turn order; players[1] rolls first), host, id.
function Game.New(opts)
  local g = setmetatable({}, Game)
  g.kind = opts.kind or "group"
  local mode = (opts.mode == "elim" or opts.mode == "life") and opts.mode or "first"
  if g.kind == "duel" and mode == "elim" then mode = "first" end
  if g.kind == "solo" and mode == "elim" then mode = "first" end
  g.mode = mode
  g.start = math.max(2, math.floor(opts.start or 1000))
  g.max = g.start
  g.stake = opts.stake or 0
  g.host = opts.host
  g.id = opts.id or tostring(math.random(100000, 999999))
  g.players, g.out = {}, {}
  for i, name in ipairs(opts.players or {}) do g.players[i] = name end
  g.turn = 1
  g.state = "playing"
  g.history = {}
  return g
end

function Game:IsIn(name)
  for _, p in ipairs(self.players) do if p == name then return true end end
  return false
end

function Game:Alive()
  local t = {}
  for _, p in ipairs(self.players) do if not self.out[p] then t[#t + 1] = p end end
  return t
end

-- Who rolls next and the range they roll. players[1] opens: in a duel, the challenged player, whose
-- first roll accepts the challenge.
function Game:Expect()
  if self.state ~= "playing" then return nil end
  return self.players[self.turn], self.max
end

function Game:IsMyTurn(me)
  if self.state ~= "playing" or not self:IsIn(me) or self.out[me] then return false end
  local who = self:Expect()
  return who == nil or who == me
end

-- The next player still in after index i, wrapping round.
function Game:NextAfter(i)
  local n = #self.players
  for step = 1, n do
    local j = (i - 1 + step) % n + 1
    if not self.out[self.players[j]] then return j end
  end
  return i
end

local function indexOf(list, name)
  for i, p in ipairs(list) do if p == name then return i end end
end

-- What a player wins or pays when the game ends.
--   duel: the loser pays the stake to the winner.
--   first: the loser pays the stake to every other player.
--   elim: everyone bought in, the last one standing takes the pot.
function Game:Payout()
  local n = #self.players
  if self.mode == "life" then return { each = self.stake, winnerGets = self.stake * (n - 1) } end
  if self.mode == "elim" then return { pot = self.stake * n, each = self.stake } end
  return { each = self.stake, loserPays = self.stake * (n - 1) }
end

-- The pot or prize shown in the YOU WON banner for one winner.
function Game:Prize()
  if self.mode == "elim" then return self.stake * #self.players end
  if self.mode == "life" then return self.stake * (#self.players - 1) end
  return self.stake
end

-- Feeds one roll line in. Returns an event table when the roll belongs to this game, else nil, reason.
-- ev = { player, roll, max, result = "survive"|"out", over, winners, loser, reset, nextPlayer, nextMax,
--        aliveBefore }
function Game:OnRoll(name, roll, low, high)
  if self.state ~= "playing" then return nil, "not playing" end
  if low ~= 1 or high ~= self.max then return nil, "range" end
  if not self:IsIn(name) or self.out[name] then return nil, "not a player" end
  local who = self:Expect()
  if who and who ~= name then return nil, "out of turn" end

  local aliveBefore = #self:Alive()
  local ev = { player = name, roll = roll, max = high, aliveBefore = aliveBefore }
  self.history[#self.history + 1] = { player = name, roll = roll, max = high }
  local i = indexOf(self.players, name)

  if roll > 1 then
    ev.result = "survive"
    self.max = roll
    self.turn = self:NextAfter(i)
  elseif self.mode == "life" then
    -- A life roll: the first 1 wins, and everyone else loses at once.
    ev.result = "win"
    self.state, ev.over = "over", true
    ev.winners, self.winners = { name }, { name }
    ev.losers = {}
    for _, p in ipairs(self:Alive()) do if p ~= name then ev.losers[#ev.losers + 1] = p end end
  else
    ev.result = "out"
    self.out[name] = true
    ev.loser = name
    local alive = self:Alive()
    if self.kind == "solo" then
      self.state, ev.over, ev.winners, self.winners = "over", true, {}, {}
    elseif self.mode == "first" or #alive <= 1 then
      self.state = "over"
      ev.over = true
      if self.mode == "first" then
        ev.winners = alive
      else
        ev.winners = { alive[1] }
      end
      self.winners = ev.winners
    else
      ev.reset = true
      self.max = self.start
      self.turn = self:NextAfter(i)
    end
  end
  if not ev.over then
    ev.nextPlayer, ev.nextMax = self.players[self.turn], self.max
  end
  return ev
end

-- How a player sees the game: "duel" in a duel or when they are one of the last two still in a
-- group game, "group" otherwise, "spectator" when they aren't playing.
function Game:ViewFor(me, aliveCount)
  if not self:IsIn(me) then return "spectator" end
  if self.kind == "duel" then return "duel" end
  aliveCount = aliveCount or #self:Alive()
  if not self.out[me] and aliveCount == 2 then return "duel" end
  return "group"
end

-- What the screen does for one roll event, seen by `me`. Returns a list of steps, each
-- { flash = "red"|"blue"|"green"|nil, text = "...", big = bool, amount = copper|nil }.
--   red: someone is eliminated in a group, or you are eliminated in a duel (or the final two)
--   blue: you survive your roll
--   green: you win, or someone wins a group game
function Game:Reaction(ev, me)
  local steps = {}
  local wasIn = self:IsIn(me)
  local view = wasIn and (self.kind == "duel" or (ev.aliveBefore == 2 and (not self.out[me] or ev.player == me)))
    and "duel" or (wasIn and "group" or "spectator")

  local function iWon()
    for _, w in ipairs(ev.winners or {}) do if w == me then return true end end
    return false
  end

  if ev.result == "survive" then
    if ev.player == me then
      steps[#steps + 1] = { flash = "blue", text = "You survive: " .. ev.roll }
    else
      steps[#steps + 1] = { text = ns.Display(ev.player) .. " survives: " .. ev.roll }
    end
    return steps
  end

  -- A life roll's 1 wins: green for the winner (and onlookers), red for everyone it beat.
  if ev.result == "win" then
    if ev.player == me then
      local prize = self:Prize()
      steps[#steps + 1] = { flash = "green", text = "YOU WON", big = true, amount = prize > 0 and prize or nil,
        sub = (self.kind == "solo" and #self.history .. " rolls") or nil }
    elseif wasIn then
      steps[#steps + 1] = { flash = "red", text = "YOU LOST", big = true, amount = self.stake > 0 and self.stake or nil }
      if view == "group" then
        steps[#steps + 1] = { flash = "green", text = ns.Display(ev.player) .. " wins" }
      end
    else
      steps[#steps + 1] = { flash = "green", text = ns.Display(ev.player) .. " wins" }
    end
    return steps
  end

  -- Someone rolled a 1.
  if self.kind == "solo" then
    steps[#steps + 1] = { flash = "red", text = "DOWN TO ONE", big = true, sub = #self.history .. " rolls" }
    return steps
  end
  if view == "duel" then
    if ev.player == me then
      local owe = self.mode == "first" and self:Payout().loserPays or nil
      steps[#steps + 1] = { flash = "red", text = "YOU LOST", big = true, amount = (owe and owe > 0) and owe or nil }
    else
      steps[#steps + 1] = { flash = "green", text = "YOU WON", big = true, amount = self:Prize() > 0 and self:Prize() or nil }
    end
    return steps
  end

  -- Group view (or a spectator): red for the elimination, then green if the game is over.
  steps[#steps + 1] = { flash = "red", text = ev.player == me and "YOU'RE OUT" or (ns.Display(ev.player) .. " is out!"),
    big = ev.player == me }
  if ev.over then
    if iWon() then
      steps[#steps + 1] = { flash = "green", text = "YOU WON", big = true, amount = self:Prize() > 0 and self:Prize() or nil }
    elseif ev.player == me and self.mode == "first" then
      local owe = self:Payout().loserPays
      steps[#steps + 1] = { text = "YOU LOST", big = true, amount = owe > 0 and owe or nil }
    else
      local names = ns.DisplayList(ev.winners)
      steps[#steps + 1] = { flash = "green", text = names .. (#(ev.winners or {}) > 1 and " win" or " wins"), big = false }
    end
  elseif ev.reset then
    steps[#steps + 1] = { text = "Back to " .. self.start .. ": " .. ns.Display(ev.nextPlayer) .. " rolls" }
  end
  return steps
end

-- Feeds the running game from every roll line.
ns.On("RAW_ROLL", function(name, roll, low, high)
  local g = ns.game
  if not g then return end
  local ev, why = g:OnRoll(name, roll, low, high)
  if not ev then
    ns.Log("verbose", "roll ignored (%s): %s %d (%d-%d)", why, name, roll, low, high)
    return
  end
  ns.Log("verbose", "%s rolls %d (1-%d)%s", name, roll, high, ev.result == "out" and " and is out" or "")
  ns.Fire("ROLL", g, ev)
  if ev.over then ns.Fire("GAME_OVER", g, ev) end
end)
