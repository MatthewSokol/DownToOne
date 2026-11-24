-- The settings page: edit boxes, dropdowns with tips, checkboxes, and both slash words.
LOGIN()
local ns = DownToOne
EXPECT("settings page registered", STUB_CATEGORY and STUB_CATEGORY.name == "Down to One")
SLASH("settings")
EXPECT("/dto settings opens it", STUB_OPENED == 42)
STUB_OPENED = nil
SLASH("options")
EXPECT("/dto options opens it", STUB_OPENED == 42)
CALL("panel OnShow", rawget(DownToOneSettings, "__s_OnShow"))
EXPECT("start box shows 1000", DownToOneStartBox:GetText() == "1000")

DownToOneStakeBox:SetText("5g 50s")
CALL("stake commit", rawget(DownToOneStakeBox, "__s_OnEnterPressed"), DownToOneStakeBox)
EXPECT("stake saved as copper", ns.db.stake == 55000 and DownToOneStakeBox:GetText() == "5g 50s", ns.db.stake)
DownToOneStartBox:SetText("one")
CALL("start commit", rawget(DownToOneStartBox, "__s_OnEnterPressed"), DownToOneStartBox)
EXPECT("bad start number refused", ns.db.start == 1000 and DownToOneStartBox:GetText() == "1000")
DownToOneStartBox:SetText("250")
CALL("start commit", rawget(DownToOneStartBox, "__s_OnEnterPressed"), DownToOneStartBox)
EXPECT("start saved", ns.db.start == 250)

local opts = DROPDOWN(DownToOneModeDropDown)
EXPECT("mode dropdown: two choices with tips, first ticked", #opts == 2 and opts[1].checked and opts[2].tooltipText ~= nil)
opts[2].func(nil, opts[2].arg1)
EXPECT("mode set to elimination", ns.db.mode == "elim")
opts = DROPDOWN(DownToOneLogDropDown)
EXPECT("log dropdown has verbose on a dev build", #opts == 3)

DownToOneFastCheck:SetChecked(true)
DownToOneFastCheck:Click()
EXPECT("fast mode checkbox", ns.db.fast == true)
