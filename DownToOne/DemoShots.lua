-- Dev builds only (a #@do-not-package@ block in the TOC; release zips never hold this file): screenshot
-- mode for the demo. /dto demo shots hides the DEMO marker and the tour panel (through every step and
-- later tours, until /reload); again shows them.
-- /dto demo next, back and <step> still move through the tour.
-- It also makes the windows solid (backdrop alpha 1), so the world behind them doesn't tint the shots.
local _, ns = ...

ns.Demo.Command = function(word)
  if word ~= "shots" then return false end
  if not ns.demo then ns.Demo.Show(1) end
  if not ns.demo then return true end
  -- Kept on ns.Demo, not ns.demo, so it lasts through every step, End tour and a new tour, until toggled off.
  ns.Demo.shots = not ns.Demo.shots
  ns.Demo.OnChange()
  ns.Print("demo screenshot mode %s.", ns.Demo.shots and "on: no DEMO marker or tour panel, for every step until /dto demo shots again" or "off")
  return true
end

-- Solid windows while screenshot mode is on; their own alpha comes back when it's off or the tour ends.
local SOLID = { "DownToOneFrame", "DownToOneLedgerFrame", "DownToOneWagerFrame", "DownToOneHistoryFrame" }
local ownAlpha = {} -- frame -> its alpha before screenshot mode
local onChange = ns.Demo.OnChange
ns.Demo.OnChange = function(...)
  onChange(...)
  local solid = ns.demo ~= nil and ns.Demo.shots
  for _, name in ipairs(SOLID) do
    local f = rawget(_G, name)
    if f and f.GetBackdropColor then
      local r, g, b, a = f:GetBackdropColor()
      if solid and not ownAlpha[f] then
        ownAlpha[f] = a or 1; f:SetBackdropColor(r, g, b, 1)
      elseif not solid and ownAlpha[f] then
        f:SetBackdropColor(r, g, b, ownAlpha[f]); ownAlpha[f] = nil
      end
    end
  end
end
