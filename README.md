# Down to One (Deathroll)

Deathroll duels and party gold games in WoW Forever, on a ladder of shrinking bars. Challenge your target or roll with the whole group. Every roll spins before it's revealed, the screen flashes, and the winner gets a big **YOU WON** banner with the gold they took. You click your own rolls, and the stake is paid with two clicks.

![Every roll adds a shorter bar, all the way down to 1](docs/screenshots/ladder.png)

## What makes Down to One different

- **Every roll stays on screen.** Each roll adds a bar under the last one, starting as wide as it and shrinking to the new number, so you see the whole fall to 1.
- **Suspense, not a dice log.** Each roll spins and ticks before the number lands (longer near the end). Red, blue and green screen flashes mark eliminations, survivals and wins.
- **You click your own roll.** The Roll button only lights up on your turn. Auto-roll exists, but it's off and tucked under Advanced.
- **Stakes paid in two clicks.** One click opens the trade, you type the gold, and the second click is Trade. Elimination games collect buy-ins to the host first, so the pot is real.
- **Nobody else needs the addon.** Others join by typing `1` in party chat and roll with plain `/roll`. Rolls are read from the server's own roll lines, so they can't be faked.

## Features

- **Duels:** right-click a player's portrait → Deathroll duel. They accept by rolling first, within a minute. Changed your mind? **Cancel** withdraws the challenge.
- **Group games:** right-click your own portrait → Start group deathroll. Pick *First to 1 loses* (the loser pays everyone), *Elimination* (the last player standing takes the pot) or a *Life roll*.
- **Life rolls:** the first to roll a 1 **wins**, and everyone else pays them the wager. The bars turn green as they near 1.
- **The wager up front:** starting a game asks for the wager per person. It shows big in the window, and every invite and challenge leads with it.
- **Tension:** the window pulses red (or green in a life roll) as the number nears 1, and each turn has a countdown that flashes in its last 5 seconds. The countdown never rolls for anyone. Once a roll is from 10 or less, the players count down 3 · 2 · 1 in the middle of the screen, like a pull timer, before the number lands.
- **Final two:** in a group game, the last two players see it as a duel.
- **Full names:** players show with first name and surname.
- **Ledger:** remembers who still owes whom.
- **History:** your games this session, this week, this month and all time, side by side.

## How to use it

New here? Type `/dto demo` for a two-minute tour of every feature, with made-up players. Nothing is rolled, sent or traded during it.

1. Type `/dto practice` to try it alone: click **Roll** until you hit 1.
2. Set a starting number and a stake in `/dto settings`, or play for fun with no stake.
3. Right-click a portrait to start a duel or a group game.

| Game | Ways to start it |
|---|---|
| Group deathroll | Right-click your own portrait → **Start group deathroll** · `/dto group` · **Group deathroll** in the window |
| Duel | Right-click a player's portrait → **Deathroll duel** · `/dto duel` with them targeted · **Duel target** in the window |
| Roll on your turn | The **Roll** button · the keybinding (Key Bindings → Down to One) · `/dto roll` |

![Set the game, the starting number and the wager before you challenge](docs/screenshots/wager.png)

![A 10g duel: your turn, with the turn countdown](docs/screenshots/duel.png)

![A life roll: the first to roll a 1 wins the pot](docs/screenshots/life.png)

## Screen flashes

| Flash | When |
|---|---|
| Red | A player is eliminated in a group game, you lose a duel, or someone else wins a life roll |
| Blue | You survive your roll |
| Green | You win, or someone wins a group game or a life roll |

![The final countdown: 3, 2, 1 in the middle of the screen, then YOU WON](docs/screenshots/countdown.gif)

![The winner's screen: YOU WON with the gold](docs/screenshots/won.png)

## Stakes and payouts

When a game with a stake ends, the window shows who you owe:

1. Click **Open trade with &lt;name&gt;**. Stand close, and the trade opens.
2. Click the trade window's gold box and type the amount the addon shows (the game doesn't let addons put gold in a trade).
3. Press **Trade** yourself. The addon never accepts a trade for you.

![Lost? The window says who you owe and opens the trade](docs/screenshots/owe.png)

In an elimination game, everyone pays the buy-in to the host before the first roll. The host sees who has paid, and guests get a **Pay buy-in** button. The host pays the pot to the winner the same way. Anything unpaid stays in the ledger: `/dto ledger` shows it, `/dto pay` picks it up again, and `/dto forgive <name>` clears it.

![The ledger: who owes whom, with a Forgive button per row](docs/screenshots/ledger.png)

## Game versions and the rules

- Made for **WoW Forever**.
- Every roll, trade and payment is your own click. The one exception is Auto-roll, which you have to turn on; it only rolls your turn in a game you already joined. The addon never accepts a trade, and it only moves gold you put in yourself.
- Deathrolling for in-game gold only. Anything tied to real money breaks Blizzard's terms.

## Settings and commands

