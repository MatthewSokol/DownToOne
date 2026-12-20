# Down to One

Players see it as **Down to One** (`/dto`, `/downtoone`). Internal names: folder `DownToOne`, global `DownToOne` (the addon namespace), saved variables `DownToOneDB`, slash key `DOWNTOONE`, addon message prefix `DownToOne`.

WoW **Forever** addon (interface 16001, modern APIs: `Menu.ModifyMenu`, `C_ChatInfo`, Settings). The addon lives in `DownToOne/`; `README.md` documents its features.

Pipeline: `.devroutine/pipeline.json`, run with the dev-routine skill (`pipeline.js loop` after every edit). The wow-mod-dev skill covers the rest of the routine (check, install, verify, branch and PR, no merge until tested in game, "How to test"); wow-mod-debug covers bugs.

## Repo specifics

- **Tests:** `node tools/harness.js tools/*.lua` runs the smoke scripts in a Lua VM (fengari) against `tools/wowstub.lua`. Setup once: `npm ci --prefix tools`.
- **Install:** the wow-mod-dev `install.js` (the pipeline's tryout stage) copies to `_forever_\Interface\AddOns\DownToOne` and fills `@project-version@`.
- **Icon:** `docs/icon-source.webp` is the original; `DownToOne/Icon.tga` is a 128x128 32-bit TGA made from it.

## Demo

`/dto demo` (`Demo.lua`, `DemoPanel.lua`) ships: a tour in the real frames, made-up players (`DemoAldren` and co., shown as "Demo Aldren"; the player shows as "You"), rolls fed to the engine through `RAW_ROLL`. `ns.db` is an in-memory copy while `ns.demo` is set, and `ns.DemoBlocks()` refuses every real action (rolling, trades, lobbies, duels, practice); `Send`/`Say` in Lobby.lua send nothing. `DemoShots.lua` (`/dto demo shots`, hides the DEMO marker and tour panel) is dev-only: TOC `#@do-not-package@` block, left out by `package.ps1`, and `verify-zip.ps1` fails on it.

| Step | Shows | Screenshot |
|---|---|---|
| `duel` | 10g duel, my turn at 64, wager and turn countdown | the window mid-duel |
| `won` | final countdown 3 · 2 · 1, then YOU WON 25g | `docs/screenshots/won.png` |
| `group` | elimination, 4 players, one out, 20g pot | `docs/screenshots/ladder.png` |
| `life` | life roll near 1, green pulse | life roll |
| `wager` | the wager prompt for a duel | wager prompt |
| `owe` | after a loss: You owe … / Open trade | paying up |
| `ledger` | Ledger window, debts both ways, Forgive buttons | ledger |
| `history` | History window: session, week, month, all time, latest games | history |

## Rules for this addon

- Rolls come only from the server's `CHAT_MSG_SYSTEM` roll lines (`RANDOM_ROLL_RESULT`), never from addon messages, so nobody can fake a roll.
- Every roll, trade and payment is one click by the player (wow-mod-dev ground rule 2). The addon never accepts a trade.
- One exception, which the user asked for and confirmed: **auto-roll** (`autoRoll`, off by default, under Advanced) rolls the player's own turn in a game they already started, joined or accepted. It never accepts a challenge, joins a lobby, opens a trade or moves gold, and it never rolls twice in a turn (`g.sentAt`).
- Chat text and roll lines can be secret values in restricted content: check `issecretvalue` before reading them.
