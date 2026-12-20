-- Group lobbies (host and guest), duel challenges both ways, and the portrait menus.
LOGIN()
local ns = DownToOne
local function reset() ns.game, ns.lobby, ns.incoming = nil, nil, nil; STUB_SENT, STUB_ADDON_SENT = {}, {} end
local function lastAddon() return STUB_ADDON_SENT[#STUB_ADDON_SENT] or {} end
local function lastChat() return STUB_SENT[#STUB_SENT] or {} end

-- Solo: no group lobby.
SLASH("group"); START_PROMPT()
EXPECT("no lobby without a group", ns.lobby == nil)

-- Host: open, players join by chat "1" and by the addon, then start.
STUB_GROUP = { "Aldren", "Brisa", "Corvin", "Dagny" }
reset()
SLASH("group"); START_PROMPT()
EXPECT("lobby open", ns.lobby and ns.lobby.host == "Aldren")
EXPECT("lobby announced to the party", STUB_SENT[1] and STUB_SENT[1].chan == "PARTY" and STUB_SENT[1].msg:find("Type 1 to join"))
EXPECT("lobby addon message", STUB_ADDON_SENT[1] and STUB_ADDON_SENT[1].msg:match("^L:%d+:1000:first:0:Aldren$"), STUB_ADDON_SENT[1] and STUB_ADDON_SENT[1].msg)
EXPECT("Start disabled alone", not DownToOneRollButton:IsEnabled())
FIRE("CHAT_MSG_PARTY", "1", "Brisa-Testrealm")
FIRE("CHAT_MSG_ADDON", "DownToOne", "J:" .. ns.lobby.id, "PARTY", "Corvin")
FIRE("CHAT_MSG_PARTY", "1", "Dagny")
FIRE("CHAT_MSG_PARTY", "-1", "Dagny")
EXPECT("joined: Aldren, Brisa, Corvin", table.concat(ns.lobby.players, ",") == "Aldren,Brisa,Corvin", table.concat(ns.lobby.players, ","))
EXPECT("roster sent to addon users", lastAddon().msg == "R:" .. ns.lobby.id .. ":Aldren,Brisa,Corvin")
EXPECT("Start enabled", DownToOneRollButton:IsEnabled())
DownToOneRollButton:Click()
EXPECT("game started in join order", ns.game and table.concat(ns.game.players, ",") == "Aldren,Brisa,Corvin" and ns.lobby == nil)
EXPECT("start sent to addon users", lastAddon().msg:match("^S:%d+:1000:first:0:Aldren,Brisa,Corvin$"))
EXPECT("order announced", lastChat().msg:find("Aldren > Brisa > Corvin", 1, true))

-- Guest: a lobby from Brisa, join, then her start message begins the game here too.
reset()
FIRE("CHAT_MSG_ADDON", "DownToOne", "L:4242:500:elim:20000", "PARTY", "Brisa-Testrealm")
EXPECT("guest sees the lobby", ns.lobby and ns.lobby.host == "Brisa" and ns.lobby.mode == "elim" and ns.lobby.stake == 20000)
DownToOneRollButton:Click()
EXPECT("Join sends J with my name", lastAddon().msg == "J:4242:Aldren")
FIRE("CHAT_MSG_ADDON", "DownToOne", "R:4242:Brisa,Aldren", "PARTY", "Brisa")
EXPECT("roster from the host; joined, so the button asks for the buy-in", #ns.lobby.players == 2 and DownToOneRollButton:GetText():find("Pay buy-in", 1, true))
FIRE("CHAT_MSG_ADDON", "DownToOne", "R:4242:Mallory", "PARTY", "Corvin")
EXPECT("roster from someone else ignored", #ns.lobby.players == 2)
FIRE("CHAT_MSG_ADDON", "DownToOne", "S:4242:500:elim:20000:Brisa,Aldren", "PARTY", "Brisa")
EXPECT("guest game started", ns.game and ns.game.mode == "elim" and ns.game.players[1] == "Brisa" and ns.game.start == 500)

-- Duel challenge sent: the target rolls first, which accepts.
reset()
STUB_TARGET = "Brisa"
SLASH("duel"); START_PROMPT()
EXPECT("duel game waiting on Brisa", ns.game and ns.game.kind == "duel" and ns.game.players[1] == "Brisa" and ns.game.waiting)
EXPECT("challenge whispered", lastChat().chan == "WHISPER" and lastChat().target == "Brisa" and lastChat().msg:find("/roll 1000"))
EXPECT("addon challenge whispered", lastAddon().chan == "WHISPER" and lastAddon().msg:match("^D:%d+:1000:0:Aldren:first$"))
EXPECT("can't roll before she accepts", not DownToOneRollButton:IsEnabled())
ROLL_AS("Brisa", 400, 1000)
SETTLE()
EXPECT("her roll accepted: my turn", ns.game.max == 400 and DownToOneRollButton:IsEnabled())
FIRE("CHAT_MSG_ADDON", "DownToOne", "N:" .. ns.game.id, "WHISPER", "Brisa")
EXPECT("a decline after the game began is ignored", ns.game.state == "playing")

-- Duel challenge received: one click rolls and accepts.
reset()
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:777:250:50000", "WHISPER", "Corvin-Testrealm")
EXPECT("incoming challenge shown", ns.incoming and ns.incoming.short == "Corvin" and DownToOneAltButton:IsShown())
STUB_ROLL = 100
DownToOneRollButton:Click()
EXPECT("accept = my roll 1-250", STUB_ROLLS[#STUB_ROLLS].high == 250 and ns.game.players[1] == "Aldren" and ns.game.max == 100)
-- and Decline
reset()
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:778:250:0", "WHISPER", "Corvin")
DownToOneAltButton:Click()
EXPECT("decline whispers N", lastAddon().msg == "N:778" and lastAddon().target == "Corvin" and ns.incoming == nil)
-- The challenger hears the decline.
reset()
SLASH("duel"); START_PROMPT()
FIRE("CHAT_MSG_ADDON", "DownToOne", "N:" .. ns.game.id, "WHISPER", "Brisa")
EXPECT("declined duel cancelled", ns.game.state == "cancelled")

-- Portrait menus
reset()
local items = OPEN_MENU("MENU_UNIT_SELF")
local labels = {}
for _, it in ipairs(items) do labels[#labels + 1] = it.text or it.title end
EXPECT("self menu: group, practice and ledger", table.concat(labels, ",") == "Down to One,Start group deathroll,Practice deathroll,Deathroll ledger", table.concat(labels, ","))
items = OPEN_MENU("MENU_UNIT_TARGET", { unit = "target" })
EXPECT("target menu: duel", items[2] and items[2].text == "Deathroll duel")
items[2].fn(); START_PROMPT()
EXPECT("menu duel challenges the target", ns.game and ns.game.players[1] == "Brisa")
STUB_TARGET = nil
items = OPEN_MENU("MENU_UNIT_FRIEND", { name = "Corvin", server = "Testrealm" })
EXPECT("chat name menu: duel", items[2] and items[2].text == "Deathroll duel")

-- A challenge nobody answers runs out.
reset()
STUB_TARGET = "Brisa"
SLASH("duel"); START_PROMPT()
EXPIRE()
EXPECT("unanswered duel times out", ns.game.state == "cancelled" and ns.game.why:find("in time"))

-- The challenger can withdraw: Cancel, and the other player's prompt goes away too.
reset()
STUB_TARGET = "Brisa"
SLASH("duel"); START_PROMPT()
EXPECT("challenge times out after a minute", ns.DUEL_TIMEOUT == 60)
EXPECT("Cancel shown while waiting", DownToOneAltButton:IsShown() and DownToOneAltButton:GetText() == "Cancel", DownToOneAltButton:GetText())
local id = ns.game.id
DownToOneAltButton:Click()
EXPECT("cancelled", ns.game.state == "cancelled" and ns.game.why == "Challenge cancelled", ns.game.why)
EXPECT("the other addon hears it", lastAddon().msg == "N:" .. id and lastAddon().target == "Brisa")
EXPECT("a player without the addon gets a whisper", lastChat().chan == "WHISPER" and lastChat().msg:find("cancelled"))
EXPECT("no Cancel once it's withdrawn", not DownToOneAltButton:IsShown())
-- /dto cancel does the same.
reset()
SLASH("duel"); START_PROMPT()
id = ns.game.id
SLASH("cancel")
EXPECT("/dto cancel withdraws the challenge", ns.game.state == "cancelled" and lastAddon().msg == "N:" .. id)
STUB_TARGET = nil

-- The challenged side: a withdrawn challenge disappears, and one left alone runs out.
reset()
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:779:250:0", "WHISPER", "Corvin")
FIRE("CHAT_MSG_ADDON", "DownToOne", "N:779", "WHISPER", "Corvin")
EXPECT("withdrawn challenge gone", ns.incoming == nil)
reset()
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:780:250:0", "WHISPER", "Corvin")
FIRE("CHAT_MSG_ADDON", "DownToOne", "N:780", "WHISPER", "Brisa")
EXPECT("someone else can't withdraw it", ns.incoming and ns.incoming.id == "780")
EXPIRE()
EXPECT("an unanswered incoming challenge runs out", ns.incoming == nil)

-- A challenge I accepted, then withdrawn by the challenger, ends my side of the game.
reset()
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:781:250:0", "WHISPER", "Corvin")
STUB_ROLL = 100; DownToOneRollButton:Click(); SETTLE()
EXPECT("accepted: playing", ns.game.id == "781" and ns.game.state == "playing")
FIRE("CHAT_MSG_ADDON", "DownToOne", "N:781", "WHISPER", "Corvin")
EXPECT("withdrawn after I accepted: cancelled", ns.game.state == "cancelled" and ns.game.why:find("cancelled"), ns.game.why)

-- Stuck in a duel with Corvin (he left it): his new challenge replaces it instead of an automatic no.
reset()
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:782:250:0", "WHISPER", "Corvin")
STUB_ROLL = 100; DownToOneRollButton:Click(); SETTLE()
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:783:300:0", "WHISPER", "Corvin")
EXPECT("old duel dropped, new challenge shown", ns.game.state == "cancelled" and ns.incoming and ns.incoming.id == "783")
EXPECT("no automatic decline", lastAddon().msg ~= "N:783")
-- In a game with someone else: the challenge still shows, and accepting it leaves that game.
reset()
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:784:250:0", "WHISPER", "Corvin")
STUB_ROLL = 100; DownToOneRollButton:Click(); SETTLE()
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:785:300:0", "WHISPER", "Brisa")
EXPECT("the challenger hears I'm in a game, not a no", lastAddon().msg == "B:785")
EXPECT("the challenge shows over my game", ns.incoming and ns.incoming.id == "785" and ns.game.state == "playing")
EXPECT("its button says it leaves my game", DownToOneRollButton:GetText() == "Leave game, roll 1-300", DownToOneRollButton:GetText())
DownToOneAltButton:Click()
EXPECT("Decline goes back to my game", ns.incoming == nil and ns.game.id == "784" and ns.game.state == "playing"
  and DownToOneRollButton:GetText():find("^Roll"))
FIRE("CHAT_MSG_ADDON", "DownToOne", "D:786:300:0", "WHISPER", "Brisa")
local old = ns.game
STUB_ROLL = 120; DownToOneRollButton:Click(); SETTLE()
EXPECT("accepting leaves the old game", old.state == "cancelled" and old.why:find("left for a duel"), old.why)
local told
for _, m in ipairs(STUB_ADDON_SENT) do if m.msg == "E:784" and m.target == "Corvin" then told = true end end
EXPECT("Corvin's addon hears I left", told)
EXPECT("the new duel runs", ns.game.id == "786" and ns.game.state == "playing" and ns.game.max == 120)
-- The challenger is told the player is busy, and keeps waiting.
reset()
STUB_TARGET = "Brisa"
SLASH("duel"); START_PROMPT()
FIRE("CHAT_MSG_ADDON", "DownToOne", "B:" .. ns.game.id, "WHISPER", "Brisa")
EXPECT("a busy note keeps the challenge open", ns.game.state == "playing" and ns.ChallengePending() == ns.game)
STUB_TARGET = nil
reset()
STUB_TARGET = "Brisa"
SLASH("duel"); START_PROMPT()
FIRE("CHAT_MSG_ADDON", "DownToOne", "N:" .. ns.game.id .. ":busy", "WHISPER", "Brisa")
EXPECT("challenger sees busy, not declined", ns.game.state == "cancelled" and ns.game.why:find("another game"), ns.game.why)
STUB_TARGET = nil
