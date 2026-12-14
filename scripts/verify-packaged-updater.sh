#!/bin/bash
# Inspect the actual DMG and run its own configuration probe before publication.
set -euo pipefail
dmg="$1"
expected_version="$2"
root=$(mktemp -d)
mount="$root/mount"
mkdir "$mount"
cleanup() {
    hdiutil detach "$mount" >/dev/null 2>&1 || true
    rm -rf "$root"
}
trap cleanup EXIT
hdiutil attach -readonly -nobrowse -mountpoint "$mount" "$dmg" >/dev/null
app="$mount/Orbit Sleek.app"
python3 - "$app/Contents/Info.plist" "$expected_version" <<'PY'
import os, plistlib, sys
with open(sys.argv[1], "rb") as stream:
    p = plistlib.load(stream)
assert p["CFBundleIdentifier"] == "com.gabriel2069.orbit.sleek"
assert p["CFBundleVersion"] == sys.argv[2] == p["CFBundleShortVersionString"]
assert p["SUFeedURL"] == os.environ["SPARKLE_FEED_URL"]
assert p["SUPublicEDKey"] == os.environ["SPARKLE_PUBLIC_ED_KEY"]
assert p["SURequireSignedFeed"] is True
assert p["SUVerifyUpdateBeforeExtraction"] is True
assert p["SUSignedFeedFailureExpirationInterval"] == 0
assert p["SUAutomaticallyUpdate"] is True
print("Mounted release contains correct identity, version and verified update policy.")
PY
ditto "$app" "$root/Orbit Sleek.app"
codesign --verify --deep --strict "$root/Orbit Sleek.app"
"$root/Orbit Sleek.app/Contents/MacOS/MacClean" --verify-signed-updater
