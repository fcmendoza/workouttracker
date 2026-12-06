#!/bin/sh
# Regenerates WorkoutTracker/Resources/SeedWorkouts.json by running the
# prototype's own seed() (from design/Workout Tracker.dc.html) in JavaScriptCore.
# Run from the repo root: sh scripts/make-seed.sh
set -e
html="design/Workout Tracker.dc.html"
tmp=$(mktemp -t seed).js
# The prototype's constants, LOG and seed() sit between `const KEY` and `class Component`.
sed -n '/^const KEY = /,/^class Component/p' "$html" | sed '$d' > "$tmp"
cat >> "$tmp" <<'JS'
const out = { version: 1, days: seed().map(d => ({ date: d.date, note: d.note, entries: d.entries.map(e => ({ id: e.id, exercise: e.ex, sets: e.sets })) })) };
JSON.stringify(out, null, 1);
JS
osascript -l JavaScript "$tmp" > WorkoutTracker/Resources/SeedWorkouts.json
rm "$tmp"
echo "Wrote WorkoutTracker/Resources/SeedWorkouts.json"
