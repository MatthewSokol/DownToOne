-- Reads /roll results from the server's system chat lines and passes them to the running game.
-- Rolls only ever come from these lines: an addon message could be faked, the server's line can't.
local _, ns = ...

-- A tiny callback bus between the files: ns.On("ROLL", fn), ns.Fire("ROLL", ...).
local handlers = {}
function ns.On(event, fn)
  handlers[event] = handlers[event] or {}
  table.insert(handlers[event], fn)
end
function ns.Fire(event, ...)
  for _, fn in ipairs(handlers[event] or {}) do
    local ok, err = pcall(fn, ...)
    if not ok then ns.Print("|cffff4040error in %s:|r %s", event, tostring(err)) end
  end
end

local function Readable(v, kind)
  return not (issecretvalue and issecretvalue(v)) and type(v) == kind
end

-- Turns the client's localized RANDOM_ROLL_RESULT ("%s rolls %d (%d-%d)", or with positional
-- arguments like "%1$s") into a Lua pattern, and remembers which capture is which argument.
local pattern, order
local function BuildPattern(fmt)
  local out, args, i, nextArg = { "^" }, {}, 1, 1
  while i <= #fmt do
    local pos, kind = fmt:match("^%%(%d)%$([sd])", i)
    local len = 4
    if not pos then
      kind, len = fmt:match("^%%([sd])", i), 2
      if kind then pos, nextArg = nextArg, nextArg + 1 end
    end
    if kind then
      out[#out + 1] = kind == "d" and "(%d+)" or "(.-)"
      args[#args + 1] = tonumber(pos)
      i = i + len
    else
      local ch = fmt:sub(i, i)
      out[#out + 1] = ch:match("%w") and ch or ("%" .. ch)
      i = i + 1
    end
  end
  out[#out + 1] = "$"
  return table.concat(out), args
end

-- Returns name, roll, low, high from a roll line, or nil if the line isn't a roll.
function ns.ParseRoll(text)
  if not Readable(text, "string") then return end
  if not pattern then
    if not Readable(RANDOM_ROLL_RESULT, "string") then return end
    pattern, order = BuildPattern(RANDOM_ROLL_RESULT)
  end
  local caps = { text:match(pattern) }
  if #caps < 4 then return end
  local v = {}
  for idx, argPos in ipairs(order) do v[argPos] = caps[idx] end
  local roll, low, high = tonumber(v[2]), tonumber(v[3]), tonumber(v[4])
  if not (v[1] and roll and low and high) then return end
  return v[1], roll, low, high
end

-- Player names: rolls show "Name" for your realm and "Name-Realm" for others. Games keep short names.
function ns.ShortName(name)
  if not name then return nil end
  return Ambiguate and Ambiguate(name, "short") or (name:gsub("%-.*$", ""))
end

local f = CreateFrame("Frame")
f:RegisterEvent("CHAT_MSG_SYSTEM")
f:SetScript("OnEvent", function(_, _, text)
  local name, roll, low, high = ns.ParseRoll(text)
  if not name then return end
  ns.Log("verbose", "roll seen: %s %d (%d-%d)", name, roll, low, high)
  ns.Fire("RAW_ROLL", ns.ShortName(name), roll, low, high)
end)
