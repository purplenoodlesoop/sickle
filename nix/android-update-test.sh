# A copy of Sickle, with an identifier and keys of its own, updates itself in a running emulator with
# Android 12 or later: not while somebody looks at it, nor while something is typed that was not sent, and
# without a tap once it is left. Its tab is there again, at its place in the page and with its way back.
#
# What the pages saw they say themselves, by what they ask their server for. The keys and the APKs are
# kept, so that a second run builds nothing.
set -euo pipefail

id=app.sickle.updatetest
port=48333
push_port=48335
work=$(mktemp -d)
kept=${XDG_CACHE_HOME:-$HOME/.cache}/sickle/android/update-test
phone=(adb -s "${1:?name the emulator, as adb devices does}")
server=
push=

finish() {
  "${phone[@]}" uninstall "$id" >/dev/null 2>&1 || true
  [ -z "$push" ] || kill "$push" 2>/dev/null || true
  [ -z "$server" ] || kill "$server" 2>/dev/null || true
  rm -rf "$work"
}
trap finish EXIT

fail() {
  printf 'android-update-test: %s\n' "$1" >&2
  cat "$work/requests" "$work/push.log" >&2
  "${phone[@]}" logcat -d -s molt flutter Sickle AndroidRuntime | tail -n 40 >&2
  exit 1
}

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

mkdir -p "$kept" "$work/files" "$work/stage"
touch "$work/requests" "$work/push.log"
[ -d "$kept/keys" ] || molt keys "$kept/keys" >/dev/null
[ -f "$kept/test.p12" ] || keytool -genkeypair -storetype PKCS12 -keystore "$kept/test.p12" \
  -storepass testing -alias test -keyalg RSA -keysize 2048 -validity 10000 -dname 'CN=Test' 2>/dev/null
SICKLE_UPDATE_KEY=$(molt pin "$kept/keys")
SICKLE_SIGNER=$(keytool -exportcert -keystore "$kept/test.p12" -storepass testing -alias test 2>/dev/null |
  sha256sum | cut -d ' ' -f 1)
