# Down to One (Deathroll)

Deathroll duels and party gold games in WoW Forever, on a ladder of shrinking bars. Challenge your target or roll with the whole group. Every roll spins before it's revealed, the screen flashes, and the winner gets a big **YOU WON** banner with the gold they took. You click your own rolls, and the stake is paid with two clicks.

![Every roll adds a shorter bar, all the way down to 1](docs/screenshots/ladder.png)

## What makes Down to One different

- **Every roll stays on screen.** Each roll adds a bar under the last one, starting as wide as it and shrinking to the new number, so you see the whole fall to 1.
- **Suspense, not a dice log.** Each roll spins and ticks before the number lands (longer near the end). Red, blue and green screen flashes mark eliminations, survivals and wins.
- **You click your own roll.** The Roll button only lights up on your turn. Auto-roll exists, but it's off and tucked under Advanced.
- **Stakes paid in two clicks.** One click opens the trade, the next puts the gold in, and you press Trade. Elimination games collect buy-ins to the host first, so the pot is real.
- **Nobody else needs the addon.** Others join by typing `1` in party chat and roll with plain `/roll`. Rolls are read from the server's own roll lines, so they can't be faked.

## Features

- **Duels:** right-click a player's portrait → Deathroll duel. They accept by rolling first.
- **Group games:** right-click your own portrait → Start group deathroll. Pick *First to 1 loses* (the loser pays everyone), *Elimination* (the last player standing takes the pot) or a *Life roll*.
- **Life rolls:** the first to roll a 1 **wins**, and everyone else pays them the wager. The bars turn green as they near 1.
- **The wager up front:** starting a game asks for the wager per person. It shows big in the window, and every invite and challenge leads with it.
- **Tension:** the window pulses red (or green in a life roll) as the number nears 1, and each turn has a countdown that flashes in its last 5 seconds. The countdown never rolls for anyone. Once a roll is from 10 or less, the players count down 3 · 2 · 1 in the middle of the screen, like a pull timer, before the number lands.
- **Final two:** in a group game, the last two players see it as a duel.
- **Full names:** players show with first name and surname.
- **Ledger:** remembers who still owes whom.

## How to use it

1. Type `/dto practice` to try it alone: click **Roll** until you hit 1.
2. Set a starting number and a stake in `/dto settings`, or play for fun with no stake.
3. Right-click a portrait to start a duel or a group game.

| Game | Ways to start it |
|---|---|
| Group deathroll | Right-click your own portrait → **Start group deathroll** · `/dto group` · **Group deathroll** in the window |
| Duel | Right-click a player's portrait → **Deathroll duel** · `/dto duel` with them targeted · **Duel target** in the window |
| Roll on your turn | The **Roll** button · the keybinding (Key Bindings → Down to One) · `/dto roll` |

## Screen flashes

| Flash | When |
|---|---|
| Red | A player is eliminated in a group game, you lose a duel, or someone else wins a life roll |
| Blue | You survive your roll |
| Green | You win, or someone wins a group game or a life roll |
![The winner's screen: a green flash and YOU WON with the gold](docs/screenshots/won.png)

## Stakes and payouts

When a game with a stake ends, the window shows who you owe:

1. Click **Open trade with &lt;name&gt;**. Stand close, and the trade opens.
2. The cursor goes to the trade window's gold box: type the amount it shows (the game doesn't let addons put gold in a trade).
3. Press **Trade** yourself. The addon never accepts a trade for you.

In an elimination game, everyone pays the buy-in to the host before the first roll. The host sees who has paid, and guests get a **Pay buy-in** button. The host pays the pot to the winner the same way. Anything unpaid stays in the ledger: `/dto ledger` shows it, `/dto pay` picks it up again, and `/dto forgive <name>` clears it.

## Game versions and the rules

- Made for **WoW Forever**.
- Every roll, trade and payment is your own click. The one exception is Auto-roll, which you have to turn on; it only rolls your turn in a game you already joined. The addon never accepts a trade, and it only moves gold you put in yourself.
- Deathrolling for in-game gold only. Anything tied to real money breaks Blizzard's terms.

## Settings and commands

- `/dto` opens the window. `/dto settings` (or `options`) opens the settings: starting number, stake, group mode, flashes, sounds, chat logging, and under Advanced, Fast mode and Auto-roll.
- `/dto group`, `/dto duel [name]`, `/dto practice [start] [life]`, `/dto roll`, `/dto cancel`, `/dto timer <seconds>|off`
- `/dto pay`, `/dto ledger`, `/dto forgive <name>`, `/dto start anyway` (starts an elimination game before every buy-in has arrived)
- `/dto flash red|blue|green|won` previews the flashes.
- `/dto log off|basic|verbose` sets how much the addon logs to chat (off by default).

## Support

This is an alpha. Report bugs and ideas in the CurseForge comments. A screenshot of the window helps.

## License

MIT
