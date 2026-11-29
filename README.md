# Down to One

Graphical deathrolls for WoW Forever. Duel the player you have targeted, or roll with your whole party or raid. Every roll adds a bar to a ladder, each one shorter than the last, so you watch the whole fall to 1. Everyone clicks their own roll, the reveal builds suspense, and the screen flashes on every turn. A big **YOU WON** banner shows what you took home.

## How deathroll works

Each player rolls `/roll N`, where N is the previous roll. Whoever rolls a **1** loses.

- **Duel:** two players. The one who rolls the 1 pays the stake to the other.
- **Group, first to 1 loses:** everyone takes turns on one shrinking number. The first player to roll a 1 pays the stake to every other player.
- **Group, elimination:** a player who rolls a 1 is out, and the number resets for the players still in. The last player standing wins the pot. With a stake, everyone buys in to the host before the first roll.

When you're one of the last two in a group game, it plays like a duel for you.

## Starting a game

| Game | Ways to start it |
|---|---|
| Group deathroll | Right-click your own portrait → **Start group deathroll** · `/dto group` · the **Start** button in the window |
| Duel | Right-click a player's portrait → **Deathroll duel** · `/dto duel` with them targeted · the **Duel target** button in the window |
| Roll on your turn | The **Roll** button · the keybinding (Key Bindings → Down to One) · `/dto roll` |

Players without the addon can still play: they roll with the normal `/roll`, and the addon reads the server's roll lines, which can't be faked.

### Advanced settings

- **Fast mode** reveals rolls at once, with no suspense spin.
- **Auto-roll** rolls your turn by itself a moment after the last roll is revealed. It's off by default. Accepting a challenge, joining a lobby and paying always take your click.

## Screen flashes

| Flash | When |
|---|---|
| Red | A player is eliminated in a group, or you lose a duel |
| Blue | You survive your roll |
| Green | You win, or someone wins a group game |

## Stakes and payouts

Set a stake in the settings (for example `5g`). When a game ends, the window shows who you owe:

1. Click **Open trade with <name>**. Stand close: the trade opens with them.
2. Click **Put 5g in trade**, or use the button under the trade window.
3. Press **Trade** yourself. The addon never accepts a trade for you.

In an elimination game with a stake, everyone pays the buy-in to the host before the first roll. The host sees who has paid. Guests get a **Pay buy-in** button. When the game ends, the host pays the pot to the winner the same way.

Anything unpaid stays in the ledger: `/dto ledger` shows it, `/dto pay` picks it up again, `/dto forgive <name>` clears it.

## Commands

- `/dto` opens the window, `/dto settings` (or `options`) opens the settings.
- `/dto group`, `/dto duel [name]`, `/dto practice [start]`, `/dto roll`, `/dto cancel`
- `/dto pay`, `/dto ledger`, `/dto forgive <name>`, `/dto start anyway` (start an elimination lobby before every buy-in arrives)
- `/dto flash red|blue|green|won` previews the flashes.
- `/dto log off|basic|verbose` sets how much the addon logs to chat.

## License

MIT
