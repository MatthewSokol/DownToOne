# Changelog

All notable changes. The format follows Keep a Changelog; versions follow Semantic Versioning.

## [Unreleased]

### Added
- **LagLens reports:** with LagLens installed, its lag snapshots now show what Down to One was doing: system lines read, rolls and addon messages per second, when games start and end, and the game, lobby, challenge and ledger state. No player names. Without LagLens nothing changes.

### Fixed
- Right-clicking a portrait in combat or in restricted content no longer causes "execution tainted by 'DownToOne'" errors in the game's menu: Down to One leaves its menu entries out there (use `/dto` instead).

## [1.1.0] - 2026-12-20

### Added
- **History:** every duel and group game you finish is kept, and a History window sums it up side by side: this session, this week, this month and all time (games, won, lost, win rate, gold won and paid, net), with your latest games below. Open it with `/dto history`, the Ledger's **History** button, or right-click your portrait → Deathroll history. `/dto history chat` prints the summary. Practice doesn't count, and the tour shows made-up history.

## [1.0.0] - 2026-12-20

### Changed
- **First full release:** Down to One leaves Beta. Same features as 0.4.0: duels, group games, life rolls, wagers and the ledger, the demo tour and the What's new popup.

## [0.4.0] - 2026-12-19

### Added
- **Demo tour:** `/dto demo` walks you through every feature with made-up players, in about two minutes: a wagered duel with the turn countdown, the final countdown and YOU WON, a group game, a life roll, the wager prompt, paying up and the ledger. **Next**, **Back** and **End tour** move through it. Every window shows DEMO, and nothing is rolled, sent, traded or saved while it's on.
- **What's new:** after an update, a small popup lists what's new since the version you last played, with a **Take the tour** button. A new install gets a welcome instead. `/dto whatsnew` shows it again.

### Fixed
- The player list under the ladder no longer gives the result away: during the spin and the 3 · 2 · 1, it shows only rolls already revealed, so a knockout appears with the reveal.
- `/dto help` no longer says `/dto pay` puts the gold in: it opens the trade, and you type the gold and press Trade.
- The "You owe" line now says to type the gold yourself (the addon can't put it in), and long status lines wrap inside the window.

## [0.3.0] - 2026-12-11

### Added
- **Cancel a challenge:** while you wait for someone to accept your duel, a **Cancel** button (or `/dto cancel`) withdraws it, and their prompt goes away too. A challenge nobody answers now runs out after 1 minute instead of 2, with the time left shown on both sides.

### Fixed
- After a duel challenge was withdrawn, later challenges between the same two players no longer come back as "declined". If the other player had already rolled to accept, their game is now cancelled too, and a new challenge from the same player replaces a duel left hanging. A player busy in another game now shows as "is in another game", not "declined".
- Paying a wager no longer hits a Lua error when the trade opens. The trade window's gold box is off limits to addons, so the addon no longer puts the cursor there: click the box and type the amount chat shows.

## [0.2.0] - 2026-12-09

### Added
- **Final countdown:** once a roll is from 10 or less, the reveal counts down a big 3 · 2 · 1, each beat louder and bigger (red, or green in a life roll), before the number lands. Players in the game also see it as a pull timer in the middle of the screen; spectators do not.

### Fixed
- Paying a wager no longer fails with a blocked-action error. The game doesn't let addons put gold in a trade, so when the trade opens, the cursor goes to the gold box and the window says what to type. Once the gold is in, it says to press Trade.

## [0.1.0] - 2026-12-09

### Added
- **Wager prompt:** starting a group game or a duel asks for the game type, the starting number and the **wager per person**. It remembers your choice for next time, and refuses a wager you can't cover.
- **Wager on show:** the wager shows big and gold at the top of the window, with what it comes to (the pot, or what the winner takes). Lobby invites and duel challenges lead with it, so everyone sees it before they join.
- **Pulsing near 1:** the window pulses as the number nears 1, faster and brighter the closer it gets: red in a deathroll, green in a life roll.
- **Turn countdown:** 20 seconds by default (`/dto timer <seconds>|off` or the settings). In the last 5 seconds it turns red and ticks, and at zero the player whose turn it is gets a YOUR ROLL! nudge. It never rolls or skips anyone.
- **Life rolls:** the first player to roll a 1 wins, and everyone they beat pays them the wager. They work in duels, group games and practice (`/dto practice life`). The ladder runs blue to green, and the winning bar reads 1 WIN.
- **Ledger window:** opened by the **Ledger** button or by right-clicking your portrait → Deathroll ledger, lists who owes whom with a Forgive button per entry that asks "Sure?" first. `/dto forgive` now also takes a full name.

### Changed
- `/dto help` (or `/dto ?`) lists the commands. A word the addon doesn't know gets a one-line reply instead of the whole list.
- `/dto debug` turns verbose off by going back to the level you had before, not to the default.
- Dev installs from before 0.0.2 that never saved a logging level keep basic, once. New installs start at off.

### Fixed
- On a bar too short for its name (near 1, or OUT), the number now sits after the name instead of on top of it.

## [0.0.1] - 2026-11-29

### Added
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

### Fixed
- A double click (or a late auto-roll) can no longer roll twice in one turn.
- Rolls from characters whose roll lines show a full name with a surname now count, so the bar moves. Before, these rolls were ignored and the bar never moved.
- A roll the game doesn't count no longer locks the Roll button: it frees up again after 3 seconds.

### Changed
- The window shows a ladder of bars: each roll adds a bar under the last one that spins, then shrinks to the roll, so every roll of the game stays visible (the last 10 at once). In elimination games, an OUT bar is followed by a "Back to <start>" bar.
- Players show with their first name and surname: in the window, on the ladder, in banners, lobbies, chat announcements and payment lines. The addon learns full names from roll lines and from other players' addon messages, and remembers them.
- Chat logging is off by default on every build. Turn it on with `/dto log basic`.
- Listed as **Down to One (Deathroll)** in the AddOn List, under the Minigames category.

