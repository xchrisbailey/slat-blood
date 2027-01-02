#!/usr/bin/env bash
set -euo pipefail

version="${1:?expected a Slat Blood version}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
app="target/release/Slat Blood.app"
engine="$app/Contents/Resources/Slat Engine Blood.app"
[[ "$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")" == "$version" ]]
[[ "$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")" == dev.slat.browser.blood ]]
[[ "$(plutil -extract CFBundleIdentifier raw "$engine/Contents/Info.plist")" == dev.slat.engine.blood ]]
for bundle in "$app" "$engine"; do
  codesign --verify --deep --strict "$bundle"
  signature=$(codesign -dvv "$bundle" 2>&1)
  grep -q '^TeamIdentifier=5U2B7W5F39$' <<< "$signature"
  grep -q '^Authority=Developer ID Application:' <<< "$signature"
  grep -q 'flags=.*(runtime)' <<< "$signature"
done

mkdir -p target/update
name="Slat-Blood-$version-arm64.zip"
base=https://github.com/xchrisbailey/slat-blood/releases
ditto -c -k --keepParent "$app" "target/update/$name"
public_key=$(awk -F'"' '/^pub const UPDATE_PUBLIC_KEY:/ {print $2}' pkg/slat_app/src/updater.blood)
target/sign-update sign --version "$version" --min-macos 15.0 \
  --file "target/update/$name" --url "$base/download/v$version/$name" \
  --notes-url "$base/tag/v$version" --key-env BSPARKLE_PRIVATE_KEY \
  --out target/update/update.json
target/sign-update verify --manifest target/update/update.json --pubkey "$public_key"
