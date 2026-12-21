-- Down to One: namespace, saved settings, chat output, chat logging and the slash command.
local ADDON, ns = ...
DownToOne = ns
ns.ADDON = ADDON

local ICON = "Interface\\AddOns\\DownToOne\\Icon"
ns.ICON = ICON

-- Settings the player can change; only these keys get defaults. chatLog is left out on purpose:
-- only a choice the player made is saved, so the default follows the build (see ChatLevel).
local DEFAULTS = {
  start = 1000,        -- starting number for new games
  mode = "first",      -- group mode: "first" (first to 1 loses, pays everyone) or "elim" (elimination pot)
  stake = 0,           -- copper per player; 0 plays for fun
  fast = false,        -- skip the suspense reveal (buried in settings)
  autoRoll = false,    -- roll my turn by itself (buried in settings; the player asked for it)
  duelMode = "first",  -- duel game type: "first" (deathroll) or "life"
  turnTimer = 20,      -- seconds of countdown per turn (0 = off); it only shows time
  flash = true,        -- full-screen color flashes
  sound = true,
}
ns.DEFAULTS = DEFAULTS

-- LagLens (optional): counts and marks for its lag snapshots, so a hitch can be matched to our work.
-- Each does nothing without LagLens. Keys and marks are our own words, never names or chat text.
function ns.LagCount(key, n)
  local LL = LagLens
  if LL and LL.Count then LL.Count("DownToOne", key, n) end
end
function ns.LagMark(text)
  local LL = LagLens
  if LL and LL.Mark then LL.Mark("DownToOne", text) end
end

local function Print(msg, ...)
  if select("#", ...) > 0 then msg = msg:format(...) end
  DEFAULT_CHAT_FRAME:AddMessage("|T" .. ICON .. ":0|t |cff7fff3fDown to One|r: " .. msg)
end
ns.Print = Print

-- Chat logging (wow-mod-dev ui.md §5): off, basic or verbose. Features, warnings and command
-- replies always use Print; Log("basic") is for routine lines, Log("verbose") for debugging detail.
local LOG_LEVELS = { off = 0, basic = 1, verbose = 2 }
ns.LOG_LEVELS = LOG_LEVELS

-- Only a clean release tag (1.2.0 or v1.2.0) is a release; describe output, a hash, candidate/...,
-- dev, "" and the unfilled @project-version@ are dev builds.
function ns.IsDevVersion(v)
  return (v or ""):match("^v?%d+%.%d+%.%d+$") == nil
end

function ns.IsDevBuild()
  local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  if get and get(ADDON, "X-Dev-Build") then return true end
  return ns.IsDevVersion(get and get(ADDON, "Version"))
end

function ns.ChatLevel()
  local db = ns.db
  return (db and LOG_LEVELS[db.chatLog or ""] and db.chatLog) or "off"
end

local function LogText()
  local level = ns.ChatLevel()
  if ns.db and LOG_LEVELS[ns.db.chatLog or ""] then return level end
  return level .. " (the default)"
end

