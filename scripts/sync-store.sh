#!/usr/bin/env bash
# Copies this repository into the raycast/extensions copy of the extension, minus the
# files the Store does not want (dev docs, license, smoke test), and regenerates its lockfile.
#
#   scripts/sync-store.sh ~/code/fclairamb/raycast-extensions-tmp/extensions/solidping
set -euo pipefail

dest=${1:?usage: scripts/sync-store.sh <path to extensions/solidping>}
src=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$dest"

cd "$src"
git ls-files -z \
  | grep -zvE '^(LICENSE|CONTRIBUTING\.md|scripts/)' \
  | rsync -a --from0 --files-from=- ./ "$dest/"

# Remove files that no longer exist here (keep node_modules if any).
(cd "$dest" && find . -type f -not -path './node_modules/*' -print0) | while IFS= read -r -d '' f; do
  f=${f#./}
  git ls-files --error-unmatch -- "$f" >/dev/null 2>&1 || rm -f "$dest/$f"
done
find "$dest" -type d -empty -not -path '*/node_modules/*' -delete

node - "$dest" <<'JS'
const fs = require("fs");
const path = require("path");
const dest = process.argv[2];
const pkgPath = path.join(dest, "package.json");
const pkg = JSON.parse(fs.readFileSync(pkgPath, "utf8"));
delete pkg.scripts["test:api"];
delete pkg.devDependencies.tsx;
fs.writeFileSync(pkgPath, JSON.stringify(pkg, null, 2) + "\n");
const tsPath = path.join(dest, "tsconfig.json");
const ts = JSON.parse(fs.readFileSync(tsPath, "utf8"));
ts.include = ts.include.filter((p) => !p.startsWith("scripts/"));
fs.writeFileSync(tsPath, JSON.stringify(ts, null, 2) + "\n");
JS

(cd "$dest" && npm install --package-lock-only --ignore-scripts --no-audit --no-fund >/dev/null)
echo "synced to $dest"
