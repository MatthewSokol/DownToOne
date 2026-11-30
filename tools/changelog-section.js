// Prints one version's section of CHANGELOG.md (its lines under "## [X.Y.Z]"), for the CurseForge upload.
//   node tools/changelog-section.js 0.0.2 > dist/DownToOne-0.0.2-changelog.md
const fs = require("fs"), path = require("path");
const version = process.argv[2];
if (!version) { console.error("usage: node tools/changelog-section.js <X.Y.Z>"); process.exit(2); }
const lines = fs.readFileSync(path.join(__dirname, "..", "CHANGELOG.md"), "utf8").split(/\r?\n/);
const start = lines.findIndex((l) => l.startsWith(`## [${version}]`));
if (start < 0) { console.error(`CHANGELOG.md has no ## [${version}] section`); process.exit(1); }
let end = lines.findIndex((l, i) => i > start && l.startsWith("## ["));
if (end < 0) end = lines.length;
const body = lines.slice(start + 1, end).join("\n").trim();
if (!body) { console.error(`## [${version}] is empty`); process.exit(1); }
process.stdout.write(body + "\n");
