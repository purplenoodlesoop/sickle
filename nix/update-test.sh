# A copy of Sickle, with an identifier, a folder and keys of its own, hears from a push service on this Mac
# of a newer one and updates itself. Not while a download runs, and with its tab there again afterwards: at
# its place in the page, and with its way back. A release that other keys signed changes nothing, though the
# service vouches for it.
#
# The server of the pages tells what the page saw, since nobody may look into the folder of a sandboxed app.
# For a moment there are windows on the screen.
set -euo pipefail

id=app.sickle.updatetest
port=48323
push_port=48325
work=$(mktemp -d /private/tmp/sickle-update.XXXXXX)
app=$work/installed/Sickle.app
maker=$work/maker/Profile.app
files=$work/files
download=sickle-update-test-$$.bin
register=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
server=
push=

running() { pgrep -f "^$app/Contents/MacOS/Sickle" || true; }

# shellcheck source=/dev/null
. "$UPDATE_TEST_ENDING"

finish() {
  trap '' INT TERM HUP
  [ -z "$push" ] || kill "$push" 2>/dev/null || true
  # Deleted while something still opens it again, macOS would say that it cannot be opened.
  end_app "$app" || {
    echo "$work is left, since it is in use" >&2
    exit 1
  }
  [ -z "$server" ] || kill "$server" 2>/dev/null || true
  "$register" -u "$app" 2>/dev/null || true
  "$register" -u "$maker" 2>/dev/null || true
  rm -f "$HOME/Downloads/$download"
  rm -rf "$work"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM HUP

fail() {
  printf 'update-test: %s\n' "$1" >&2
  cat "$work/requests" "$work/push.log" >&2
  exit 1
}

installed() { /usr/bin/plutil -extract CFBundleVersion raw "$app/Contents/Info.plist"; }

# within SECONDS COMMAND...
within() {
  local tries=$(($1 * 5))
  shift
  until "$@"; do
    tries=$((tries - 1))
    [ "$tries" -gt 0 ] || return 1
    sleep 0.2
  done
}

mkdir -p "$work/installed" "$work/releases" "$files" "$work/stage"
touch "$work/requests" "$work/push.log"
SICKLE_UPDATE_KEY=$(molt keys "$work/keys")
others=$(molt keys "$work/others")
export SICKLE_UPDATE_KEY SICKLE_ID=$id SICKLE_UPDATE_EAGERLY=true
export SICKLE_UPDATES=http://127.0.0.1:$push_port/listen/$id SICKLE_RELEASES=http://127.0.0.1:$port
export SICKLE_DERIVED=${XDG_CACHE_HOME:-$HOME/.cache}/sickle/update-test
products=$SICKLE_DERIVED/Build/Products/Release
for build in 1 2 3; do
  SICKLE_BUILD=$build build >"$work/log" 2>&1 || {
    tail -n 60 "$work/log" >&2
    exit 1
  }
  /usr/bin/ditto -c -k --keepParent "$products/Sickle.app" "$work/releases/$build.zip"
done

# The profile that it begins with is made by a program of the same identifier, team and sandbox.
team=$(/usr/bin/codesign -dv "$products/Sickle.app" 2>&1 | sed -n 's/^TeamIdentifier=//p')
[ "$team" != "not set" ] || fail "the copy needs a Developer ID, since without it Sickle has no updates"
mkdir -p "$maker/Contents/MacOS"
/usr/bin/xcrun swiftc -o "$maker/Contents/MacOS/Profile" "$UPDATE_TEST_PROFILE"
/usr/bin/plutil -create xml1 "$maker/Contents/Info.plist"
/usr/bin/plutil -insert CFBundleIdentifier -string "$id" "$maker/Contents/Info.plist"
/usr/bin/plutil -insert CFBundleExecutable -string Profile "$maker/Contents/Info.plist"
/usr/bin/plutil -insert CFBundlePackageType -string APPL "$maker/Contents/Info.plist"
/usr/bin/plutil -insert LSUIElement -bool true "$maker/Contents/Info.plist"
/usr/bin/plutil -create xml1 "$work/sandbox"
/usr/bin/plutil -insert 'com\.apple\.security\.app-sandbox' -bool true "$work/sandbox"
/usr/bin/codesign --force --timestamp=none --entitlements "$work/sandbox" \
  --sign "Developer ID Application" "$maker"
# macOS might open this one or the one that was built last instead of the one that is tested.
rm -rf "$products/Sickle.app"
/usr/bin/open -W -g -n "$maker"
"$register" -u "$maker" 2>/dev/null || true

# serve_push PIN: a service that vouches for what these keys signed, and knows of nothing yet.
serve_push() {
  [ -z "$push" ] || { kill "$push" && wait "$push"; } 2>/dev/null || true
  printf '{"%s":"%s"}' "$id" "$1" >"$work/apps.json"
  rm -rf "$work/kept"
  molt-push --port "$push_port" --apps "$work/apps.json" --folder "$work/kept" 2>>"$work/push.log" &
  push=$!
}

# publish KEYS BUILD
publish() {
  cp "$work/releases/$2.zip" "$work/stage/sickle-macos.zip"
  molt sign "$1" "$id" macos "$2" "0.$2" "$work/stage/sickle-macos.zip" >/dev/null
  cp "$work/stage/sickle-macos.zip" "$files/"
  molt publish "$work/stage/update-macos.txt" "http://127.0.0.1:$push_port"
}

requested() { grep -q -- "$1" "$work/requests"; }
is() { [ "$(installed)" = "$1" ]; }
runs() { [ -n "$(running)" ]; }
reopened() {
  local now
  now=$(running)
  [ -n "$now" ] && [ "$now" != "$first" ]
}

/usr/bin/ditto -x -k "$work/releases/1.zip" "$work/installed"
python3 -I "$UPDATE_TEST_SERVER" "$port" "$files" "$download" 2>"$work/requests" &
server=$!
serve_push "$SICKLE_UPDATE_KEY"

/usr/bin/open -g "$app"
within 30 runs || fail "it does not start"
first=$(running)
sleep 3
/usr/bin/open -g -a "$app" "http://127.0.0.1:$port/one"
within 30 requested "GET /said/first" || fail "the page did not open as a tab"
within 30 requested "download begins" || fail "the download did not begin"

publish "$work/keys" 2
sleep 8
is 1 || fail "it was replaced while a download ran"
! requested "download ends" || fail "the download was over too soon to tell"
! requested "GET /sickle-macos.zip" || fail "it did not wait for the download"
echo "build 1 runs as $first, and waits for its download"

within 40 requested "download ends" || fail "the download does not end"
since=$SECONDS
within 30 is 2 || fail "still build $(installed)"
echo "build 2 is installed $((SECONDS - since)) s after the download"
within 30 reopened || fail "it was not opened again"
/usr/bin/codesign --verify --deep --strict "$app"
within 40 requested "GET /said/second" || fail "the tab is not there again"
requested "GET /said/second?history=2&scroll=700" || fail "the tab lost its way back or its place"
first=$(running)
echo "build 2 runs as $first, with its tab"

serve_push "$others"
publish "$work/others" 3
refused() {
  /usr/bin/log show --last 1m --style compact --predicate 'subsystem == "molt"' >"$work/refusals" 2>&1
  grep -q "keys are not the pinned ones" "$work/refusals"
}
within 20 refused || fail "it did not hear of the release that other keys signed"
if ! is 2 || reopened; then
  fail "a release that other keys signed was installed"
fi
echo "refused: a release that other keys signed"

serve_push "$SICKLE_UPDATE_KEY"
sleep 12
since=$SECONDS
publish "$work/keys" 3
within 40 is 3 || fail "a good release after a bad one was not installed"
within 30 reopened || fail "it was not opened again"
echo "build 3 runs as $(running), $((SECONDS - since)) s after it was published"
