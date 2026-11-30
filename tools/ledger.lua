-- The ledger window: entries, Forgive with a confirmation, and its three ways in.
LOGIN()
local ns = DownToOne
DownToOneDB.ledger = { Brisa = 50000, Corvin = -20000 }
ns.fullNames.Brisa = "Brisa Thornwood"

-- Way 1: the window's Ledger button.
SLASH("")
DownToOneLedgerButton:Click()
EXPECT("Ledger button opens the list", DownToOneLedgerFrame:IsShown())
EXPECT("two entries, sorted by shown name", DownToOneForgive1 and DownToOneForgive2)
-- Forgive asks first.
DownToOneForgive1:Click()
EXPECT("first click only asks", DownToOneDB.ledger.Brisa == 50000 and DownToOneForgive1:GetText() == "Sure?")
DownToOneForgive1:Click()
EXPECT("second click clears Brisa", DownToOneDB.ledger.Brisa == nil and DownToOneDB.ledger.Corvin == -20000)
-- An unconfirmed Forgive goes back to normal.
DownToOneForgive1:Click()
STUB_NOW = STUB_NOW + 10
RUN_TIMERS()
DownToOneForgive1:Click()
EXPECT("a late second click only asks again", DownToOneDB.ledger.Corvin == -20000 and DownToOneForgive1:GetText() == "Sure?")
DownToOneLedgerButton:Click()
EXPECT("Ledger button closes it again", not DownToOneLedgerFrame:IsShown())

-- Way 2: the portrait menu.
local items = OPEN_MENU("MENU_UNIT_SELF")
local found
for _, it in ipairs(items) do if it.text == "Deathroll ledger" then found = it end end
EXPECT("self menu has Deathroll ledger", found ~= nil)
found.fn()
EXPECT("menu opens the list", DownToOneLedgerFrame:IsShown())

-- Way 3: the commands, which now take a full name too.
SLASH("ledger")
SLASH("forgive Corvin Ashby")
EXPECT("/dto forgive with a full name clears the entry", DownToOneDB.ledger.Corvin == nil)
