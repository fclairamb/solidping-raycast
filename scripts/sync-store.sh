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
files=$(git ls-files | grep -vE '^(LICENSE|CONTRIBUTING\.md|scripts/)')
printf '%s\n' "$files" | rsync -a --files-from=- ./ "$dest/"

# Remove what is not part of the Store copy (deleted here, or excluded above); keep node_modules.
(cd "$dest" && find . -type f -not -path './node_modules/*' -not -name package-lock.json) | sed 's#^\./##' \
  | while IFS= read -r f; do
    grep -qxF -- "$f" <<<"$files" || rm -f "$dest/$f"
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