-- Every logged line is kept (the last 200) for Mechanic's console, whatever the chat level.
ns.debugBuffer = {}
function ns.Log(level, msg, ...)
  if select("#", ...) > 0 then msg = msg:format(...) end
  local buf = ns.debugBuffer
  buf[#buf + 1] = msg
  if #buf > 200 then table.remove(buf, 1) end
  if ns.OnDebug then ns.OnDebug(msg) end
  if LOG_LEVELS[ns.ChatLevel()] >= LOG_LEVELS[level] then
    Print(level == "verbose" and ("|cff888888[debug]|r " .. msg) or msg)
  end
end

function ns.SetChatLevel(level)
  ns.db.chatLog = level
end

-- /dto debug: verbose on, then back to the level saved before it (basic if unknown), never to the
-- default, so a saved basic isn't lost.
function ns.ToggleVerbose()
  local db = ns.db
  if db.chatLog == "verbose" then
    db.chatLog, db.chatLogBefore = db.chatLogBefore or "basic", nil
  else
    db.chatLogBefore, db.chatLog = db.chatLog, "verbose"
  end
end

-- Once: versions before 0.0.2 showed basic on dev builds without saving it. An existing dev install
-- with no saved choice keeps basic; a fresh install (no saved table at load) starts at off.
function ns.MigrateChatLevel(fresh)
  local db = ns.db
  if db.chatLogMigrated then return end
  if not fresh and db.chatLog == nil and ns.IsDevBuild() then db.chatLog = "basic" end
  db.chatLogMigrated = true
end

-- The demo tour's guard (Demo.lua): while it's on, nothing that rolls, trades, starts a real game or
-- sends anything goes through. Every such action starts with `if ns.DemoBlocks() then return end`.
function ns.DemoBlocks()
  if not ns.demo then return false end
  Print("not in demo mode: /dto demo off ends the tour.")
  return true
end

-- Player names. Games keep one short name per player: no realm ("Name-Realm" from other realms),
-- and only the first word, because some clients show a full name with a surname ("Name Surname")
-- in roll lines while UnitName gives just the name.
function ns.ShortName(name)
  if not name or (issecretvalue and issecretvalue(name)) then return nil end
  if Ambiguate then name = Ambiguate(name, "short") end
  name = name:gsub("%-.*$", "")
  return name:match("^(%S+)") or name
end

-- The player's own short name. (UnitName returns more than one value: keep only the first.)
function ns.Me()
  return ns.ShortName((UnitName("player")))
end

-- Full names. Some clients give characters a surname ("Name Surname"), shown in roll lines. Games
-- match players by their short name (the key); the full name is shown wherever a player appears,
-- once the addon has seen it in a roll line, chat or another player's addon message. Kept in
-- DownToOneDB.names so they're known before the first roll next time.
ns.fullNames = {}
function ns.LearnName(raw)
  if type(raw) ~= "string" or (issecretvalue and issecretvalue(raw)) then return end
  local full = raw:gsub("%-.*$", ""):match("^%s*(.-)%s*$")
  local key = ns.ShortName(full)
  if not key or not full:find(" ", 1, true) or ns.fullNames[key] == full then return end
  ns.fullNames[key] = full
  if ns.db then
    ns.db.names = ns.db.names or {}
    ns.db.names[key] = full
  end
end

function ns.Display(key)
  if not key then return "?" end
  return ns.fullNames[key] or key
end

function ns.DisplayList(list, sep)
  local t = {}
  for i, name in ipairs(list or {}) do t[i] = ns.Display(name) end
  return table.concat(t, sep or ", ")
end

-- The player's own full name: UnitName's second value is a surname on clients that have them (it
-- is never a realm for "player"), or the first value may already hold both.
function ns.MyFullName()
  local name, second = UnitName("player")
  if second and second ~= "" and not (GetRealmName and second == GetRealmName()) then
    ns.LearnName(name .. " " .. second)
  elseif name then
    ns.LearnName(name)
  end
  return ns.Display(ns.Me())
end

-- Money as text: 12g 34s 5c, with zero parts left out.
function ns.MoneyText(copper)
  copper = math.floor(copper or 0)
  local g, s, c = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
  local parts = {}
  if g > 0 then parts[#parts + 1] = g .. "g" end
  if s > 0 then parts[#parts + 1] = s .. "s" end
  if c > 0 or #parts == 0 then parts[#parts + 1] = c .. "c" end
  return table.concat(parts, " ")
end

-- Parses "12g 50s", "12.5g", "1250s" or a bare number (gold) into copper; nil if it can't.
function ns.ParseMoney(text)
  text = (text or ""):lower():gsub("%s+", "")
  if text == "" then return nil end
  if text:match("^%d+%.?%d*$") then return math.floor(tonumber(text) * 10000 + 0.5) end
  local total, rest = 0, text
  for amount, unit in text:gmatch("(%d+%.?%d*)([gsc])") do
    total = total + tonumber(amount) * (unit == "g" and 10000 or unit == "s" and 100 or 1)
  end
  rest = rest:gsub("%d+%.?%d*[gsc]", "")
  if rest ~= "" then return nil end
  return math.floor(total + 0.5)
end

-- Slash commands. Other files add verbs to ns.commands: ns.commands.word = { fn, "help text" }.
ns.commands = {}
local SETTINGS_WORDS = { settings = true, options = true, config = true }

local function Help()
  Print("commands (/dto or /downtoone):")
  print("  /dto - open the deathroll window")
  print("  /dto settings - open the settings")
  local words = {}
  for word, c in pairs(ns.commands) do
    if c[2] then words[#words + 1] = word end
  end
  table.sort(words)
  for _, word in ipairs(words) do print("  /dto " .. word .. " - " .. ns.commands[word][2]) end
  print("  /dto log off||basic||verbose - how much the addon logs to chat (now: " .. LogText() .. ")")
end

local function Slash(msg)
  local cmd, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
  cmd = cmd:lower()
  if cmd == "" then
    if ns.ToggleWindow then return ns.ToggleWindow() end
    return Help()
  elseif cmd == "help" or cmd == "?" then
    return Help()
  elseif SETTINGS_WORDS[cmd] then
    if ns.OpenSettings then return ns.OpenSettings() end
    return Print("settings: start %d, mode %s, stake %s", ns.db.start, ns.db.mode, ns.MoneyText(ns.db.stake))
  elseif cmd == "log" then
    if rest == "" then return Print("chat logging: " .. LogText()) end
    if not LOG_LEVELS[rest] then return Print("use /dto log off, basic or verbose.") end
    ns.SetChatLevel(rest)
    return Print("chat logging: " .. rest)
  elseif cmd == "debug" then -- alias: verbose on, or back to the level before it
    ns.ToggleVerbose()
    return Print("chat logging: " .. LogText())
  elseif ns.commands[cmd] then
    return ns.commands[cmd][1](rest)
  end
  Print("Unknown command '%s': /dto help lists them.", cmd)
end

SLASH_DOWNTOONE1, SLASH_DOWNTOONE2 = "/dto", "/downtoone"
SlashCmdList.DOWNTOONE = Slash
ns.Slash = Slash

-- Startup: other files register ns.Init(fn) to run once the saved variables are in.
local inits = {}
function ns.Init(fn) inits[#inits + 1] = fn end

local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:SetScript("OnEvent", function(self, event, name)
  if name ~= ADDON then return end
  self:UnregisterEvent("ADDON_LOADED")
  local fresh = DownToOneDB == nil
  ns.fresh = fresh
  DownToOneDB = DownToOneDB or {}
  local db = DownToOneDB
  for k, v in pairs(DEFAULTS) do
    if db[k] == nil then db[k] = v end
  end
  ns.db = db
  ns.MigrateChatLevel(fresh)
  for key, full in pairs(db.names or {}) do ns.fullNames[key] = full end
  ns.MyFullName()
  for _, fn in ipairs(inits) do
    local ok, err = pcall(fn)
    if not ok then Print("|cffff4040startup error:|r %s", tostring(err)) end
  end
  ns.Log("basic", "loaded. /dto opens the window, right-click a portrait to start a deathroll.")
end)
