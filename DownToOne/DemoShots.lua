-- Dev builds only (a #@do-not-package@ block in the TOC; release zips never hold this file): screenshot
-- mode for the demo. /dto demo shots hides the DEMO marker and the tour panel; again shows them.
-- /dto demo next, back and <step> still move through the tour.
local _, ns = ...

ns.Demo.Command = function(word)
  if word ~= "shots" then return false end
  if not ns.demo then ns.Demo.Show(1) end
  local d = ns.demo
  if not d then return true end
  d.shots = not d.shots
  ns.Demo.OnChange()
  ns.Print("demo screenshot mode %s.", d.shots and "on: no DEMO marker or tour panel" or "off")
  return true
end
