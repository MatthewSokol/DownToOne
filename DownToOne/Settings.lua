-- The settings page (Options → AddOns → Down to One; /dto settings or /dto options).
local _, ns = ...

local panel, category
local controls = {}

-- A dropdown of choices() = { { value, text, tip } }, ticked at cur(); picking one calls set(value).
local function ChoiceDropDown(name, parent, width, choices, cur, set)
  local dd = CreateFrame("Frame", name, parent, "UIDropDownMenuTemplate")
  UIDropDownMenu_SetWidth(dd, width)
  local function textOf(v)
    for _, c in ipairs(choices()) do if c.value == v then return c.text end end
    return tostring(v)
  end
  UIDropDownMenu_Initialize(dd, function(_, level)
    for _, c in ipairs(choices()) do
      local info = UIDropDownMenu_CreateInfo()
      info.text, info.arg1, info.checked = c.text, c.value, cur() == c.value
      info.tooltipTitle, info.tooltipText, info.tooltipOnButton = c.text, c.tip, true
      info.func = function(_, v)
        set(v)
        CloseDropDownMenus()
        UIDropDownMenu_SetText(dd, textOf(v))
      end
      UIDropDownMenu_AddButton(info, level)
    end
  end)
  dd.Sync = function() UIDropDownMenu_SetText(dd, textOf(cur())) end
  return dd
end

local function Label(text, anchor, x, y)
  local fs = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  fs:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", x or 0, y or -16)
  fs:SetText(text)
  return fs
end

local function Check(name, text, tip, key, anchor)
  local cb = CreateFrame("CheckButton", name, panel, "UICheckButtonTemplate")
  cb:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -8)
  cb.Text:SetText(text)
  cb.tooltipText = tip
  cb:SetScript("OnClick", function(self) ns.db[key] = self:GetChecked() and true or false end)
  cb.Sync = function() cb:SetChecked(ns.db[key]) end
  controls[#controls + 1] = cb
  return cb
end

-- An edit box that commits on Enter or when it loses focus; parse(text) returns the value or nil.
local function Edit(name, anchor, width, parse, show, key)
  local eb = CreateFrame("EditBox", name, panel, "InputBoxTemplate")
  eb:SetSize(width, 22)
  eb:SetPoint("LEFT", anchor, "RIGHT", 12, 0)
  eb:SetAutoFocus(false)
  local function commit(self)
    local v = parse(self:GetText())
    if v then ns.db[key] = v end
    self:SetText(show(ns.db[key]))
    self:ClearFocus()
  end
  eb:SetScript("OnEnterPressed", commit)
  eb:SetScript("OnEditFocusLost", commit)
  eb.Sync = function() eb:SetText(show(ns.db[key])) end
  controls[#controls + 1] = eb
  return eb
end

local function Create()
  panel = CreateFrame("Frame", "DownToOneSettings")
  panel.name = "Down to One"
  local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText("Down to One")

  local startL = Label("Starting number", title, 0, -20)
  Edit("DownToOneStartBox", startL, 80, function(t)
    local n = tonumber(t)
    return n and n >= 2 and n <= 1000000 and math.floor(n) or nil
  end, tostring, "start")

  local stakeL = Label("Stake per player (0 plays for fun)", startL)
  Edit("DownToOneStakeBox", stakeL, 100, ns.ParseMoney, ns.MoneyText, "stake")

  local timerL = Label("Turn countdown in seconds (0 = off)", stakeL)
  Edit("DownToOneTimerBox", timerL, 50, function(t)
    local n = tonumber(t)
    return n and n >= 0 and n <= 300 and math.floor(n) or nil
  end, tostring, "turnTimer")

  local modeL = Label("Group games", timerL)
  local mode = ChoiceDropDown("DownToOneModeDropDown", panel, 180, function()
    return {
      { value = "first", text = "First to 1 loses", tip = "One shrinking number for everyone. The first player to roll a 1 pays the stake to every other player." },
      { value = "elim", text = "Elimination", tip = "A 1 knocks a player out and the number resets. The last one standing takes the pot; everyone buys in to the host first." },
    }
  end, function() return ns.db.mode end, function(v) ns.db.mode = v end)
  mode:SetPoint("LEFT", modeL, "RIGHT", 0, -2)
  controls[#controls + 1] = mode

  local flash = Check("DownToOneFlashCheck", "Screen flashes", "Wash the screen red, blue or green on eliminations, survives and wins.", "flash", modeL)
  local sound = Check("DownToOneSoundCheck", "Sounds", "Ticks while a roll spins, and sounds for flashes and wins.", "sound", flash)

  local logL = Label("Chat logging", sound, 0, -12)
  local log = ChoiceDropDown("DownToOneLogDropDown", panel, 120, function()
    local t = {
      { value = "off", text = "Off", tip = "Only results, warnings and replies to your commands." },
      { value = "basic", text = "Basic", tip = "Also routine lines: lobbies opened, players joining, payments." },
    }
    if ns.IsDevBuild() or ns.ChatLevel() == "verbose" then
      t[#t + 1] = { value = "verbose", text = "Verbose", tip = "Also debugging detail (for addon developers)." }
    end
    return t
  end, function() return ns.ChatLevel() end, function(v) ns.SetChatLevel(v) end)
  log:SetPoint("LEFT", logL, "RIGHT", 0, -2)
  controls[#controls + 1] = log

  -- Buried on purpose: suspense is the point.
  local adv = Label("|cff999999Advanced|r", logL, 0, -40)
  local fast = Check("DownToOneFastCheck", "Fast mode: reveal rolls at once (no suspense)",
    "Skips the spin before each roll is shown. You still click Roll yourself.", "fast", adv)
  Check("DownToOneAutoCheck", "Auto-roll: roll for me when it's my turn",
    "Rolls your turn by itself, a moment after the last roll is revealed. Accepting a challenge and joining a game still take your click.", "autoRoll", fast)

  panel:SetScript("OnShow", function() for _, c in ipairs(controls) do c.Sync() end end)

  if Settings and Settings.RegisterCanvasLayoutCategory then
    category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(category)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
    category = panel
  end
end

function ns.OpenSettings()
  if not category then return end
  if Settings and Settings.OpenToCategory and category.GetID then
    Settings.OpenToCategory(category:GetID())
  elseif InterfaceOptionsFrame_OpenToCategory then
    InterfaceOptionsFrame_OpenToCategory(panel)
  end
end

ns.Init(Create)
