#!/usr/bin/env bash
# Builds the app, installs it on a simulator and runs the UI tests in .github/ui-tests against it.
set -euo pipefail
mkdir -p screenshots

xcodebuild -project PictureinPictureApp.xcodeproj -scheme PictureinPictureApp -configuration Debug -sdk iphonesimulator \
  -destination "generic/platform=iOS Simulator" ARCHS=arm64 CODE_SIGNING_ALLOWED=NO SYMROOT="$PWD/build" -quiet build

# The newest iPad, because the iPhone simulator has no Picture in Picture.
DEVICE="$(xcrun simctl list devices available -j | python3 -c '
import json, sys
found = [d for r, l in json.load(sys.stdin)["devices"].items() if "iOS" in r for d in l
         if d["name"].startswith("iPad")]
print(found[-1]["udid"] if found else "")')"
if [ -z "$DEVICE" ]; then
  RUNTIME="$(xcrun simctl list runtimes available -j | python3 -c '
import json, sys
print([r["identifier"] for r in json.load(sys.stdin)["runtimes"] if r["platform"] == "iOS"][-1])')"
  TYPE="$(xcrun simctl list devicetypes -j | python3 -c '
import json, sys
names = {t["name"]: t["identifier"] for t in json.load(sys.stdin)["devicetypes"]}
print(next(names[n] for n in names if n.startswith("iPad")))')"
  DEVICE="$(xcrun simctl create "CI iPad" "$TYPE" "$RUNTIME")"
fi
xcrun simctl boot "$DEVICE" || true
xcrun simctl bootstatus "$DEVICE" -b > /dev/null
xcrun simctl status_bar "$DEVICE" override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3
xcrun simctl install "$DEVICE" build/Debug-iphonesimulator/*.app

command -v xcodegen > /dev/null || brew install --quiet xcodegen
(cd .github/ui-tests && xcodegen generate --quiet)
TEST_RUNNER_SCREENSHOTS="$PWD/screenshots" xcodebuild test \
  -project .github/ui-tests/UITests.xcodeproj -scheme UITests -destination "id=$DEVICE" \
  -derivedDataPath build/ui-tests CODE_SIGNING_ALLOWED=NO -quiet
