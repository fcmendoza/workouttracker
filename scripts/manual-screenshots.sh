#!/bin/sh
# Makes the pictures in docs/images for docs/manual.md, from a copy of the
# log on the phone (the app's workouts.json, or an export that wraps it).
#
#   sh scripts/manual-screenshots.sh <workouts.json> [scratch-dir]
#
# Runs the ManualScreenshots UI test on the iPhone Xs Max (iOS 18.6)
# simulator with the status bar at 9:41, then draws the iPhone frame round
# the full screens and saves the close-ups (crop-*) at @2x, without one.
# The log itself stays where it is: only the pictures go in the repo.
set -eu
[ $# -ge 1 ] || { echo "usage: sh scripts/manual-screenshots.sh <workouts.json> [scratch-dir]" >&2; exit 2; }
repo=$(cd "$(dirname "$0")/.." && pwd)
log=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
scratch=${2:-$(mktemp -d)}
images="$repo/docs/images"

udid=$(xcrun simctl list devices | grep -F "iPhone Xs Max (iOS 18.6) (" | grep -oE '[0-9A-F-]{36}' | head -1)
[ -n "$udid" ] || { echo "No iPhone Xs Max (iOS 18.6) simulator" >&2; exit 1; }
xcrun simctl boot "$udid" 2>/dev/null || true
xcrun simctl bootstatus "$udid" >/dev/null
xcrun simctl status_bar "$udid" override --time 9:41 --dataNetwork wifi --wifiMode active --wifiBars 3 \
  --cellularMode active --cellularBars 4 --operatorName "" --batteryState charged --batteryLevel 100
trap 'xcrun simctl status_bar "$udid" clear' EXIT

rm -rf "$scratch/manual.xcresult" "$scratch/attachments" "$scratch/named"
TEST_RUNNER_WORKOUTTRACKER_IMPORT="$log" xcodebuild test -quiet \
  -project "$repo/WorkoutTracker.xcodeproj" -scheme WorkoutTracker \
  -destination "id=$udid" -derivedDataPath "$scratch/dd" \
  -resultBundlePath "$scratch/manual.xcresult" \
  -only-testing:WorkoutTrackerUITests/ManualScreenshots
xcrun xcresulttool export attachments --path "$scratch/manual.xcresult" --output-path "$scratch/attachments" >/dev/null

# The export names files by UUID; manifest.json has the names the test gave.
python3 -I - "$scratch/attachments" "$scratch/named" <<'PY'
import json, os, shutil, sys
src, dst = sys.argv[1], sys.argv[2]
os.makedirs(dst)
for test in json.load(open(os.path.join(src, "manifest.json"))):
    for a in test["attachments"]:
        name = a["suggestedHumanReadableName"].split("_")[0]
        shutil.copy(os.path.join(src, a["exportedFileName"]), os.path.join(dst, name + ".png"))
PY

rm -rf "$images" && mkdir -p "$images"
swift "$repo/scripts/frame-screenshot.swift" "$images" $(ls "$scratch"/named/*.png | grep -v '/crop-') >/dev/null
for f in "$scratch"/named/crop-*.png; do
  w=$(sips -g pixelWidth "$f" | awk '/pixelWidth/ {print $2}')
  sips --resampleWidth $((w * 2 / 3)) "$f" --out "$images/$(basename "$f")" >/dev/null
done
ls "$images"
