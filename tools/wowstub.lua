-- Minimal WoW Forever (16001) API stubs: enough to load Down to One, run games and fire rolls.
-- Smoke scripts set up the group (STUB_GROUP) and saved variables, then call LOGIN().

-- Only events that exist on Forever: registering an unknown event throws in game and stops the file
-- loading, so the stub does the same. Check an event exists before adding it here.
KNOWN_EVENTS = { ADDON_LOADED = true, PLAYER_LOGIN = true, CHAT_MSG_SYSTEM = true, CHAT_MSG_ADDON = true,
  GROUP_ROSTER_UPDATE = true, CHAT_MSG_PARTY = true, CHAT_MSG_PARTY_LEADER = true, CHAT_MSG_RAID = true,
  CHAT_MSG_RAID_LEADER = true, CHAT_MSG_WHISPER = true, TRADE_SHOW = true, TRADE_CLOSED = true,
  TRADE_MONEY_CHANGED = true, TRADE_ACCEPT_UPDATE = true, UI_INFO_MESSAGE = true, PLAYER_TARGET_CHANGED = true,
  ADDON_ACTION_BLOCKED = true, ADDON_ACTION_FORBIDDEN = true, PLAYER_ENTERING_WORLD = true,
  PLAYER_REGEN_ENABLED = true }

local frames = {}
local function stub(name)
  local o = { __name = name }
  return setmetatable(o, { __index = function(t, k)
    return function(self, ...)
      local a = { ... }
      if k == "CreateTexture" or k == "CreateFontString" or k == "CreateAnimationGroup" or k == "CreateAnimation" then
        return stub(name .. "." .. k)
      end
      if k == "GetFontString" then
        local fs = rawget(t, "__fs") or stub(name .. ".FontString"); rawset(t, "__fs", fs); return fs
      end
      if k == "GetStringWidth" or k == "GetWidth" or k == "GetHeight" then return 40 end
      if k == "GetText" then return rawget(t, "__text") or "" end
      if k == "SetText" then rawset(t, "__text", a[1]); return end
      if k == "IsShown" or k == "IsVisible" then return rawget(t, "__shown") or false end
      if k == "Show" then rawset(t, "__shown", true); return end
      if k == "Hide" then rawset(t, "__shown", false); return end
      if k == "SetShown" then rawset(t, "__shown", a[1] and true or false); return end
      if k == "SetScript" then rawset(t, "__s_" .. a[1], a[2]); return end
      if k == "HookScript" then rawset(t, "__s_" .. a[1], a[2]); return end
      if k == "GetScript" then return rawget(t, "__s_" .. a[1]) end
      if k == "RegisterEvent" then
        if not KNOWN_EVENTS[a[1]] then error("Frame:RegisterEvent(): Attempt to register unknown event \"" .. tostring(a[1]) .. "\"", 2) end
        local ev = rawget(t, "__ev") or {}; ev[a[1]] = true; rawset(t, "__ev", ev); return
      end
      if k == "UnregisterEvent" then local ev = rawget(t, "__ev"); if ev then ev[a[1]] = nil end return end
      if k == "SetBackdropColor" then rawset(t, "__bg", a); return end
      if k == "GetBackdropColor" then local c = rawget(t, "__bg") or {}; return c[1], c[2], c[3], c[4] end
      if k == "SetChecked" then rawset(t, "__checked", a[1] and true or false); return end
      if k == "GetChecked" then return rawget(t, "__checked") or false end
      if k == "SetValue" then rawset(t, "__value", a[1]); return end
      if k == "GetValue" then return rawget(t, "__value") or 0 end
      if k == "IsEnabled" then return rawget(t, "__disabled") ~= true end
      if k == "Enable" then rawset(t, "__disabled", false); return end
      if k == "Disable" then rawset(t, "__disabled", true); return end
      if k == "SetEnabled" then rawset(t, "__disabled", not a[1]); return end
      if k == "IsPlaying" then return false end
      if k == "Click" then local fn = rawget(t, "__s_OnClick"); if fn then fn(t, a[1] or "LeftButton") end return end
      return nil
    end
  end })
end
STUB_FRAME = stub

