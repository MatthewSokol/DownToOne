-- The ledger window: who owes whom, with a Forgive button per entry. A second way next to
-- /dto ledger and /dto forgive (wow-mod-dev ui.md §4). Forgive asks once more ("Sure?") before it
-- clears an entry: the second click within a few seconds confirms.
local _, ns = ...

local CONFIRM_SECONDS = 4
local MAX_ROWS = 12
local frame, empty
local rows = {}
local armedAt = {} -- Forgive button -> when its first click asked "Sure?"

local function Entries()
  local list = {}
  for name, amount in pairs((ns.db and ns.db.ledger) or {}) do
    list[#list + 1] = { name = name, amount = amount }
  end
  table.sort(list, function(a, b) return ns.Display(a.name) < ns.Display(b.name) end)
  return list
end

local function Forgive(name)
  if ns.db.ledger then ns.db.ledger[name] = nil end
  ns.Print("cleared %s from the ledger.", ns.Display(name))
  ns.RefreshLedger()
end
ns.Forgive = Forgive

local function Row(i)
  local r = rows[i]
  if r then return r end
  r = CreateFrame("Frame", nil, frame)
  r:SetSize(300, 22)
  r:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -40 - (i - 1) * 24)
  r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  r.name:SetPoint("LEFT", 0, 0)
  r.name:SetWidth(130)
  r.name:SetJustifyH("LEFT")
  r.amount = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  r.amount:SetPoint("LEFT", r.name, "RIGHT", 4, 0)
  r.forgive = CreateFrame("Button", "DownToOneForgive" .. i, r, "UIPanelButtonTemplate")
  r.forgive:SetSize(70, 20)
  r.forgive:SetPoint("RIGHT", 0, 0)
  r.forgive:SetScript("OnClick", function(self)
    if armedAt[self] and GetTime() - armedAt[self] < CONFIRM_SECONDS then
      armedAt[self] = nil
      return Forgive(r.key)
    end
    armedAt[self] = GetTime()
    self:SetText("Sure?")
    C_Timer.After(CONFIRM_SECONDS, function()
      if armedAt[self] and GetTime() - armedAt[self] >= CONFIRM_SECONDS - 0.1 then
        armedAt[self] = nil
        self:SetText("Forgive")
      end
    end)
  end)
  rows[i] = r
  return r
end

function ns.RefreshLedger()
  if not (frame and frame:IsShown()) then return end
  local list = Entries()
  empty:SetShown(#list == 0)
  for i = 1, math.max(#list, #rows) do
    local e = list[i]
    if e and i <= MAX_ROWS then
      local r = Row(i)
      r.key = e.name
      r.name:SetText(ns.Display(e.name))
      if e.amount > 0 then
        r.amount:SetText("|cff40ff40owes you " .. ns.MoneyText(e.amount) .. "|r")
      else
        r.amount:SetText("|cffff6040you owe " .. ns.MoneyText(-e.amount) .. "|r")
      end
      armedAt[r.forgive] = nil
      r.forgive:SetText("Forgive")
      r:Show()
    elseif rows[i] then
      rows[i]:Hide()
    end
  end
  frame:SetHeight(70 + math.max(1, math.min(#list, MAX_ROWS)) * 24)
end

local function Create()
  frame = CreateFrame("Frame", "DownToOneLedgerFrame", UIParent, "BackdropTemplate")
  frame:SetSize(330, 100)
  frame:SetPoint("CENTER", UIParent, "CENTER", 300, 120)
  frame:SetFrameStrata("HIGH")
  frame:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
  frame:SetBackdropColor(0.04, 0.06, 0.04, 0.92)
  frame:SetBackdropBorderColor(0.5, 1, 0.25, 0.9)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  frame:SetClampedToScreen(true)
  frame:Hide()
  tinsert(UISpecialFrames, "DownToOneLedgerFrame")
  local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 14, -12)
  title:SetText("|cff7fff3fDown to One|r ledger")
  local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -2, -2)
  local history = CreateFrame("Button", "DownToOneHistoryButton", frame, "UIPanelButtonTemplate")
  history:SetSize(70, 20)
  history:SetPoint("RIGHT", close, "LEFT", -2, 0)
  history:SetText("History")
  history:SetScript("OnClick", function() if ns.ToggleHistory then ns.ToggleHistory() end end)
  empty =frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  empty:SetPoint("TOPLEFT", 14, -44)
  empty:SetText("Nobody owes anybody.")
end

function ns.ToggleLedger()
  if not frame then Create() end
  frame:SetShown(not frame:IsShown())
  ns.RefreshLedger()
end

function ns.ShowLedger()
  if not frame then Create() end
  frame:Show()
  ns.RefreshLedger()
end

-- Keep the view current when a game ends or a payment lands.
ns.On("GAME_OVER", function() C_Timer.After(0, ns.RefreshLedger) end)
