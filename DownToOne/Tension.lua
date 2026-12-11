-- Tension: the window pulses as the number nears 1 (red in a deathroll, green in a life roll), faster and
-- brighter the closer it gets, and every turn has a countdown. The countdown only shows time: it never rolls,
-- skips or ends a turn. When it runs out, the player whose turn it is gets a nudge, and that's all.
local _, ns = ...

local PULSE_FROM = 0.4   -- starts pulsing below this fraction of the (log-scale) ladder
local LAST_SECONDS = 5   -- the countdown turns red and ticks in its last seconds
local glow, timerText
local turnKey, turnStart, lastTick, nudged

local function Frac(max, start)
  if not max or max <= 1 or not start or start <= 1 then return 0 end
  return math.min(1, math.log(max) / math.log(start))
end

local function Create()
  local frame = ns.UI.frame
  if not frame then return false end
  glow = frame:CreateTexture(nil, "OVERLAY")
  glow:SetPoint("TOPLEFT", 4, -4)
  glow:SetPoint("BOTTOMRIGHT", -4, 4)
  glow:SetTexture("Interface\\FullScreenTextures\\LowHealth")
  glow:SetDesaturated(true)
  glow:SetBlendMode("ADD")
  glow:SetAlpha(0)
  timerText = frame:CreateFontString(nil, "OVERLAY")
  timerText:SetFont(STANDARD_TEXT_FONT, 16, "OUTLINE")
  timerText:SetPoint("LEFT", ns.UI.num, "RIGHT", 16, 0)
  return true
end

-- The pulse: none above PULSE_FROM; below it, the period shrinks from 1.4 s to 0.3 s and the glow
-- brightens as the number nears 1.
function ns.PulseLevel(max, start)
  local f = Frac(max, start)
  if max and max <= 1 then return nil end
  if f >= PULSE_FROM then return nil end
  local closeness = 1 - f / PULSE_FROM -- 0 at the threshold, 1 at the end
  return 1.4 - 1.1 * closeness, 0.25 + 0.6 * closeness
end

-- Seconds left in the current turn, or nil when there's no running turn to time.
function ns.TurnSecondsLeft(now)
  local g, secs = ns.game, ns.db and ns.db.turnTimer or 0
  if not g or g.state ~= "playing" or secs <= 0 or g.kind == "solo" or ns.UI.Busy() then return nil end
  if g.waiting and #g.history == 0 then return nil end -- a challenge isn't a turn yet
  local key = g.id .. ":" .. #g.history
  if key ~= turnKey then turnKey, turnStart, lastTick, nudged = key, now, nil, false end
  return math.max(0, secs - (now - turnStart))
end

local t = 0
local driver = CreateFrame("Frame", "DownToOneTension")
driver:SetScript("OnUpdate", function(_, elapsed)
  local frame = ns.UI.frame
  if not (frame and frame:IsShown()) then return end
  if not glow and not Create() then return end
  t = t + elapsed
  local g = ns.game
  local playing = g and g.state == "playing"

  -- Pulse
  local period, peak
  if playing then period, peak = ns.PulseLevel(ns.UI.shownMax, g.start) end
  if period then
    if g.mode == "life" then glow:SetVertexColor(0.2, 1, 0.3) else glow:SetVertexColor(1, 0.15, 0.1) end
    local a = (math.sin(t * 2 * math.pi / period) + 1) / 2
    glow:SetAlpha(a * peak)
    if g.mode ~= "life" then
      ns.UI.num:SetTextColor(1, 0.25 + 0.5 * (1 - a), 0.25 + 0.5 * (1 - a))
    end
  else
    glow:SetAlpha(0)
  end

  -- Countdown. A challenge nobody has answered yet counts down to when it runs out, on both sides.
  local c, ends = ns.ChallengePending and ns.ChallengePending(), nil
  if c then ends = c.expires elseif ns.incoming then ends = ns.incoming.at + (ns.DUEL_TIMEOUT or 60) end
  if ends then
    local s = math.max(0, math.ceil(ends - GetTime()))
    timerText:SetText(string.format("%d:%02d", math.floor(s / 60), s % 60))
    return
  end
  local left = playing and ns.TurnSecondsLeft(GetTime())
  if not left then
    timerText:SetText("")
    return
  end
  local secs = math.ceil(left)
  local mine = g:IsMyTurn(ns.Me())
  if left <= 0 then
    timerText:SetText("|cffff4040Time's up|r")
    if mine and not nudged then
      nudged = true
      ns.Sound("RAID_WARNING")
      if ns.Banner then ns.Banner({ text = "YOUR ROLL!", big = false }) end
    end
  elseif left <= LAST_SECONDS then
    local on = math.floor(t * 4) % 2 == 0
    timerText:SetText((on and "|cffff3030" or "|cffffa0a0") .. string.format("0:%02d", secs) .. "|r")
    if mine and lastTick ~= secs then
      lastTick = secs
      ns.Sound("UI_BATTLEGROUND_COUNTDOWN_TIMER")
    end
  else
    timerText:SetText(string.format("%d:%02d", math.floor(secs / 60), secs % 60))
  end
end)

ns.commands.timer = { function(rest)
  local n = tonumber(rest)
  if rest == "off" then n = 0 end
  if not n or n < 0 or n > 300 then
    return ns.Print("turn timer: %s. Use /dto timer <seconds> or /dto timer off.",
      (ns.db.turnTimer or 0) > 0 and (ns.db.turnTimer .. "s") or "off")
  end
  ns.db.turnTimer = math.floor(n)
  ns.Print("turn timer: %s", n > 0 and (math.floor(n) .. "s") or "off")
end, "set the turn countdown in seconds, or off (it only shows time; it never rolls)" }
