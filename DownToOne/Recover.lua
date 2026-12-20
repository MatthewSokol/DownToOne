-- Recovery: a game that can't go on gets an End game button (in the window's second button), so nobody is
-- left stuck. A game can't go on when a player went offline, left the group or left the game, or when the
-- player whose turn it is hasn't rolled for the turn time (the turn timer, or a minute with it off).
-- Ending never moves gold: stakes only go on the ledger when a game finishes.
local _, ns = ...

local STALL_DEFAULT = 60 -- seconds before a turn nobody rolls counts as stuck, with the turn timer off
local turnKey, turnSince, lastTrouble

function ns.StallSeconds()
  local s = ns.db and ns.db.turnTimer or 0
  return s > 0 and s or STALL_DEFAULT
end

-- The party or raid unit of a player, by short name.
local function UnitFor(name)
  local n = GetNumGroupMembers and GetNumGroupMembers() or 0
  if n == 0 then return nil end
  local raid = IsInRaid()
  for i = 1, raid and n or n - 1 do
    local unit = (raid and "raid" or "party") .. i
    local unitName = UnitName(unit)
    if unitName and ns.ShortName(unitName) == name then return unit end
  end
end

-- Who has gone: offline, or out of the group they were in when the game ran. Players already out of the
-- game don't count, and someone who comes back online is back.
local function CheckRoster(g)
  g.gone, g.grouped = g.gone or {}, g.grouped or {}
  for _, p in ipairs(g.players) do
    if p ~= ns.Me() and not g.out[p] and g.gone[p] ~= "left the game" then
      local unit = UnitFor(p)
      if unit then
        g.grouped[p] = true
        if UnitIsConnected and not UnitIsConnected(unit) then g.gone[p] = "went offline" else g.gone[p] = nil end
      elseif g.grouped[p] then
        g.gone[p] = "left the group"
      end
    end
  end
end

-- What stops the game, as a line for the window ("Brisa went offline"), or nil when nothing does.
function ns.GameTrouble()
  local g = ns.game
  if not g or g.state ~= "playing" or g.kind == "solo" or g.demo or ns.demo then return nil end
  for _, p in ipairs(g.players) do
    local why = g.gone and g.gone[p]
    if why and not g.out[p] then return ns.Display(p) .. " " .. why end
  end
  if g.waiting and #g.history == 0 then return nil end -- a challenge has its own timeout
  local who = g:Expect()
  if who and who ~= ns.Me() and turnKey == g.id .. ":" .. #g.history
    and GetTime() - turnSince >= ns.StallSeconds() then
    return ns.Display(who) .. " hasn't rolled"
  end
end

local elapsedSince = 0
local driver = CreateFrame("Frame", "DownToOneRecover")
driver:SetScript("OnUpdate", function(_, elapsed)
  elapsedSince = elapsedSince + elapsed
  if elapsedSince < 1 then return end
  elapsedSince = 0
  local g = ns.game
  if not g or g.state ~= "playing" or g.kind == "solo" or g.demo or ns.demo then
    lastTrouble = nil
    return
  end
  local key = g.id .. ":" .. #g.history
  if key ~= turnKey then turnKey, turnSince = key, GetTime() end
  CheckRoster(g)
  local trouble = ns.GameTrouble()
  if trouble ~= lastTrouble then
    lastTrouble = trouble
    if trouble then ns.Print("%s. Wait, or click End game in the window (nobody pays).", trouble) end
    if ns.UI.Refresh then ns.UI.Refresh() end
  end
end)
