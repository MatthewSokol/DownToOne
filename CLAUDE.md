# Down to One

Players see it as **Down to One** (`/dto`, `/downtoone`). Internal names: folder `DownToOne`, global `DownToOne` (the addon namespace), saved variables `DownToOneDB`, slash key `DOWNTOONE`, addon message prefix `DownToOne`.

WoW **Forever** addon (interface 16001, modern APIs: `Menu.ModifyMenu`, `C_ChatInfo`, Settings). The addon lives in `DownToOne/`; `README.md` documents its features.

Pipeline: `.devroutine/pipeline.json`, run with the dev-routine skill (`pipeline.js loop` after every edit). The wow-mod-dev skill covers the rest of the routine (check, install, verify, branch and PR, no merge until tested in game, "How to test"); wow-mod-debug covers bugs.

## Repo specifics

- **Tests:** `node tools/harness.js tools/*.lua` runs the smoke scripts in a Lua VM (fengari) against `tools/wowstub.lua`. Setup once: `npm ci --prefix tools`.
- **Install:** the wow-mod-dev `install.js` (the pipeline's tryout stage) copies to `_forever_\Interface\AddOns\DownToOne` and fills `@project-version@`.
- **Icon:** `docs/icon-source.webp` is the original; `DownToOne/Icon.tga` is a 128x128 32-bit TGA made from it.

## Rules for this addon

- Rolls come only from the server's `CHAT_MSG_SYSTEM` roll lines (`RANDOM_ROLL_RESULT`), never from addon messages, so nobody can fake a roll.
- Every roll, trade and payment is one click by the player (wow-mod-dev ground rule 2). The addon never accepts a trade.
- One exception, which the user asked for and confirmed: **auto-roll** (`autoRoll`, off by default, under Advanced) rolls the player's own turn in a game they already started, joined or accepted. It never accepts a challenge, joins a lobby, opens a trade or moves gold, and it never rolls twice in a turn (`g.sentAt`).
- Chat text and roll lines can be secret values in restricted content: check `issecretvalue` before reading them.
