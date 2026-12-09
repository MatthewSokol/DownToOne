-- The wager prompt: starting a group game or a duel first asks the host for the game type, the starting
-- number and the wager per person. The choice is remembered as the next default. Start sends it on;
-- Cancel starts nothing.
local _, ns = ...

local frame, title, modeDD, startBox, stakeBox, preview, err, startBtn
local pending -- { kind, target, done }
local choice  -- the game type picked in the dropdown

local GROUP_MODES = {
  { value = "first", text = "Deathroll: first to 1 loses", tip = "One shrinking number for everyone. The first to roll a 1 pays the wager to every other player." },
  { value = "elim", text = "Deathroll: elimination", tip = "A 1 knocks a player out and the number resets. The last one standing takes the pot; everyone pays the host first." },
  { value = "life", text = "Life roll: first to 1 wins", tip = "The first to roll a 1 wins, and every other player pays them the wager." },
}
local DUEL_MODES = {
  { value = "first", text = "Deathroll: a 1 loses", tip = "Whoever rolls a 1 pays the other the wager." },
  { value = "life", text = "Life roll: a 1 wins", tip = "Whoever rolls a 1 wins the wager from the other." },
}

local function Modes() return pending and pending.kind == "duel" and DUEL_MODES or GROUP_MODES end

local function TextOf(v)
  for _, c in ipairs(Modes()) do if c.value == v then return c.text end end
  return Modes()[1].text
end

-- What the host is about to offer, in the same words the players will read.
local function UpdatePreview()
  local stake = ns.ParseMoney(stakeBox:GetText())
  local start = tonumber(startBox:GetText())
  if not stake or not start then return preview:SetText("") end
  local main, sub = ns.WagerLine(stake, choice, pending and pending.kind == "duel" and 2 or 3)
  preview:SetText("|cffffd100" .. main .. "|r  " .. sub)
end

local function Create()
  frame = CreateFrame("Frame", "DownToOneWagerFrame", UIParent, "BackdropTemplate")
  frame:SetSize(360, 230)
  frame:SetPoint("CENTER", UIParent, "CENTER", 0, 160)
  frame:SetFrameStrata("DIALOG")
  frame:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
  frame:SetBackdropColor(0.04, 0.06, 0.04, 0.95)
  frame:SetBackdropBorderColor(1, 0.82, 0.1, 0.9)
  frame:EnableMouse(true)
  frame:Hide()
  tinsert(UISpecialFrames, "DownToOneWagerFrame")

  title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOP", 0, -14)

  local modeL = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  modeL:SetPoint("TOPLEFT", 18, -46)
  modeL:SetText("Game")
  modeDD = CreateFrame("Frame", "DownToOneWagerMode", frame, "UIDropDownMenuTemplate")
  modeDD:SetPoint("LEFT", modeL, "RIGHT", -6, -2)
  UIDropDownMenu_SetWidth(modeDD, 220)
  UIDropDownMenu_Initialize(modeDD, function(_, level)
    for _, c in ipairs(Modes()) do
      local info = UIDropDownMenu_CreateInfo()
      info.text, info.arg1, info.checked = c.text, c.value, choice == c.value
      info.tooltipTitle, info.tooltipText, info.tooltipOnButton = c.text, c.tip, true
      info.func = function(_, v)
        choice = v
        UIDropDownMenu_SetText(modeDD, TextOf(v))
        CloseDropDownMenus()
        UpdatePreview()
      end
      UIDropDownMenu_AddButton(info, level)
    end
  end)

  local startL = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  startL:SetPoint("TOPLEFT", modeL, "BOTTOMLEFT", 0, -22)
  startL:SetText("Start from")
  startBox = CreateFrame("EditBox", "DownToOneWagerStartBox", frame, "InputBoxTemplate")
  startBox:SetSize(80, 22)
  startBox:SetPoint("LEFT", startL, "RIGHT", 14, 0)
  startBox:SetAutoFocus(false)
  startBox:SetScript("OnTextChanged", UpdatePreview)

  local stakeL = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  stakeL:SetPoint("TOPLEFT", startL, "BOTTOMLEFT", 0, -18)
  stakeL:SetText("Wager per person")
  stakeBox = CreateFrame("EditBox", "DownToOneWagerStakeBox", frame, "InputBoxTemplate")
  stakeBox:SetSize(100, 22)
  stakeBox:SetPoint("LEFT", stakeL, "RIGHT", 14, 0)
  stakeBox:SetAutoFocus(false)
  stakeBox:SetScript("OnTextChanged", UpdatePreview)
  stakeBox:SetScript("OnEnterPressed", function() startBtn:Click() end)

  preview = frame:CreateFontString(nil, "OVERLAY")
  preview:SetFont(STANDARD_TEXT_FONT, 15, "OUTLINE")
  preview:SetPoint("TOP", frame, "TOP", 0, -150)
  err = frame:CreateFontString(nil, "OVERLAY", "GameFontRedSmall")
  err:SetPoint("TOP", preview, "BOTTOM", 0, -4)

  startBtn = CreateFrame("Button", "DownToOneWagerStart", frame, "UIPanelButtonTemplate")
  startBtn:SetSize(110, 26)
  startBtn:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -6, 14)
  startBtn:SetText("Start")
  local cancel = CreateFrame("Button", "DownToOneWagerCancel", frame, "UIPanelButtonTemplate")
  cancel:SetSize(110, 26)
  cancel:SetPoint("BOTTOMLEFT", frame, "BOTTOM", 6, 14)
  cancel:SetText("Cancel")
  cancel:SetScript("OnClick", function() pending = nil; frame:Hide() end)

  startBtn:SetScript("OnClick", function()
    local start = tonumber(startBox:GetText())
    local stake = ns.ParseMoney(stakeBox:GetText())
    if not start or start < 2 or start > 1000000 then return err:SetText("Enter a starting number from 2 to 1000000.") end
    if not stake then return err:SetText("Enter a wager like 5g, 2.5g or 0 for fun.") end
    if stake > 0 and stake > GetMoney() then return err:SetText("You don't have " .. ns.MoneyText(stake) .. ".") end
    err:SetText("")
    local p = pending
    pending = nil
    frame:Hide()
    ns.db.start, ns.db.stake = math.floor(start), stake
    if p.kind == "duel" then ns.db.duelMode = choice else ns.db.mode = choice end
    p.done({ start = math.floor(start), stake = stake, mode = choice })
  end)
end

-- Opens the prompt. what = { kind = "group"|"duel", target = short name for a duel }; done(opts) runs on Start.
function ns.PromptGame(what, done)
  if not frame then Create() end
  pending = { kind = what.kind, target = what.target, done = done }
  choice = what.kind == "duel" and (ns.db.duelMode or "first") or (ns.db.mode or "first")
  if what.kind == "duel" and choice == "elim" then choice = "first" end
  title:SetText(what.kind == "duel" and ("Challenge " .. ns.Display(what.target)) or "Start a group game")
  UIDropDownMenu_SetText(modeDD, TextOf(choice))
  startBox:SetText(tostring(ns.db.start))
  stakeBox:SetText(ns.MoneyText(ns.db.stake or 0))
  err:SetText("")
  UpdatePreview()
  frame:Show()
  stakeBox:SetFocus()
  stakeBox:HighlightText()
end