function CreateFrame(kind, name, parent, template)
  local f = stub(name or kind)
  frames[#frames + 1] = f
  if name then _G[name] = f end
  if template == "UICheckButtonTemplate" then rawset(f, "Text", stub((name or kind) .. ".Text")) end
  return f
end

function FIRE(event, ...)
  for _, f in ipairs(frames) do
    local ev, fn = rawget(f, "__ev"), rawget(f, "__s_OnEvent")
    if ev and ev[event] and fn then
      local ok, err = xpcall(fn, debug.traceback, f, event, ...)
      if not ok then print("ERROR in " .. event .. ": " .. err) end
    end
  end
end

-- CALL runs a function and reports a crash; EXPECT checks a condition.
function CALL(label, fn, ...)
  if type(fn) ~= "function" then return print("ERROR " .. label .. ": not a function") end
  local ok, err = xpcall(fn, debug.traceback, ...)
  if not ok then print("ERROR " .. label .. ": " .. err) end
end
function EXPECT(label, cond, detail)
  print((cond and "ok    " or "FAIL  ") .. label .. ((not cond and detail) and (": " .. tostring(detail)) or ""))
end

-- C_Timer: callbacks queue up; RUN_TIMERS() drains them (including ones they add), like time passing.
local timers = {}
STUB_NOW = 1000
-- Timers longer than 10 s (timeouts) wait until EXPIRE() runs them.
local later = {}
C_Timer = {
  After = function(d, fn) if d > 10 then later[#later + 1] = fn else timers[#timers + 1] = fn end end,
  NewTimer = function(d, fn) local t = { Cancel = function(self) self.cancelled = true end }
    C_Timer.After(d, function() if not t.cancelled then fn(t) end end); return t end,
}
function EXPIRE()
  for _, fn in ipairs(later) do timers[#timers + 1] = fn end
  later = {}
  RUN_TIMERS()
end
function RUN_TIMERS()
  local n = 0
  while #timers > 0 and n < 1000 do
    local fn = table.remove(timers, 1); n = n + 1
    STUB_NOW = STUB_NOW + 1
    local ok, err = xpcall(fn, debug.traceback)
    if not ok then print("ERROR in timer: " .. err) end
  end
end
GetTime = function() return STUB_NOW end
time = os.time
debugprofilestop = function() return 0 end

-- The player and their group. STUB_GROUP = { "Aldren", "Brisa", ... } (the player first).
STUB_PLAYER = "Aldren"
STUB_GROUP = { "Aldren" }
STUB_RAID = false
STUB_TARGET = nil
UnitName = function(unit)
  if unit == "player" then return STUB_PLAYER, STUB_PLAYER_SECOND end
  if unit == "target" then return STUB_TARGET end
  if unit == "NPC" then return STUB_TRADE and STUB_TRADE.with end
  if unit == "focus" then return nil end
  local i = unit:match("^party(%d)$") or unit:match("^raid(%d+)$")
  if i then
    if unit:find("party") then return STUB_GROUP[tonumber(i) + 1] end
    return STUB_GROUP[tonumber(i)]
  end
  return nil
end
STUB_OFFLINE = {} -- names that are offline
UnitIsConnected = function(unit) local n = UnitName(unit); return n ~= nil and not STUB_OFFLINE[n] end
UnitIsPlayer = function(unit) return UnitName(unit) ~= nil end
UnitExists = function(unit) return UnitName(unit) ~= nil end
UnitIsUnit = function(a, b) return UnitName(a) == UnitName(b) end
UnitIsGroupLeader = function(unit) return UnitName(unit) == STUB_GROUP[1] end
IsInGroup = function() return #STUB_GROUP > 1 end
IsInRaid = function() return STUB_RAID end
GetNumGroupMembers = function() return #STUB_GROUP > 1 and #STUB_GROUP or 0 end
Ambiguate = function(name) return (name:gsub("%-.*$", "")) end

-- Rolls: RandomRoll posts the system line the server would send; STUB_ROLL sets the next result.
RANDOM_ROLL_RESULT = "%s rolls %d (%d-%d)"
STUB_ROLLS = {}
function RandomRoll(low, high)
  local r = STUB_ROLL or high
  STUB_ROLL = nil
  STUB_ROLLS[#STUB_ROLLS + 1] = { low = low, high = high, roll = r }
  FIRE("CHAT_MSG_SYSTEM", RANDOM_ROLL_RESULT:format(STUB_ROLL_NAME or STUB_PLAYER, r, low, high))
end
-- Another player's roll, as the system line everyone nearby sees.
function ROLL_AS(name, roll, high, low)
  FIRE("CHAT_MSG_SYSTEM", RANDOM_ROLL_RESULT:format(name, roll, low or 1, high))
end

-- Chat: everything sent is kept in STUB_SENT / STUB_ADDON_SENT.
STUB_SENT, STUB_ADDON_SENT = {}, {}
SendChatMessage = function(msg, chan, _, target) STUB_SENT[#STUB_SENT + 1] = { msg = msg, chan = chan, target = target } end
C_ChatInfo = {
  RegisterAddonMessagePrefix = function() return true end,
  SendAddonMessage = function(prefix, msg, chan, target)
    STUB_ADDON_SENT[#STUB_ADDON_SENT + 1] = { prefix = prefix, msg = msg, chan = chan, target = target }
    return true
  end,
}

-- Money and trade
STUB_MONEY = 1000000
GetMoney = function() return STUB_MONEY end
GetCoinTextureString = function(c) return c .. "c" end
STUB_TRADE = nil -- { with = "Brisa", mine = 0, theirs = 0 }
InitiateTrade = function(unit) STUB_TRADE_ASKED = unit end
-- The game forbids addons from setting trade gold (ADDON_ACTION_FORBIDDEN), so any call is a test failure.
SetTradeMoney = function() print("ERROR addon called the protected SetTradeMoney") end
C_TradeInfo = { SetTradeMoney = SetTradeMoney }
-- The trade window's gold box: the addon may focus it; the player types the amount (TYPE_TRADE_GOLD).
-- The trade money boxes are forbidden objects in game: touching them is an error.
TradePlayerInputMoneyFrameGold = setmetatable({}, { __index = function(_, k) print("ERROR: forbidden object TradePlayerInputMoneyFrameGold." .. tostring(k)); STUB_FORBIDDEN_TOUCHED = true end })
function TYPE_TRADE_GOLD(c)
  STUB_TRADE.mine = c
  FIRE("TRADE_MONEY_CHANGED")
  RUN_TIMERS()
end
GetPlayerTradeMoney = function() return STUB_TRADE and STUB_TRADE.mine or 0 end
GetTargetTradeMoney = function() return STUB_TRADE and STUB_TRADE.theirs or 0 end
ERR_TRADE_COMPLETE = "Trade complete."

-- Sound
SOUNDKIT = setmetatable({}, { __index = function(_, k) return 1 end })
PlaySound = function(id) STUB_LAST_SOUND = id end
PlaySoundFile = function() end

-- Menus (11.0 Menu API): Menu.ModifyMenu keeps the builders; OPEN_MENU runs one for a tag.
STUB_MENUS = {}
Menu = { ModifyMenu = function(tag, fn) STUB_MENUS[tag] = fn; return { Unregister = function() STUB_MENUS[tag] = nil end } end }
function OPEN_MENU(tag, contextData)
  local items = {}
  local root = {
    CreateDivider = function() end,
    CreateTitle = function(_, text) items[#items + 1] = { title = text } end,
    CreateButton = function(_, text, fn) local b = { text = text, fn = fn }; items[#items + 1] = b; return b end,
  }
  if STUB_MENUS[tag] then STUB_MENUS[tag](nil, root, contextData or {}) end
  return items
end

-- Settings panel (Dragonflight-style API, which Forever has)
Settings = {
  RegisterCanvasLayoutCategory = function(panel, name)
    STUB_CATEGORY = { panel = panel, name = name, GetID = function() return 42 end }
    return STUB_CATEGORY
  end,
  RegisterAddOnCategory = function() end,
  OpenToCategory = function(id) STUB_OPENED = id end,
}

SlashCmdList = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) LAST_CHAT = msg; print("[chat] " .. msg) end }
UIErrorsFrame = { AddMessage = function(_, msg) print("[error frame] " .. msg) end }
GameTooltip = stub("GameTooltip")
GameTooltip_Hide = function() end
UIParent = stub("UIParent")
TradeFrame = CreateFrame("Frame", "TradeFrame")
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
C_AddOns = { GetAddOnMetadata = function(_, key) return key == "Version" and "test" or nil end }
issecretvalue = function() return false end
STUB_COMBAT = false
InCombatLockdown = function() return STUB_COMBAT end

-- Optional globals the addon checks for on purpose; reading them while they're nil is fine.
local OPTIONAL = { LAST_CHAT = true, DownToOneDB = true, GetAddOnMetadata = true, MenuUtil = true,
  InterfaceOptions_AddCategory = true, STUB_ROLL = true, STUB_TRADE_ASKED = true, STUB_LAST_SOUND = true,
  STUB_OPENED = true, STUB_CATEGORY = true, LibStub = true, MoneyInputFrame_SetCopper = true,
  TradePlayerInputMoneyFrame = true, StaticPopup_Show = true, STUB_FORBIDDEN_TOUCHED = true, C_InputInterfaceStyle = true, STUB_TARGET = true, STUB_PLAYER_SECOND = true, STUB_ROLL_NAME = true,
  GetRealmName = true }
setmetatable(_G, { __index = function(_, k)
  if OPTIONAL[k] then return nil end
  print("UNDEFINED global read: " .. tostring(k))
end })

-- Loads the addon's files in .toc order, like the client: each gets (addonName, namespace).
function LOAD_ADDON()
  local ns = {}
  for _, f in ipairs(ADDON_FILES) do
    local chunk, err = load(f.src, "@" .. f.name)
    if not chunk then
      print("COMPILE ERROR " .. err)
    else
      local ok, e = xpcall(chunk, debug.traceback, ADDON_NAME, ns)
      if not ok then print("LOAD ERROR " .. f.name .. ": " .. e) end
    end
  end
end

-- Login the way the client does it.
function LOGIN()
  LOAD_ADDON()
  FIRE("ADDON_LOADED", ADDON_NAME)
  FIRE("PLAYER_LOGIN")
  RUN_TIMERS()
end

function SLASH(msg) CALL("/dto " .. msg, SlashCmdList.DOWNTOONE, msg); RUN_TIMERS() end

tinsert, tremove = table.insert, table.remove
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
UISpecialFrames = {}

-- Runs a frame's OnUpdate for `seconds` of game time, in 50 ms steps (spins, glides, flashes).
function UPDATE(f, seconds)
  local fn = rawget(f, "__s_OnUpdate")
  local t = 0
  while fn and t < seconds do
    CALL("OnUpdate " .. rawget(f, "__name"), fn, f, 0.05)
    t = t + 0.05
    fn = rawget(f, "__s_OnUpdate")
  end
end
-- Plays out every pending reveal: the spin, then the timers after it.
function SETTLE()
  for _ = 1, 20 do UPDATE(DownToOneFrame, 4); RUN_TIMERS() end
end
GetCVar = function() return "0" end
Enum = {}

-- UIDropDownMenu: Initialize keeps the builder; DROPDOWN(dd) builds it and returns the buttons.
UIDropDownMenu_SetWidth = function() end
UIDropDownMenu_SetText = function(dd, text) rawset(dd, "__ddtext", text) end
UIDropDownMenu_CreateInfo = function() return {} end
UIDropDownMenu_Initialize = function(dd, fn) rawset(dd, "__init", fn) end
CloseDropDownMenus = function() end
local ddButtons
UIDropDownMenu_AddButton = function(info) ddButtons[#ddButtons + 1] = info end
function DROPDOWN(dd) ddButtons = {}; rawget(dd, "__init")(dd, 1); return ddButtons end

-- Trades: OPEN_TRADE(name) as if the window opened with them; COMPLETE_TRADE(theirs) finishes it,
-- with the events in the client's order (money, close, then "Trade complete").
function OPEN_TRADE(name) STUB_TRADE = { with = name, mine = 0, theirs = 0 }; FIRE("TRADE_SHOW"); RUN_TIMERS() end
function COMPLETE_TRADE(theirs)
  STUB_TRADE.theirs = theirs or 0
  FIRE("TRADE_MONEY_CHANGED"); FIRE("TRADE_ACCEPT_UPDATE", 1, 1)
  FIRE("TRADE_CLOSED")
  FIRE("UI_INFO_MESSAGE", 0, ERR_TRADE_COMPLETE)
  STUB_TRADE = nil
  RUN_TIMERS()
end

-- Clicks Start on the wager prompt if it's open (starting a group game or a duel opens it).
function START_PROMPT()
  local f, b = rawget(_G, "DownToOneWagerFrame"), rawget(_G, "DownToOneWagerStart")
  if f and b and f:IsShown() then b:Click() end
  RUN_TIMERS()
end
