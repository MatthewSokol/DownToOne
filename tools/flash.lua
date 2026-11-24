-- Flashes and banners for each reaction, seen from each seat.
LOGIN()
local ns = DownToOne
local function reveal() UPDATE(DownToOneFrame, 4) end -- runs the spin; the reaction plays at the reveal

-- Duel win: green flash, YOU WON with the stake.
ns.StartGame(ns.Game.New({ kind = "duel", start = 100, stake = 12500, players = { "Aldren", "Brisa" } }))
STUB_ROLL = 50; DownToOneRollButton:Click(); reveal()
EXPECT("survive: blue flash shown", DownToOneFlash:IsShown())
EXPECT("survive: small banner", DownToOneBanner:IsShown())
SETTLE()
ROLL_AS("Brisa", 1, 50); reveal()
EXPECT("win: flash shown", DownToOneFlash:IsShown())
EXPECT("win: banner up", DownToOneBanner:IsShown())
EXPECT("win: YOU WON 1g 25s", ns.lastBanner.text == "YOU WON" and ns.MoneyText(ns.lastBanner.amount) == "1g 25s")
SETTLE()

-- Flashes off: the banner still shows, the screen doesn't wash.
ns.db.flash = false
UPDATE(DownToOneFlash, 5)
ns.StartGame(ns.Game.New({ kind = "duel", start = 100, players = { "Aldren", "Brisa" } }))
STUB_ROLL = 1; DownToOneRollButton:Click(); reveal()
EXPECT("flash off: no wash", not DownToOneFlash:IsShown())
EXPECT("flash off: banner still shows", DownToOneBanner:IsShown())
ns.db.flash = true

-- Previews
SLASH("flash red"); SLASH("flash won"); SLASH("flash purple")
EXPECT("preview won shows the banner", DownToOneBanner:IsShown())
UPDATE(DownToOneBanner, 6)
EXPECT("banner goes away", not DownToOneBanner:IsShown())
