-- The demo tour's panel (Back · Next · End tour, with the step count) and the DEMO marker that every
-- Down to One frame wears while the demo is on, so made-up games are never mistaken for real ones.
-- Screenshot mode (DemoShots.lua, dev builds only) hides both.
local _, ns = ...
local Demo = ns.Demo

local panel, stepText, nextBtn
local marks = {}

local function F(name) return rawget(_G, name) end
local function Shots() return ns.demo and ns.demo.shots end

-- One marker per frame, created the first time the frame exists while the demo is on.
local function Mark(frame, point, x, y)
  if not frame then return end
  local m = marks[frame]
  if not m then
    if not ns.demo then return end
    m = frame:CreateFontString(nil, "OVERLAY")
    m:SetFont(STANDARD_TEXT_FONT, 14, "THICKOUTLINE")
    m:SetTextColor(1, 0.5, 0.1)
    m:SetText("DEMO")
    m:SetPoint(point, frame, point, x, y)
    marks[frame] = m
  end
  m:SetShown(ns.demo ~= nil and not Shots())
end

local function Marks()
  Mark(ns.UI.frame, "TOP", 0, -12)
  Mark(F("DownToOneLedgerFrame"), "TOPRIGHT", -32, -14)
  Mark(F("DownToOneWagerFrame"), "TOPRIGHT", -12, -12)
  Mark(F("DownToOneBanner"), "BOTTOM", 0, 0)
  Mark(F("DownToOnePullTimer"), "BOTTOM", 0, 20)
end
Demo.Marks = Marks

local function Button(label, w, onClick)
  local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  b:SetSize(w, 22)
  b:SetText(label)
  b:SetScript("OnClick", onClick)
  return b
end

local function Create()
  panel = CreateFrame("Frame", "DownToOneTourPanel", UIParent, "BackdropTemplate")
  panel:SetSize(300, 78)
  panel:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 190)
  panel:SetFrameStrata("DIALOG")
  panel:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
  panel:SetBackdropColor(0.04, 0.06, 0.04, 0.95)
  panel:SetBackdropBorderColor(1, 0.5, 0.1, 0.9)
  panel:SetMovable(true)
  panel:EnableMouse(true)
  panel:RegisterForDrag("LeftButton")
  panel:SetScript("OnDragStart", panel.StartMoving)
  panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
  panel:SetClampedToScreen(true)
  local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("TOPLEFT", 12, -10)
  title:SetText("|cff7fff3fDown to One|r tour  |cffff8020DEMO|r")
  stepText = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  stepText:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
  local back = Button("Back", 70, function() Demo.Back() end)
  back:SetPoint("BOTTOMLEFT", 10, 10)
  nextBtn = Button("Next", 90, function() Demo.Next() end)
  nextBtn:SetPoint("LEFT", back, "RIGHT", 6, 0)
  local stop = Button("End tour", 90, function() Demo.Stop() end)
  stop:SetPoint("BOTTOMRIGHT", -10, 10)
  panel.back = back
  panel:Hide()
end

function Demo.OnChange()
  local d = ns.demo
  if d and not panel then Create() end
  if panel then
    if d and d.step then
      local step = Demo.STEPS[d.step]
      stepText:SetText(("%d/%d  %s"):format(d.step, #Demo.STEPS, step.title))
      nextBtn:SetText(d.step == #Demo.STEPS and "Finish" or "Next")
      panel.back:SetEnabled(d.step > 1)
    end
    panel:SetShown(d ~= nil and not Shots())
  end
  Marks()
end

-- Frames created later (the banner, the pull timer) get their marker on the next frame.
Demo.OnTick = Marks
