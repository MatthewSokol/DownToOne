-- LagLens (optional): counts, marks and state reach it when it's there, and nothing breaks when it isn't.
local counts, marks, provided = {}, {}, {}
LagLens = {
  Count = function(addon, key, n) counts[addon .. "/" .. key] = (counts[addon .. "/" .. key] or 0) + (n or 1) end,
  Mark = function(addon, text) marks[#marks + 1] = addon .. ": " .. text end,
  Provide = function(addon, fn) provided[addon] = fn end,
}
LOGIN()
local ns = DownToOne
STUB_GROUP = { "Aldren", "Brisa" }
EXPECT("state provider registered at load", type(provided.DownToOne) == "function")
local s = provided.DownToOne("api")
EXPECT("idle state: no game", s.game == "none" and s.players == 0 and s.lobby == false)

ns.StartGame(ns.Game.New({ kind = "duel", start = 100, stake = 0, players = { "Brisa", "Aldren" } }))
EXPECT("game start marked", marks[1] == "DownToOne: game started")
s = provided.DownToOne("snapshot")
EXPECT("state shows the duel", s.game == "duel" and s.players == 2 and s.number == 100)
local n = 0
for k, v in pairs(s) do
  n = n + 1
  EXPECT("plain value for " .. k, type(v) == "number" or type(v) == "boolean" or (type(v) == "string" and #v < 20))
end
EXPECT("at most 20 keys", n <= 20)

FIRE("CHAT_MSG_SYSTEM", "You have been afk.")
ROLL_AS("Brisa", 1, 100); SETTLE()
EXPECT("system lines and rolls counted", (counts["DownToOne/syslines"] or 0) >= 2 and counts["DownToOne/rolls"] == 1)
EXPECT("game over marked", marks[#marks] == "DownToOne: game over", table.concat(marks, " | ") .. " state=" .. tostring(ns.game.state))
FIRE("CHAT_MSG_ADDON", "DownToOne", "N:1", "WHISPER", "Brisa-Testrealm")
EXPECT("addon messages counted", counts["DownToOne/addonmsgs"] == 1)
for _, m in ipairs(marks) do EXPECT("no names in marks: " .. m, not m:find("Brisa") and not m:find("Aldren")) end

SLASH("demo duel")
EXPECT("the tour's games aren't marked", marks[#marks] == "DownToOne: game over")
SLASH("demo off")

LagLens = nil
ns.StartGame(ns.Game.New({ kind = "duel", start = 100, players = { "Aldren", "Brisa" } }))
FIRE("CHAT_MSG_SYSTEM", "You have been afk.")
EXPECT("without LagLens nothing breaks", ns.game.state == "playing")
