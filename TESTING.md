# Next-release checklist

Every row has an outline id so you can point at it ("2.3.2 failed"), and a tier tag:

- **[beta]**: the minimum bar for shipping a candidate as a CurseForge Beta. That's a clean install, the upgrade from the last release, one quick test of the core feature and one of the new feature, plus screenshots when the change shows in them.
- **[release]**: the bar for promoting that Beta to Release. That's the new features' main rows, with no open problem and a few days in Beta without a new bug.
- **[backlog]**: everything else. It never blocks; a failure becomes a fix and the next Beta.

A problem you note on a [beta] or [release] row is a failed test, and it blocks that step until it's fixed and re-tested. Every row also has a priority level, `[P0]`-`[P5]` (P1 blocks the next Beta or Release, P2 is this cycle, P3 the normal backlog, P4 polish). Feature ideas aren't test rows: they live in [BACKLOG.md](BACKLOG.md).

## 1 Standing rows (every release)

- 1.1 [backlog] [P3] Clean install: the addon loads with no Lua errors (`/console scriptErrors 1`), and `/dto` opens the window.
- 1.2 [backlog] [P3] `/dto settings` and `/dto options` both open the settings page.
- 1.3 [backlog] [P3] Chat logging: `/dto log` shows the level, off on a new install and your saved level otherwise. `/dto log off` silences routine lines, and `/dto debug` twice returns to the level you had, not to off.
- 1.4 [backlog] [P3] Bare command and help (sm-help): `/dto` toggles the window. `/dto help` and `/dto ?` list every command, one line each. `/dto frobnicate` prints only "Unknown command 'frobnicate': /dto help lists them."
- 1.5 [backlog] [P3] Upgrade from v0.0.1: install over your existing copy and `/reload`. Your settings, ledger and saved names are still there. A dev install that never saved a logging level now shows basic, once.
- 1.6 [backlog] [P4] Screenshots: retake `docs/screenshots/ladder.png`, because the window now has a **Ledger** button in its bottom row. Hide every name, as before.

## 2 Unit: first playable version (PRs #1–#6)

### 2.1 Solo

- 2.1.1 [backlog] [P3] `/dto practice 100`: the bar is full and the Roll button says "Roll 1-100". Nothing rolls until you click.
- 2.1.2 [backlog] [P3] Click Roll: a new bar appears under the last one, as wide as it, while the number spins and slows, ticking. Then the bar shrinks to the roll, with a blue flash and "You survive". Earlier bars stay, so you see every roll.
- 2.1.3 [backlog] [P3] Roll down to 1: a red flash and "DOWN TO ONE" with the number of rolls.
- 2.1.4 [backlog] [P3] Below 20 the spin lasts longer. Near 1 the bar turns amber, then red, and the number turns red.
- 2.1.5 [backlog] [P3] The keybinding (Key Bindings → AddOns → Down to One → Roll my turn) and `/dto roll` each roll once.
- 2.1.6 [backlog] [P4] `/dto flash red`, `blue`, `green` and `won` preview each flash; `won` shows the big pulsing YOU WON 25g.
- 2.1.7 [backlog] [P4] Settings: turning off Screen flashes stops the wash but keeps the banner. Turning on Fast mode (Advanced) reveals at once.
- 2.1.8 [backlog] [P3] Right-click your own portrait: "Practice deathroll" is in the menu, plus "Start group deathroll" in a group.
- 2.1.9 [backlog] [P3] Auto-roll (Advanced): `/dto practice 100` then roll once. Each next turn rolls by itself after the reveal and stops at 1. With it off again, nothing rolls without your click.
- 2.1.10 [backlog] [P3] On bars at 4 or below and on the final bar, the number (and **1 OUT**) sits after the name, not on top of it.

### 2.2 Duel (needs a second player)

- 2.2.1 [backlog] [P3] Right-click their portrait → Deathroll duel: they get a whisper, and the window says "Waiting for <name> to roll 1000".
- 2.2.2 [backlog] [P3] Opponent without the addon: their `/roll 1000` starts the duel and it becomes your turn.
- 2.2.3 [backlog] [P3] Opponent with the addon: they see the challenge with "Roll 1-1000 to accept" and Decline. Decline cancels it on your side.
- 2.2.4 [backlog] [P3] Win: a green flash and the big YOU WON <stake>. Lose: a red flash and YOU LOST.
- 2.2.5 [backlog] [P3] With a stake, the loser's window shows "Open trade with <name>", then "Put <stake> in trade". The loser presses Trade, and both ledgers clear (`/dto ledger`).

### 2.3 Group (needs a party)

- 2.3.1 [backlog] [P3] Start group deathroll: party chat shows the invite. Typing `1` joins, `-1` leaves, and addon users get a Join button.
- 2.3.2 [backlog] [P3] Start: the rolling order is announced, and each player's window follows their turn.
- 2.3.3 [backlog] [P3] First to 1 loses: a red flash when someone rolls a 1, then green. Winners see YOU WON <stake>, and the loser sees whom to pay.
- 2.3.4 [backlog] [P3] Elimination: a red flash on each elimination, then the number resets. In the final two, it flashes like a duel (blue when you survive, red when you lose, green when you win).
- 2.3.5 [backlog] [P3] Elimination with a stake: the host sees "owes" or "paid" per player. Start waits until everyone has paid (`/dto start anyway` overrides). The host then pays the pot to the winner.

### 2.4 Ledger view (needs an entry: lose or win a game with a stake)