export SICKLE_UPDATE_KEY SICKLE_SIGNER SICKLE_ID=$id
export SICKLE_UPDATES=http://10.0.2.2:$push_port/listen/$id SICKLE_RELEASES=http://10.0.2.2:$port
for build in 1 2; do
  built=$(SICKLE_BUILD=$build nix build --impure --no-link --print-out-paths \
    .#packages.x86_64-linux.shell-apk)
  apksigner sign --ks "$kept/test.p12" --ks-pass pass:testing --v4-signing-enabled false \
    --out "$work/$build.apk" "$built/shell.apk"
done

cat >"$work/files/one.html" <<'HTML'
<!doctype html><meta name="viewport" content="width=device-width">
<title>One</title>
<body style="margin:0"><a href="two.html" style="display:block;height:90vh;font-size:40px">On to the next</a>
<script>addEventListener("pageshow", () => fetch("said-one"))</script>
HTML
cat >"$work/files/two.html" <<'HTML'
<!doctype html><meta name="viewport" content="width=device-width">
<title>Two</title>
<body style="margin:0"><input id="field" style="display:block;width:100%;height:90vh;font-size:40px;border:0">
<div style="height:5000px"></div>
<script>
  const say = () => fetch(`said-two-back-${history.length > 1}-down-${scrollY > 300}`);
  addEventListener("load", () => setTimeout(say, 1500));
  let saying;
  addEventListener("scroll", () => { clearTimeout(saying); saying = setTimeout(say, 500); });
  field.addEventListener("input", () => fetch(`said-field-${field.value.length}`));
</script>
HTML
darkhttpd "$work/files" --port "$port" --addr 127.0.0.1 --log "$work/requests" >/dev/null 2>&1 &
server=$!
printf '{"%s":"%s"}' "$id" "$SICKLE_UPDATE_KEY" >"$work/apps.json"
molt-push --port "$push_port" --apps "$work/apps.json" --folder "$work/kept" 2>>"$work/push.log" &
push=$!

installed() { "${phone[@]}" shell dumpsys package "$id" | sed -n 's/^ *versionCode=\([0-9]*\).*/\1/p' | head -n 1; }
is() { [ "$(installed)" = "$1" ]; }
heard() { grep -c -- "$1" "$work/requests" || true; }
# heard_more THAN WHAT
heard_more() { [ "$(heard "$2")" -gt "$1" ]; }
leave() { "${phone[@]}" shell input keyevent KEYCODE_HOME; }
open() { "${phone[@]}" shell am start -W -n "$id/app.sickle.MainActivity" >/dev/null; }

read -r width height <<<"$("${phone[@]}" shell wm size | sed -n 's/.*: \([0-9]*\)x\([0-9]*\).*/\1 \2/p' | tail -n 1)"
tap() { "${phone[@]}" shell input tap $((width / 2)) $((height / 3)); }
down() { "${phone[@]}" shell input swipe $((width / 2)) $((height / 2)) $((width / 2)) $((height / 5)) 300; }

"${phone[@]}" logcat -c
"${phone[@]}" install -r "$work/1.apk" >/dev/null
"${phone[@]}" shell appops set "$id" REQUEST_INSTALL_PACKAGES allow
"${phone[@]}" shell am start -W -n "$id/app.sickle.MainActivity" \
  -a android.intent.action.VIEW -d "http://10.0.2.2:$port/one.html" >/dev/null
within 60 heard_more 0 said-one || fail "the page did not open"
sleep 3
tap
within 20 heard_more 0 'said-two-back-true' || fail "the link did not lead on"

cp "$work/2.apk" "$work/stage/sickle-android.apk"
molt sign "$kept/keys" "$id" android 2 0.2 "$work/stage/sickle-android.apk" >/dev/null
cp "$work/stage/sickle-android.apk" "$work/files/"
molt publish "$work/stage/update-android.txt" "http://127.0.0.1:$push_port"
within 180 heard_more 0 sickle-android.apk || fail "the release was not fetched"
sleep 10
is 1 || fail "it was replaced while somebody looked at it"
echo "not replaced in front"

tap
sleep 2
"${phone[@]}" shell input text word
within 10 heard_more 0 'said-field-4' || fail "the field took no text"
sleep 1
leave
sleep 15
is 1 || fail "it was replaced with something typed and not sent"
echo "not replaced with something typed"

open
sleep 2
# The field needs a moment to take keys again.
emptied() {
  tap
  sleep 2
  "${phone[@]}" shell input keyevent KEYCODE_MOVE_END KEYCODE_DEL KEYCODE_DEL KEYCODE_DEL KEYCODE_DEL
  within 3 heard_more 0 said-field-0
}
within 5 emptied || fail "the field was not emptied"
"${phone[@]}" shell input keyevent KEYCODE_BACK
sleep 1
scrolled() {
  down
  within 3 heard_more 0 'said-two-back-true-down-true'
}
within 5 scrolled || fail "the page did not scroll"
sleep 2
leave
since=$SECONDS
within 60 is 2 || fail "it was not replaced after it was left"
echo "replaced $((SECONDS - since)) s after it was left, with no tap"
case "$("${phone[@]}" shell dumpsys activity activities | grep -E 'ResumedActivity' | head -n 1)" in
  *"$id"*) fail "it came to the front by itself" ;;
esac

sleep 3
before=$(heard 'said-two-back-true-down-true')
open
within 60 heard_more "$before" 'said-two-back-true-down-true' ||
  fail "its tab is not there again at its place and with its way back"
echo "its tab is there again, at its place"
before=$(heard said-one)
"${phone[@]}" shell input keyevent KEYCODE_BACK
within 20 heard_more "$before" said-one || fail "the way back leads nowhere"
echo "and its way back leads to the page before"
