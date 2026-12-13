-- Dev builds only (a #@do-not-package@ block in the TOC; release zips never hold this file): screenshot
-- mode for the demo. /dto demo shots hides the DEMO marker and the tour panel (through every step and
-- later tours, until /reload); again shows them.
-- /dto demo next, back and <step> still move through the tour.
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
