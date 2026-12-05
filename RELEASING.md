# Releasing Down to One

Versions are plain `X.Y.Z`. Betas before the first full release are `0.x`; the first full release is always `1.0.0`.

## Beta, then promote

Every candidate ships as a **Beta** (`CF_RELEASE_TYPE` stays `beta`). Claude pushes its tag once you've played its [beta] rows in [TESTING.md](TESTING.md) in game, with no Lua errors from the addon and no blocking bug in core functionality, the upgrade or the new functionality. That's your standing OK. Untested builds stay local: no Alpha uploads (0.0.1 stays as it is). A Beta reaches only players who opt in (CurseForge app or WowUp: the addon's release type or channel set to Beta).

After each upload, the Release workflow makes a GitHub prerelease for the tag. It holds the zip and a `CurseForge file: <id>` line, because CurseForge's API can't list a project's files.

**Promoting** that Beta to Release needs at least 3 days of your play on it, no errors, every [release] row ticked, no open problem, and your go-ahead. It keeps the same file and version:

```
gh workflow run promote.yml -f version=x.y.z -f dry_run=false
```

`.github/workflows/promote.yml` finds the file id in the GitHub release, switches the CurseForge file to Release (`tools/cf-promote.js`, the upload API's `update-file`), and marks the GitHub release as a full release. Its default dry run only finds the id and checks the token.

**Deadline:** a Beta that isn't promoted, or replaced by a newer Beta, within 7 days of shipping is promoted by Claude without asking, and you're told afterwards. Only a blocker stops it: an open problem, a Lua error from the addon since the Beta shipped, or an unanswered bug report on CurseForge or GitHub. Then Claude asks you instead, naming it. Unticked [release] rows go into the release notes as known issues. The clock starts with the first Beta (0.0.1 was an alpha).

To promote the first Beta to 1.0.0, make `candidate 1.0.0` from the same code, ship it as a Beta, and promote that.

## Steps

1. Merge the unit's PRs to `main` and make the candidate: `pipeline.js candidate <level>`.
2. Pass the [beta] rows in TESTING.md (`pipeline.js prep X.Y.Z` runs the clean-checkout checks).
3. Tag and push: `pipeline.js released X.Y.Z`, then `git push origin vX.Y.Z`. Push lightweight tags only, and by name.
4. The Release workflow (`.github/workflows/release.yml`) tests, builds and checks the zip, uploads it as a Beta, and makes the GitHub prerelease. Its run summary shows the CurseForge file id, and says whether the README (the CurseForge description) or the screenshots changed. The API can't update those, so paste or upload them by hand.

## One-time setup (yours)

On GitHub, under Settings → Secrets and variables → Actions:
- **Secret** `CF_API_KEY`: a CurseForge API token (curseforge.com → Account → API Tokens). Claude never handles it.
- **Variables** `CF_GAME_VERSION=1.60.1` (WoW Forever) and `CF_RELEASE_TYPE=beta`. The project id (1840850) comes from the TOC's `X-Curse-Project-ID`.

On CurseForge, keep the project's GitHub packaging webhook off, so this workflow is the only uploader.
