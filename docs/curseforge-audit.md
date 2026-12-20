# CurseForge audit

Every change made to this project's CurseForge pages through the browser: the plan, the backup, the approvals, what was done and the review. Append only; entries are kept at least 2 weeks (wow-mod-seo `references/curseforge-ui.md` §5).

## 2026-12-19: gallery, description and listing settings (plan section 6)

- **Plan:** CurseForge update plan page, section 6 (project 1840850):
  - 6.1.1 delete gallery image `ladder-png.png`
  - 6.1.2 delete gallery image `won-png.png`
  - 6.2.1 upload `01 - ladder.png`: title "Group game", caption "A group game: every roll adds a shorter bar, and a 1 knocks a player out.", featured
  - 6.2.2 upload `02 - won.png`: title "You won", caption "The winner's screen: YOU WON with the gold."
  - 6.2.3 upload `03 - countdown.gif`: title "Final countdown", caption "The final countdown: 3 · 2 · 1 in the middle of the screen, then the green flash and YOU WON."
  - 6.2.4 upload `04 - duel.png`: title "Duel", caption "A 10g duel: your turn, with the turn countdown."
  - 6.2.5 upload `05 - life.png`: title "Life roll", caption "A life roll: the first to roll a 1 wins the pot."
  - 6.2.6 upload `06 - wager.png`: title "Wager prompt", caption "Set the game, the starting number and the wager before you challenge."
  - 6.2.7 upload `07 - owe.png`: title "Paying up", caption "Lost? The window says who you owe and opens the trade."
  - 6.2.8 upload `08 - ledger.png`: title "Ledger", caption "The ledger: who owes whom, with a Forgive button per row."
  - 6.3.1 replace the description with the approved text (9,587 characters; shown as a diff against the live text)
- **Approved:** 11 of 11 rows ticked on the plan page and "Proceed with UI driven update" clicked 2026-12-19 18:52 UTC (ticked content matched each row's hash). Then every row of sections 3-15 was approved in chat: "Ok all are approved, run them all then give me the validation page".
- **Backup:** `docs/curseforge-backup/2026-12-19/`: the live description, gallery (images, titles, captions, featured), relations and general settings as read at 19:30 UTC, before any change.
- **Done (2026-12-19, after the backup above; finished by 20:10 UTC):** signed in and on project 1840850 checked first; then:
  - 6.1.1-6.1.2 deleted 2
  - 6.2.1-6.2.8 uploaded 8 (the first attempt sent nothing; the retry uploaded all 8); titles, captions, featured read back twice
  - 6.3.1 description saved; words match after reload
- **Not done:** nothing skipped.
- **Validation:** pending: the validation page, checked in incognito.

## 2026-12-20: GitHub social link and source (plan section 16)

- **Plan:** CurseForge update plan page, section 16 "GitHub links" (project 1840850): General → Social Links → Add Socials → Github: https://github.com/MatthewSokol/DownToOne; Source → Source Code: GitHub, https://github.com/MatthewSokol/DownToOne; Automatic Packaging stays "No automatic packaging". The repo was private; it was made public 2026-12-20 on the user's go-ahead in chat ("Yes, make public"), after a privacy scan of its files, full history, issues, PRs and every committed image (Windows OCR) found no real names, emails, paths or secrets.
- **Approved:** all 15 rows of section 16 ticked and "Proceed with UI driven update" clicked 2026-12-20 17:58 UTC (ticked content matched each row's hash).
- **Backup:** `docs/curseforge-backup/2026-12-20/links.json`: social links and source settings as read at 17:58 UTC, before the change (no social links; source not public).
- **Done (2026-12-20, finished by 18:07 UTC):** sign-in checked first; social link added and General saved ("Changes saved successfully"); source set to GitHub with the repo URL and saved. Read back: social link GitHub (type 13) https://github.com/MatthewSokol/DownToOne; source host GitHub, https://github.com/MatthewSokol/DownToOne, no automatic packaging.
- **Not done:** nothing.
- **Validation:** pending: the validation page, checked in incognito.
