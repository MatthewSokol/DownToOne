-- Right-click menus on unit frames: your own portrait starts a group deathroll (or practice), another
-- player's portrait (target, party, raid, focus, a name in chat) starts a duel.
local _, ns = ...

-- Forever's gamepad interface takes every menu into its secure focus; an addon entry there taints it.
-- Leave the game's menus alone while it's on (other Forever addons do the same).
local function GamepadUI()
  if GetCVar and GetCVar("InputDeviceInterfaceStyle") == "1" then return true end
  local styles, api = Enum and Enum.InputDeviceInterfaceType, C_InputInterfaceStyle
  return styles ~= nil and api ~= nil and api.GetCurrentStyle ~= nil and api.GetCurrentStyle() == styles.Gamepad
end

-- An addon's entries make the menu's layout run tainted, and tainted code can't do arithmetic on secret
-- numbers: when the clicked frame's position or the unit is secret (restricted content), Blizzard's own
-- layout errors ("execution tainted by 'DownToOne'"). Add nothing then, nor in combat.
local function Secret(v) return issecretvalue ~= nil and issecretvalue(v) end
local function Restricted(owner, ctx)
  if InCombatLockdown and InCombatLockdown() then return true end
  if Secret(ctx) or (type(ctx) == "table" and (Secret(ctx.unit) or Secret(ctx.name))) then return true end
  if type(owner) == "table" and owner.GetRect then
    local ok, left, bottom, width, height = pcall(owner.GetRect, owner)
    if not ok or Secret(left) or Secret(bottom) or Secret(width) or Secret(height) then return true end
  end
end
ns.MenuRestricted = Restricted

local function Header(root)
  root:CreateDivider()
  root:CreateTitle("Down to One")
end

local function SelfMenu(root)
  Header(root)
  if IsInGroup() then
    root:CreateButton("Start group deathroll", function() ns.OpenGroupLobby() end)
  end
  root:CreateButton("Practice deathroll", function() ns.StartPractice() end)
  root:CreateButton("Deathroll ledger", function() ns.ShowLedger() end)
  root:CreateButton("Deathroll history", function() ns.ShowHistory() end)
end

local function OtherMenu(root, ctx)
  local unit = ctx and ctx.unit
  if unit then
    if not UnitIsPlayer(unit) or UnitIsUnit(unit, "player") then return end
    Header(root)
    root:CreateButton("Deathroll duel", function() ns.ChallengeDuel(unit) end)
  elseif ctx and ctx.name then -- a name in chat or the friends list
    local name = ctx.server and ctx.server ~= "" and (ctx.name .. "-" .. ctx.server) or ctx.name
    if ns.ShortName(name) == ns.Me() then return end
    Header(root)
    root:CreateButton("Deathroll duel", function() ns.ChallengeDuel(nil, name) end)
  end
end

local TAGS = {
  MENU_UNIT_SELF = SelfMenu,
  MENU_UNIT_TARGET = OtherMenu, MENU_UNIT_PLAYER = OtherMenu, MENU_UNIT_PARTY = OtherMenu,
  MENU_UNIT_RAID_PLAYER = OtherMenu, MENU_UNIT_FOCUS = OtherMenu, MENU_UNIT_FRIEND = OtherMenu,
}

ns.Init(function()
  if not (Menu and Menu.ModifyMenu) then
    return ns.Log("basic", "this client has no unit menu API: use /dto group and /dto duel instead.")
  end
  for tag, build in pairs(TAGS) do
    -- The client may run a new modifier right away inside this call; wait for a real menu build.
    local registering = true
    Menu.ModifyMenu(tag, function(owner, root, ctx)
      if registering or type(root) ~= "table" or GamepadUI() then return end
      if Restricted(owner, ctx) then return end
      local ok, err = pcall(build, root, ctx)
      if not ok then ns.Log("verbose", "menu %s: %s", tag, tostring(err)) end
    end)
    registering = false
  end
end)
