# Backlog

Work to pick from. One line per item: `- [ ] P3 **Title:** what and why (source; level)`, where P3 is the priority (P0-P5).

## Inbox

- [ ] P2 **Auto-fill the owed gold:** test on Forever whether `/run PickupPlayerMoney(10000) AddTradeMoney()` puts 1g in an open trade. If it does, the pay button fills in the amount on your click (Trade stays your click). If it errors, auto-fill is impossible (SetTradeMoney and the gold box are forbidden). (user, 2026-12-20; level: P2 if the test works)
- [ ] P3 **Wager prompt defaults:** a player reported 50g from 500 as the defaults. The code defaults are 1000 and 0g; the prompt remembers your last wager and start. Answer: their own prompt (target Gus, minimap button, Challenge), the first thing they did after installing. It was a fresh install, never used. Their own prompt shows 1000 and 0c there (defaults unchanged since the first commit), so 50g/500 must be Gus's terms: Gus's challenge or open lobby takes the window over when it opens, and its button reads "Roll 1-500 to accept" / "Join". Check: does Gus's `/dto settings` show 50g and 500? If so, make a received challenge or lobby unmistakably theirs (and offer Challenge back). Option either way: start the wager at 0g every time, keep remembering the start. (verbal report, 2026-12-20)
- [ ] P3 **Several games at once:** play more than one game at a time. The server's roll line only says name and range, so before each roll the addon sends the game id on the addon channel, and when you're in more than one game a chat line says which game the roll is for ("this roll is for the game with …"). Rolls still come only from the server. (user, 2026-12-20)

## Next

## Later

- [ ] P3 **Screenshot retakes** #screenshot-retake: 6 minor shots from the 2026-12-18 listing sweep. Do them while working on this mod, or in the next broad screenshot sweep (screenshot sweep 2026-12-18; level: none)
  - [ ] P3 Shared setup: install the PR #37 build (`chore/shots-solid-backdrop`: solid window backdrops in screenshot mode), with only Down to One on (no HUD, nameplate or chat-bubble addons). Stand somewhere dark and even, with no red ground or sky, then `/reload` and `/dto demo shots`. Crop each window with 4 px of 0x0d0b0a fill outside its border, like `wager.png`. Afterwards: `/dto demo shots` (off), `/dto demo off`, turn the other addons back on and put window positions back.
  - [ ] P3 `docs/screenshots/duel.png`: red world in a 3-4 px margin outside the border, and the world tints the window brown. Staging: `/dto demo duel`, main window only, crop 554x626.
  - [ ] P3 `docs/screenshots/ladder.png`: red world margin and brown tint, as in duel. Staging: `/dto demo group`, main window only, crop 554x626.
  - [ ] P3 `docs/screenshots/life.png`: red world margin and brown tint, as in duel. Staging: `/dto demo life`, main window only, crop 554x626.
  - [ ] P3 `docs/screenshots/ledger.png`: red world margin and brown tint. Staging: `/dto demo ledger`, ledger window only.
  - [ ] P3 `docs/screenshots/countdown.gif`: the red world tints the window maroon. Staging: `/dto demo won`, record before taking won.png: window plus the centre-screen 3 · 2 · 1 then YOU WON, 720x444, 5 fps, in a dark spot.
  - [ ] P3 `docs/screenshots/won.png`: another addon's HUD (health/power arcs and a bubble icon) is in frame. Staging: the end state of `/dto demo won`, after the GIF: window plus YOU WON 25g, with no HUD addon on.
  - [ ] P4 `docs/screenshots/owe.png` (optional): its margins are dark world, not fill, and 2 px wider than the others (560x630). Staging: `/dto demo owe`, main window only, crop 554x626.

## Done
