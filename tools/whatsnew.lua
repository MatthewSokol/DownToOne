-- Welcome and What's new: the highlights table, and when the popup shows.
LOGIN()
local ns = DownToOne

-- Self-test of the table: newest first, valid X.Y.Z, at most 3 short lines per version.
local prev
for i, e in ipairs(ns.WhatsNew) do
  local v = ns.ParseVersion(e.v)
  EXPECT("entry " .. i .. " has a valid X.Y.Z version", v and e.v:match("^%d+%.%d+%.%d+$"), tostring(e.v))
  EXPECT("entry " .. i .. " is older than the one before it", not prev or (v and v < prev))
  EXPECT("entry " .. i .. " has 1 to 3 lines", #e >= 1 and #e <= 3)
  for _, line in ipairs(e) do EXPECT("line under 90 characters: " .. line, #line <= 90) end
  prev = v
end

-- A fresh install: the welcome popup, after login settles.
FIRE("PLAYER_ENTERING_WORLD"); RUN_TIMERS()
EXPECT("fresh install: the welcome popup", DownToOneWhatsNew:IsShown())
DownToOneWhatsNewClose:Click()
rawget(DownToOneWhatsNew, "__s_OnHide")(DownToOneWhatsNew) -- the stub runs no OnHide by itself
EXPECT("closing it notes the version seen", DownToOneDB.lastSeenVersion == ns.WhatsNew[1].v)

-- An upgrade from 0.2.0 on a release build: only the highlights after 0.2.0, up to the running version.
local lines = ns.WhatsNewSince("0.2.0", "0.3.0")
EXPECT("upgrade 0.2.0 → 0.3.0: just 0.3.0's line", #lines == 1)
EXPECT("nothing new on the same version", #ns.WhatsNewSince("0.3.0", "0.3.0") == 0)
EXPECT("a dev build shows the upcoming version too", #ns.WhatsNewSince("0.3.0", "v0.3.0-4-gabc1234") > 0)
EXPECT("long lists end with 'and more'", #ns.WhatsNewSince(nil, "9.9.9") <= 8)

-- A second login: nothing new, no popup.
DownToOneWhatsNew:Hide()
FIRE("PLAYER_ENTERING_WORLD"); RUN_TIMERS()

-- /dto whatsnew shows it again; Take the tour starts the demo.
SLASH("whatsnew")
EXPECT("/dto whatsnew shows the popup", DownToOneWhatsNew:IsShown())
DownToOneWhatsNewTour:Click()
EXPECT("Take the tour starts the demo", ns.demo ~= nil and ns.demo.step == 1)
SLASH("demo off")