- 2.4.1 [backlog] [P3] Way 1: the window's **Ledger** button (with no game running) opens the ledger list, and clicking it again closes it. Each entry shows the full name, then "owes you" in green or "you owe" in red.
- 2.4.2 [backlog] [P3] Way 2: right-click your own portrait → **Deathroll ledger** opens the same list.
- 2.4.3 [backlog] [P3] Way 3: `/dto ledger` prints the entries in chat, and `/dto forgive <name>` clears one. A full name with surname works too.
- 2.4.4 [backlog] [P3] Forgive asks first: one click turns the button into "Sure?", and a second click within 4 seconds clears the entry. Without that second click, the button goes back to "Forgive" and nothing is cleared.

### 2.2.23 Life rolls, pulsing, countdown and wager (#23)

- 2.2.23.1 [backlog] [P3] `/dto practice 50 life`: the ladder runs blue to green, the window pulses green near 1, and rolling a 1 shows a green **1 WIN** bar and YOU WON.
- 2.2.23.2 [backlog] [P3] `/dto practice 1000`: below about 60 the window starts to pulse red, faster and brighter as it nears 1.
- 2.2.23.3 [backlog] [P3] Countdown: in a duel or group game, a 20-second countdown shows beside the number. It turns red and ticks in the last 5 seconds, and at zero the player whose turn it is gets YOUR ROLL!. Nothing rolls by itself. `/dto timer off` hides it.
- 2.2.23.4 [backlog] [P3] Wager prompt: Group deathroll (or right-click a player → Deathroll duel) asks for the game, the starting number and the wager per person. A bad wager is refused, and Cancel starts nothing.
- 2.2.23.5 [backlog] [P3] The wager shows big and gold at the window's top right, with the pot or what the winner takes. The party invite and the duel whisper start with "WAGER … per person".
- 2.2.23.6 [backlog] [P3] Life roll duel and group game with a second player: the 1 wins, the others get YOU LOST, and the ledger records what they owe.

### 2.2.26 Paying a wager (#26)

- 2.2.26.1 [backlog] [P3] Lose a staked game, then click **Open trade with …**. When the trade opens, chat says what to type. Click the gold box and type it: the button reads "… is in: press Trade". No Lua error appears (`/console scriptErrors 1`).

### 2.2.27 Final countdown (#27)

- 2.2.27.1 [backlog] [P3] `/dto practice 30` and roll down: from 10 or less, each roll counts 3 · 2 · 1 (the number grows each beat, with sounds), then reveals. Each 3, 2 and 1 also pops up huge in the middle of the screen, like a pull timer.
- 2.2.27.2 [backlog] [P4] In a life roll, the countdown is green.
- 2.2.27.3 [backlog] [P3] In a party, a player watching a game they are not in sees the 3 · 2 · 1 in the window only, with no pull timer in the middle of the screen.

### 2.2.34 Demo tour and What's new (#34)

- 2.2.34.1 [backlog] [P3] Run the whole tour (`/dto demo`, then **Next** to the end): every step shows its screen with made-up names and a DEMO marker, and nothing rolls in chat, nobody gets a whisper and no trade opens, even when you click Roll, Start or Open trade.
- 2.2.34.2 [backlog] [P3] After the upgrade, a few seconds after login: the What's new popup lists the new highlights. **Take the tour** starts the tour; after `/reload` it doesn't show again. `/dto whatsnew` shows it.
- 2.2.34.3 [backlog] [P3] `/dto demo off` in the middle of a step: your own ledger (`/dto ledger`) and settings are as before, and the window shows no demo game.

### 2.2.31 Challenge cancel and timeout (#31)

- 2.2.31.1 [backlog] [P3] Challenge your target (`/dto duel`): the window shows a **Cancel** button and a 1:00 countdown. Click Cancel: the game shows "Challenge cancelled" and they get a whisper.
- 2.2.31.2 [backlog] [P3] Challenge a party member with the addon and let it sit: both windows count down from 1:00, and at zero both prompts go away.
- 2.2.31.3 [backlog] [P3] Challenge a party member with the addon, then Cancel: their Roll-to-accept prompt disappears and chat says you withdrew it.
- 2.2.31.4 [backlog] [P3] With a party member on this version: challenge them, they click Roll to accept, then you Cancel. Their game shows "… cancelled the duel". Challenge them again: the new challenge shows up for them, with no "declined".

### 2.2.36 Player list keeps the suspense (#36)

- 2.2.36.1 [backlog] [P3] `/dto demo won`: during the 3 · 2 · 1, the list under the ladder still shows Demo Aldren at 23, not "1 (out)". The knockout shows once the 1 is revealed.

### 2.2.40 Challenges while busy (#40)

- 2.2.40.1 [beta] [P1] In a game with one party member, have another (with the addon) challenge you: the challenge shows over your game, and chat says accepting leaves it. **Decline** brings your game back.
- 2.2.40.2 [release] [P2] Do it again and click **Leave game, roll …**: the new duel starts, and the player you left sees "… left the game".

### 2.2.41 End a stuck game (#41)

- 2.2.41.1 [beta] [P1] In a duel or group game with a party member, have them log out (or leave the group) on their turn: within a few seconds the window says "… went offline" (or "left the group") and shows **End game**. Click it: the game ends, nobody owes anything (`/dto ledger`), and no Lua error.
- 2.2.41.2 [release] [P2] With the turn timer on (20 s), let a party member not roll: when the time is up the window says "… hasn't rolled" and offers **End game**. If they roll, it goes away.
- 2.2.41.3 [release] [P2] A party member who comes back online before you click End game: the game carries on.
