-- What's new after an upgrade, held back during combat.
DownToOneDB = { lastSeenVersion = "0.2.0" }
C_AddOns.GetAddOnMetadata = function(_, key) return key == "Version" and "0.3.0" or nil end
LOGIN()
STUB_COMBAT = true
FIRE("PLAYER_ENTERING_WORLD"); RUN_TIMERS()
EXPECT("not in combat", not rawget(_G, "DownToOneWhatsNew"))
STUB_COMBAT = false
FIRE("PLAYER_REGEN_ENABLED"); RUN_TIMERS()
EXPECT("after combat: what's new", DownToOneWhatsNew:IsShown())
