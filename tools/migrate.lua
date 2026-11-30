-- The one-time logging upgrade: an existing dev install with no saved choice keeps basic.
DownToOneDB = { start = 500 } -- saved data from an older version, no chatLog
LOGIN()
local ns = DownToOne
EXPECT("existing dev install gets basic saved", DownToOneDB.chatLog == "basic" and DownToOneDB.chatLogMigrated)
DownToOneDB.chatLog = nil
ns.MigrateChatLevel(false)
EXPECT("runs only once", DownToOneDB.chatLog == nil)
-- A saved choice is never changed.
DownToOneDB.chatLogMigrated, DownToOneDB.chatLog = nil, "verbose"
ns.MigrateChatLevel(false)
EXPECT("saved verbose kept", DownToOneDB.chatLog == "verbose")
-- A release build doesn't migrate.
DownToOneDB.chatLogMigrated, DownToOneDB.chatLog = nil, nil
C_AddOns.GetAddOnMetadata = function(_, key) return key == "Version" and "0.0.2" or nil end
ns.MigrateChatLevel(false)
EXPECT("release build: stays off", DownToOneDB.chatLog == nil and ns.ChatLevel() == "off")
