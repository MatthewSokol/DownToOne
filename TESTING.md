# Next-release checklist

Every row has an outline id so you can point at it ("2.3.2 failed"). A problem you note on a row is a failed test: it blocks the release until it's fixed and re-tested.

## 1 Standing rows (every release)

- 1.1 Clean install: the addon loads with no Lua errors (`/console scriptErrors 1`), and `/dto` opens the window.
- 1.2 `/dto settings` and `/dto options` both open the settings page.
- 1.3 Chat logging: `/dto log` shows the level (basic on a dev build), `/dto log off` silences routine lines.
- 1.4 Bare command and help (sm-help): `/dto` toggles the window. `/dto help` and `/dto ?` list every command, one line each. `/dto frobnicate` prints only "Unknown command 'frobnicate': /dto help lists them."

## 2 Unit: first playable version (PRs #1–#6)

### 2.1 Solo

- 2.1.1 `/dto practice 100`: the bar is full and the Roll button says "Roll 1-100". Nothing rolls until you click.
- 2.1.2 Click Roll: a new bar appears under the last one, as wide as it, while the number spins and slows, ticking. Then the bar shrinks to the roll, with a blue flash and "You survive". Earlier bars stay, so you see every roll.
- 2.1.3 Roll down to 1: a red flash and "DOWN TO ONE" with the number of rolls.
- 2.1.4 Below 20 the spin lasts longer. Near 1 the bar turns amber, then red, and the number turns red.
- 2.1.5 The keybinding (Key Bindings → AddOns → Down to One → Roll my turn) and `/dto roll` each roll once.
- 2.1.6 `/dto flash red`, `blue`, `green` and `won` preview each flash; `won` shows the big pulsing YOU WON 25g.
- 2.1.7 Settings: turning off Screen flashes stops the wash but keeps the banner. Turning on Fast mode (Advanced) reveals at once.
- 2.1.8 Right-click your own portrait: "Practice deathroll" is in the menu, plus "Start group deathroll" in a group.
- 2.1.9 Auto-roll (Advanced): `/dto practice 100` then roll once. Each next turn rolls by itself after the reveal and stops at 1. With it off again, nothing rolls without your click.

### 2.2 Duel (needs a second player)

- 2.2.1 Right-click their portrait → Deathroll duel: they get a whisper, and the window says "Waiting for <name> to roll 1000".
- 2.2.2 Opponent without the addon: their `/roll 1000` starts the duel and it becomes your turn.
- 2.2.3 Opponent with the addon: they see the challenge with "Roll 1-1000 to accept" and Decline. Decline cancels it on your side.
- 2.2.4 Win: a green flash and the big YOU WON <stake>. Lose: a red flash and YOU LOST.
- 2.2.5 With a stake, the loser's window shows "Open trade with <name>", then "Put <stake> in trade". The loser presses Trade, and both ledgers clear (`/dto ledger`).

### 2.3 Group (needs a party)

- 2.3.1 Start group deathroll: party chat shows the invite. Typing `1` joins, `-1` leaves, and addon users get a Join button.
- 2.3.2 Start: the rolling order is announced, and each player's window follows their turn.
- 2.3.3 First to 1 loses: a red flash when someone rolls a 1, then green. Winners see YOU WON <stake>, and the loser sees whom to pay.
- 2.3.4 Elimination: a red flash on each elimination, then the number resets. In the final two, it flashes like a duel (blue when you survive, red when you lose, green when you win).
- 2.3.5 Elimination with a stake: the host sees "owes" or "paid" per player. Start waits until everyone has paid (`/dto start anyway` overrides). The host then pays the pot to the winner.

### 2.4 Ledger view (needs an entry: lose or win a game with a stake)

- 2.4.1 Way 1: the window's **Ledger** button (with no game running) opens the ledger list, and clicking it again closes it. Each entry shows the full name, then "owes you" in green or "you owe" in red.
- 2.4.2 Way 2: right-click your own portrait → **Deathroll ledger** opens the same list.
- 2.4.3 Way 3: `/dto ledger` prints the entries in chat, and `/dto forgive <name>` clears one. A full name with surname works too.
- 2.4.4 Forgive asks first: one click turns the button into "Sure?", and a second click within 4 seconds clears the entry. Without that second click, the button goes back to "Forgive" and nothing is cleared.
