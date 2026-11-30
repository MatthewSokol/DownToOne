-- Loads the addon solo and checks the basics: saved settings, slash commands, chat logging, money text.
LOGIN()
local ns = DownToOne
EXPECT("DownToOne global exists", ns ~= nil)
EXPECT("defaults filled in", DownToOneDB.start == 1000 and DownToOneDB.mode == "first", DownToOneDB.start)
EXPECT("fresh install: chatLog not saved, off", DownToOneDB.chatLog == nil and DownToOneDB.chatLogMigrated == true)
EXPECT("/dto and /downtoone registered", SLASH_DOWNTOONE1 == "/dto" and SLASH_DOWNTOONE2 == "/downtoone")

-- Dev build detection: only a clean release tag is a release.
for v, dev in pairs({ ["@project-version@"] = true, ["v1.0.3-2-gabc1234"] = true, ["1.0.3-dirty"] = true,
  ["abc1234"] = true, ["candidate/v1.0.0"] = true, ["dev"] = true, [""] = true, ["1.2.0"] = false, ["v1.2.0"] = false }) do
  EXPECT("IsDevVersion(" .. v .. ")", ns.IsDevVersion(v) == dev)
end
EXPECT("logging is off by default, on every build", ns.ChatLevel() == "off", ns.ChatLevel())
SLASH("log verbose")
EXPECT("/dto log verbose saved", DownToOneDB.chatLog == "verbose")
SLASH("debug")
EXPECT("/dto debug from verbose with nothing before: basic", DownToOneDB.chatLog == "basic", DownToOneDB.chatLog)
SLASH("debug")
EXPECT("/dto debug turns verbose on", DownToOneDB.chatLog == "verbose")
SLASH("debug")
EXPECT("/dto debug returns to the saved basic, not the default", DownToOneDB.chatLog == "basic")
SLASH("log off")
SLASH("debug"); SLASH("debug")
EXPECT("/dto debug returns to a saved off", DownToOneDB.chatLog == "off")
DownToOneDB.chatLog = nil
SLASH("log nonsense")
EXPECT("bad level rejected", DownToOneDB.chatLog == nil)

-- Money
EXPECT("MoneyText 0", ns.MoneyText(0) == "0c")
EXPECT("MoneyText 12g 34s 5c", ns.MoneyText(123405) == "12g 34s 5c", ns.MoneyText(123405))
EXPECT("MoneyText 50g", ns.MoneyText(500000) == "50g")
EXPECT("ParseMoney 10", ns.ParseMoney("10") == 100000)
EXPECT("ParseMoney 12g 50s", ns.ParseMoney("12g 50s") == 125000)
EXPECT("ParseMoney 2.5g", ns.ParseMoney("2.5g") == 25000)
EXPECT("ParseMoney junk", ns.ParseMoney("lots") == nil)

-- Help: help and ? list the commands; an unknown word gets one line, not the whole list.
SLASH("help")
EXPECT("/dto help lists the commands", LAST_CHAT and LAST_CHAT:find("Down to One", 1, true))
LAST_CHAT = nil
SLASH("?")
EXPECT("/dto ? lists them too", LAST_CHAT and LAST_CHAT:find("commands", 1, true))
SLASH("frobnicate")
EXPECT("unknown word: one line", LAST_CHAT and LAST_CHAT:find("Unknown command 'frobnicate': /dto help lists them.", 1, true), LAST_CHAT)
SLASH("settings")
SLASH("options")
