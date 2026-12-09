-- The wager prompt, the wager in every invite, and life-roll modes over the wire.
LOGIN()
local ns = DownToOne
STUB_GROUP = { "Aldren", "Brisa", "Corvin" }
local function lastChat() return STUB_SENT[#STUB_SENT] or {} end
local function lastAddon() return STUB_ADDON_SENT[#STUB_ADDON_SENT] or {} end

SLASH("group")
EXPECT("starting a group game asks first", DownToOneWagerFrame:IsShown() and ns.lobby == nil)
EXPECT("prefilled from the last choice", DownToOneWagerStartBox:GetText() == "1000" and DownToOneWagerStakeBox:GetText() == "0c")
DownToOneWagerStakeBox:SetText("lots")
DownToOneWagerStart:Click()
EXPECT("a bad wager is refused", DownToOneWagerFrame:IsShown() and ns.lobby == nil)
DownToOneWagerStakeBox:SetText("5g")
local opts = DROPDOWN(DownToOneWagerMode)
EXPECT("group games offer three types", #opts == 3 and opts[3].arg1 == "life")
opts[3].func(nil, "life")
DownToOneWagerStart:Click()
EXPECT("lobby opens with the wager and type", ns.lobby and ns.lobby.stake == 50000 and ns.lobby.mode == "life")
EXPECT("the invite leads with the wager", lastChat().msg:find("WAGER 5g per person", 1, true) and lastChat().msg:find("LIFE ROLL", 1, true), lastChat().msg)
EXPECT("the lobby message carries life", lastAddon().msg:match("^L:%d+:1000:life:50000:"))
EXPECT("the choice is remembered", ns.db.stake == 50000 and ns.db.mode == "life")
SLASH("cancel")

-- Cancel starts nothing.
SLASH("group")
DownToOneWagerCancel:Click()
EXPECT("Cancel starts nothing", ns.lobby == nil and not DownToOneWagerFrame:IsShown())

-- A wager you can't cover is refused.
STUB_MONEY = 10000
SLASH("group")
DownToOneWagerStakeBox:SetText("5g")
DownToOneWagerStart:Click()
EXPECT("can't wager more than you have", ns.lobby == nil and DownToOneWagerFrame:IsShown())
DownToOneWagerCancel:Click()
STUB_MONEY = 1000000

-- Duels: two types, and the whisper states the wager.
STUB_TARGET = "Brisa"
SLASH("duel")
EXPECT("duel prompt", DownToOneWagerFrame:IsShown())
opts = DROPDOWN(DownToOneWagerMode)
EXPECT("duels offer deathroll and life roll", #opts == 2)
opts[2].func(nil, "life")
DownToOneWagerStart:Click()
EXPECT("life roll duel sent", ns.game and ns.game.mode == "life" and lastAddon().msg:match(":life$"))
EXPECT("the whisper states the wager", lastChat().chan == "WHISPER" and lastChat().msg:find("WAGER 5g per person", 1, true))

-- Receiving a life roll challenge.
ns.game = nil
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:55:300:20000:Corvin Ashby:life", "WHISPER", "Corvin")
EXPECT("incoming life roll", ns.incoming and ns.incoming.mode == "life" and ns.incoming.stake == 20000)
DownToOneRollButton:Click()
EXPECT("accepting starts a life roll duel", ns.game.mode == "life" and ns.game.start == 300)

-- Wager lines
local m, s = ns.WagerLine(50000, "elim", 4)
EXPECT("elim: pot", m == "WAGER 5g" and s:find("pot 20g", 1, true))
m, s = ns.WagerLine(50000, "life", 3)
EXPECT("life: winner takes", s:find("winner takes 10g", 1, true))
EXPECT("no wager: for fun", ns.WagerLine(0) == "For fun")