- `/dto` opens the window. `/dto settings` (or `options`) opens the settings: starting number, stake, group mode, flashes, sounds, chat logging, and under Advanced, Fast mode and Auto-roll.
- `/dto group`, `/dto duel [name]`, `/dto practice [start] [life]`, `/dto roll`, `/dto cancel`, `/dto timer <seconds>|off`
- `/dto history` (`/dto history chat` prints it), `/dto pay`, `/dto ledger`, `/dto forgive <name>`, `/dto start anyway` (starts an elimination game before every buy-in has arrived)
- `/dto flash red|blue|green|won` previews the flashes.
- `/dto log off|basic|verbose` sets how much the addon logs to chat (off by default).

<!-- feature-status:start -->
## Feature status

### Released

- **History:** every duel and group game you finish is kept, and a History window sums it up side by side: this session, this week, this month and all time (games, won, lost, win rate, gold won and paid, net), with your latest games below. Open it with `/dto history`, the Ledger's **History** button, or right-click your portrait → Deathroll history. `/dto history chat` prints the summary. Practice doesn't count, and the tour shows made-up history.
- **Demo tour:** `/dto demo` walks you through every feature with made-up players, in about two minutes: a wagered duel with the turn countdown, the final countdown and YOU WON, a group game, a life roll, the wager prompt, paying up and the ledger. **Next**, **Back** and **End tour** move through it. Every window shows DEMO, and nothing is rolled, sent, traded or saved while it's on.
- **What's new:** after an update, a small popup lists what's new since the version you last played, with a **Take the tour** button. A new install gets a welcome instead. `/dto whatsnew` shows it again.
- **Cancel a challenge:** while you wait for someone to accept your duel, a **Cancel** button (or `/dto cancel`) withdraws it, and their prompt goes away too. A challenge nobody answers now runs out after 1 minute instead of 2, with the time left shown on both sides.
- **Final countdown:** once a roll is from 10 or less, the reveal counts down a big 3 · 2 · 1, each beat louder and bigger (red, or green in a life roll), before the number lands. Players in the game also see it as a pull timer in the middle of the screen; spectators do not.
- **Wager prompt:** starting a group game or a duel asks for the game type, the starting number and the **wager per person**. It remembers your choice for next time, and refuses a wager you can't cover.
- **Wager on show:** the wager shows big and gold at the top of the window, with what it comes to (the pot, or what the winner takes). Lobby invites and duel challenges lead with it, so everyone sees it before they join.
- **Pulsing near 1:** the window pulses as the number nears 1, faster and brighter the closer it gets: red in a deathroll, green in a life roll.
- **Turn countdown:** 20 seconds by default (`/dto timer <seconds>|off` or the settings). In the last 5 seconds it turns red and ticks, and at zero the player whose turn it is gets a YOUR ROLL! nudge. It never rolls or skips anyone.
- **Life rolls:** the first player to roll a 1 wins, and everyone they beat pays them the wager. They work in duels, group games and practice (`/dto practice life`). The ladder runs blue to green, and the winning bar reads 1 WIN.
- **Ledger window:** opened by the **Ledger** button or by right-clicking your portrait → Deathroll ledger, lists who owes whom with a Forgive button per entry that asks "Sure?" first. `/dto forgive` now also takes a full name.
- **Deathroll window:** each roll spins before it's revealed, then the bar shrinks and turns red near 1.
- **Click to roll:** the Roll button, a keybinding and `/dto roll` each roll your turn, and only on your turn.
- **Practice:** `/dto practice` lets you roll down to 1 on your own.
- **Screen flashes:** red when a player is eliminated (or you lose a duel), blue when you survive your roll, green when someone wins. You see a group game as a duel once you're in the final two.
- **YOU WON banner:** a big flashing banner with the amount you won. `/dto flash red|blue|green|won` previews them.
- **Group deathrolls:** open a lobby, and players join by clicking Join (with the addon) or typing 1 in party or raid chat. The host starts, and the rolling order is announced.
- **Duels:** challenge your target or a player in chat. They accept by rolling first, with the addon's Roll button or a plain `/roll`.
- **Right-click menus:** your own portrait starts a group deathroll or practice, another player's portrait (target, party, raid, focus, chat name) starts a duel.
- **Settings:** `/dto settings` or `/dto options` sets the starting number, stake, group mode, screen flashes, sounds and chat logging. Fast mode, which skips the suspense, is tucked under Advanced.
- **Stakes:** when you lose, the window shows who you owe, and one click opens the trade. You put the gold in and press Trade yourself. Elimination games collect buy-ins to the host first, and the host pays the pot to the winner.
- **Ledger:** unpaid stakes, with `/dto ledger`, `/dto pay`, `/dto forgive <name>`.
- **Auto-roll:** off by default under Settings → Advanced: rolls your turn by itself after the last reveal. Joining, accepting and paying still take your click.

<!-- feature-status:end -->

## Support

Down to One is in Beta. Report bugs and ideas in the CurseForge comments. A screenshot of the window helps.

## License

MIT
