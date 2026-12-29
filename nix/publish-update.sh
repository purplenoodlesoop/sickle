# Signs the APK that `android-release` made and the Mac app that `macos-release` made as updates of
# Sickle, and puts them with their signed documents into the release of their version, which becomes the
# newest one. The site takes the files from there, and so does every Sickle, which hears of them from the
# push service that is told last. It may be run again at any time, also after it broke off: what is there
# already is left alone.
#
#   publish-update            on GitHub
#   publish-update <folder>   into a folder, to see what would be there
#
# MOLT_KEYS names the folder with the keys, which stays on this Mac.
set -euo pipefail

app=app.sickle
apk=dist/sickle-android.apk
mac=dist/sickle-macos.zip
keys=${MOLT_KEYS:-$HOME/.config/molt/keys}

fail() {
  printf 'publish-update: %s\n' "$1" >&2
  exit 1
}

folder=
[ $# = 0 ] || folder=$(cd "$OLDPWD" && cd "$1" && pwd)
[ -e "$apk" ] || fail "there is no $apk: nix run .#android-release makes it"
[ -e "$mac" ] || fail "there is no $mac: nix run .#macos-release makes it"
[ "$(molt pin "$keys")" = "$SICKLE_UPDATE_KEY" ] ||
  fail "$keys holds other keys than the ones that Sickle pins, and no copy would take what they sign"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/out" "$work/before"
cp "$apk" "$mac" "$work/out/"

badging=$(aapt2 dump badging "$apk")
of() { sed -n "1s/.* $1='\([^']*\)'.*/\1/p" <<<"$badging"; }
version=$(of versionName)
build=$(of versionCode)
[ "$(of name)" = "$app" ] || fail "$apk is $(of name)"
grep -Fq "\"$SICKLE_UPDATE_KEY\"" <<<"$(aapt2 dump xmltree --file AndroidManifest.xml "$apk")" ||
  fail "$apk does not pin the key, and would never take another update"
grep -Fq "$SICKLE_SIGNER" <<<"$(apksigner verify --print-certs "$apk")" ||
  fail "$apk is not signed with the key of the releases, and no phone would take it"

/usr/bin/ditto -x -k "$mac" "$work/unpacked"
bundle=$work/unpacked/Sickle.app
info() { /usr/bin/plutil -extract "$1" raw "$bundle/Contents/Info.plist"; }
/usr/bin/codesign --verify --deep --strict "$bundle"
/usr/bin/xcrun stapler validate -q "$bundle" || fail "Apple has not notarized the app in $mac: nix run .#macos-release"
[ "$(info CFBundleIdentifier)" = "$app" ] || fail "the app in $mac is $(info CFBundleIdentifier)"
[ "$(info MoltKey)" = "$SICKLE_UPDATE_KEY" ] ||
  fail "the app in $mac does not pin the key, and would never take another update"
if [ "$(info CFBundleShortVersionString) $(info CFBundleVersion)" != "$version $build" ]; then
  fail "the Mac app is $(info CFBundleShortVersionString) ($(info CFBundleVersion)) and the APK $version ($build): make both from one commit"
fi

molt sign "$keys" "$app" android "$build" "$version" "$work/out/$(basename "$apk")" >/dev/null
molt sign "$keys" "$app" macos "$build" "$version" "$work/out/$(basename "$mac")" >/dev/null

if [ -n "$folder" ]; then
  cp "$work"/out/* "$folder/"
  printf 'build %s (%s) is in %s\n' "$build" "$version" "$folder"
  exit
fi

# What the newest release has under a name, once GitHub shows it to everybody.
newest() { curl --silent --fail --location --max-time 60 --output "$2" "$SICKLE_RELEASES/$1"; }

# announce SYSTEM DOCUMENT: tells every open Sickle of it, once it can be had. Again does no harm.
announce() {
  local tries=0
  until newest "update-$1.txt" "$work/shown" && cmp --quiet "$work/shown" "$2"; do
    tries=$((tries + 1))
    [ "$tries" -lt 30 ] || fail "$1: GitHub does not show the new release as the newest one"
    sleep 2
  done
  molt publish "$2" "$SICKLE_SERVICE"
  printf '%s: build %s (%s) is out\n' "$1" "$build" "$version"
}

tag=v$version
if ! gh release view "$tag" >/dev/null 2>&1; then
  commit=$(git log --all --format='%H %ct' | sed -n "s/ $build\$//p" | head -n 1)
  [ -n "$commit" ] || fail "no commit here has the time $build"
  # The release is seen by nobody until all of its files are there.
  gh release create "$tag" "$work"/out/* --target "$commit" --title "Sickle $version" --latest \
    --notes "For a Mac with Apple silicon and macOS 26 or later, and for Android 10 or later. Sickle updates itself from here."
  announce android "$work/out/update-android.txt"
  announce macos "$work/out/update-macos.txt"
  exit
fi

# publish SYSTEM FILE: the file comes before the document that names it.
publish() {
  local before=0
  if gh release download "$tag" --pattern "update-$1.txt" --dir "$work/before" --clobber 2>/dev/null; then
    before=$(sed -n 's/^build //p' "$work/before/update-$1.txt")
  fi
  [ "$before" -le "$build" ] || fail "$1: build $before is out, and this one is only $build"
  if [ "$before" = "$build" ]; then
    # No two signatures are the same, so the service gets the document that is out.
    announce "$1" "$work/before/update-$1.txt"
    return
  fi
  gh release upload "$tag" "$work/out/$2" --clobber
  gh release upload "$tag" "$work/out/update-$1.txt" --clobber
  announce "$1" "$work/out/update-$1.txt"
}
publish android "$(basename "$apk")"
publish macos "$(basename "$mac")"
