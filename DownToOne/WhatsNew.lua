-- Welcome and What's new: one small popup after a fresh install (welcome) or an upgrade (the highlights
-- since the version last seen), each with Take the tour. Shown once per version; /dto whatsnew shows it again.
local _, ns = ...

-- Newest first, at most three lines per version, in player words (from the changelog's ### Added bullets).
ns.WhatsNew = {
  { v = "1.1.0", "History: your games by session, week, month and all time (/dto history)." },
  { v = "0.4.0", "Take the tour: /dto demo shows every feature with made-up players.",
    "This popup: what's new after each update (/dto whatsnew)." },
  { v = "0.3.0", "Cancel a duel challenge while you wait; unanswered ones end after 1 minute." },
  { v = "0.2.0", "Final countdown: rolls from 10 or less count down 3 · 2 · 1 before landing." },
  { v = "0.1.0", "Wager prompt: pick the game, the starting number and the wager per person.",
    "Life rolls: the first to roll a 1 wins.", "Turn countdown, pulsing near 1 and the Ledger window." },
}
local MAX_LINES = 8

local function Parse(v)
  local a, b, c = tostring(v or ""):match("(%d+)%.(%d+)%.(%d+)")
  if a then return tonumber(a) * 1000000 + tonumber(b) * 1000 + tonumber(c) end
end
ns.ParseVersion = Parse

local function Running()
  local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  return get and get(ns.ADDON, "Version")
end

-- Highlights newer than `seen`, newest first. A release only shows versions up to itself; a dev build
-- also shows the upcoming version's, so the popup can be tried before it ships.
function ns.WhatsNewSince(seen, running)
  local from, upto = Parse(seen) or 0, (not ns.IsDevVersion(running)) and Parse(running) or nil
  local lines, versions = {}, 0
  for _, e in ipairs(ns.WhatsNew) do
    local v = Parse(e.v)
    if v > from and (not upto or v <= upto) then
      versions = versions + 1
      for _, line in ipairs(e) do lines[#lines + 1] = line end
    end
  end
  if #lines > MAX_LINES then
    for i = #lines, MAX_LINES, -1 do lines[i] = nil end
    lines[#lines + 1] = "And more: see the changelog."
  end
  return lines, versions
end

-- What lastSeenVersion becomes once the popup closes: the newest version the player has now seen.
local function Newest(running)
  local newest = ns.WhatsNew[1].v
  if Parse(running) and Parse(running) > Parse(newest) then
    newest = tostring(running):match("%d+%.%d+%.%d+")
  end
  return newest
end

local frame, title, body
local function MarkSeen()
  if ns.demo then return end -- the tour's copy is never saved
  ns.db.lastSeenVersion = Newest(Running())
end

local function Create()
  frame = CreateFrame("Frame", "DownToOneWhatsNew", UIParent, "BackdropTemplate")
  frame:SetSize(400, 200)
  frame:SetPoint("CENTER", UIParent, "CENTER", 0, 140)
  frame:SetFrameStrata("DIALOG")
  frame:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
  frame:SetBackdropColor(0.04, 0.06, 0.04, 0.95)
  frame:SetBackdropBorderColor(0.5, 1, 0.25, 0.9)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  frame:SetScript("OnHide", MarkSeen)
  frame:SetClampedToScreen(true)
  frame:Hide()
  tinsert(UISpecialFrames, "DownToOneWhatsNew")
  local icon = frame:CreateTexture(nil, "ARTWORK")
  icon:SetSize(32, 32)
  icon:SetPoint("TOPLEFT", 12, -12)
  icon:SetTexture(ns.ICON)
  title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("LEFT", icon, "RIGHT", 8, 0)
  body = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  body:SetPoint("TOPLEFT", 16, -54)
  body:SetWidth(368)
  body:SetJustifyH("LEFT")
  local tour = CreateFrame("Button", "DownToOneWhatsNewTour", frame, "UIPanelButtonTemplate")
  tour:SetSize(130, 24)
  tour:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -6, 12)
  tour:SetText("Take the tour")
  tour:SetScript("OnClick", function()
    frame:Hide()
    ns.Slash("demo")
  end)
  local close = CreateFrame("Button", "DownToOneWhatsNewClose", frame, "UIPanelButtonTemplate")
  close:SetSize(130, 24)
  close:SetPoint("BOTTOMLEFT", frame, "BOTTOM", 6, 12)
  close:SetText("Close")
  close:SetScript("OnClick", function() frame:Hide() end)
end

-- kind "welcome" or "whatsnew"; lines are the highlights to list.
local function Show(kind, lines)
  if not frame then Create() end
  local version = Running()
  local v = version and tostring(version):match("%d+%.%d+%.%d+")
  if kind == "welcome" then
    title:SetText("Welcome to |cff7fff3fDown to One|r")
    body:SetText("Deathroll duels and party gold games on a ladder of shrinking bars. /dto opens the window."
      .. "\n\nThe tour shows every feature with made-up players, in about two minutes.")
  else
    title:SetText("|cff7fff3fDown to One|r: what's new" .. (v and ("  |cff888888" .. v .. "|r") or ""))
    local t = {}
    for i, line in ipairs(lines) do t[i] = "• " .. line end
    body:SetText(table.concat(t, "\n"))
  end
  frame:SetHeight(110 + (body:GetStringHeight() or 60))
  frame:Show()
end

function ns.ShowWhatsNew()
  local lines = ns.WhatsNewSince(nil, Running())
  Show("whatsnew", lines)
end

-- At login: welcome on a fresh install, the highlights after an upgrade, else just note the version.
local function Check()
  if ns.demo or (frame and frame:IsShown()) then return end
  local db = ns.db
  if ns.fresh and not db.lastSeenVersion then return Show("welcome") end
  local lines = ns.WhatsNewSince(db.lastSeenVersion, Running())
  if #lines > 0 then return Show("whatsnew", lines) end
  MarkSeen()
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(self, event)
  if event == "PLAYER_ENTERING_WORLD" then
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    C_Timer.After(4, function()
      if InCombatLockdown and InCombatLockdown() then return self:RegisterEvent("PLAYER_REGEN_ENABLED") end
      Check()
    end)
  else -- PLAYER_REGEN_ENABLED: out of combat now
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    Check()
  end
end)

ns.commands.whatsnew = { function() ns.ShowWhatsNew() end, "what's new in this version" }
