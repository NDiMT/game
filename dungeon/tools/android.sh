#!/bin/sh
# tools/android.sh   the game as an app for Android phones: build/android/dead-party.apk (debug, arm64), from nothing but java, node, unzip and Godot with its export templates.
#   RELAY=wss://relay.example.org   the address of a server/relay.js for playing with friends; without it the app says that friends need a server, and plays alone
#   VERSION=2                       the number a phone compares: a newer app needs a higher one
#   KIT=<folder outside the project>   Google's tools (about 300 MB, fetched once), and the key that signs. A phone takes a newer app over an older one only if the key is the same: keep debug.keystore
#   CHECK=1                         only look at the app that is already there
cd "$(dirname "$0")/.." || exit 1
set -e
KIT=${KIT:-$HOME/.dead-party-android}; OUT=$PWD/build/android; APK=$OUT/dead-party.apk; STAGE=$PWD/build/stage; GODOT=${GODOT:-godot}; BT=36.1.0; TOOLS=$KIT/sdk/build-tools/$BT
JAVA=${JAVA_HOME:-$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")}
mkdir -p "$KIT" "$OUT"; touch build/.gdignore
fetch() { # <file> <sha1> <folder in the archive> <where to>      the sums are those of https://dl.google.com/android/repository/repository2-3.xml
	[ -d "$4" ] && return
	d=$(mktemp -d "$KIT/get.XXXXXX"); echo "fetching $1"; curl -fsS --retry 3 -o "$d/a.zip" "https://dl.google.com/android/repository/$1"; echo "$2  $d/a.zip" | sha1sum -c - >/dev/null || { echo "$1 is not what it should be"; rm -rf "$d"; exit 1; }
	mkdir "$d/x"; unzip -q "$d/a.zip" -d "$d/x"; mkdir -p "$(dirname "$4")"; mv "$d/x/$3" "$4"; rm -rf "$d"; }
fetch build-tools_r36.1_linux.zip 936a0d6bd5ae3e2118a7567dddbc95ff67ed46e9 android-16 "$TOOLS"
fetch platform-tools_r37.0.4-linux.zip ea47cb02c83c6194957d618fe62c3d68bccd7f38 platform-tools "$KIT/sdk/platform-tools"
fetch platform-36_r02.zip 2c1a80dd4d9f7d0e6dd336ec603d9b5c55a6f576 android-36 "$KIT/sdk/platforms/android-36"
# Godot also wants to see these folders. It uses them only to build the engine itself anew (gradle), which we do not do: they stay empty instead of another gigabyte
mkdir -p "$KIT/sdk/cmdline-tools/latest" "$KIT/sdk/ndk/29.0.14206865" "$KIT/sdk/cmake/3.22.1"
[ -f "$KIT/debug.keystore" ] || "$JAVA/bin/keytool" -genkeypair -keystore "$KIT/debug.keystore" -storetype PKCS12 -alias androiddebugkey -storepass android -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Dead Party debug" 2>/dev/null
if [ -z "$CHECK" ]; then
	# an editor's settings of our own, so that nobody else's are touched
	mkdir -p "$KIT/config/godot"; printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\nexport/android/java_sdk_path = "%s"\nexport/android/android_sdk_path = "%s"\nexport/android/debug_keystore = "%s"\nexport/android/debug_keystore_user = "androiddebugkey"\nexport/android/debug_keystore_pass = "android"\n' "$JAVA" "$KIT/sdk" "$KIT/debug.keystore" >"$KIT/config/godot/editor_settings-4.8.tres"
	node tools/stage.mjs "$STAGE" ${RELAY+relay="$RELAY"}
	[ -z "$VERSION" ] || sed -i "s/^version\/code=.*/version\/code=$VERSION/; s/^version\/name=.*/version\/name=\"0.$VERSION\"/" "$STAGE/export_presets.cfg"
	rm -f "$APK"; XDG_CONFIG_HOME=$KIT/config timeout ${TIME:-300} "$GODOT" --headless --path "$STAGE" --export-debug Android "$APK" >"$OUT/export.log" 2>&1 || true
	grep "ERROR\|WARNING" "$OUT/export.log" || true; [ -f "$APK" ] || { echo "no app came out, see $OUT/export.log"; tail -20 "$OUT/export.log"; exit 1; }
	# the same files as a pack, to try them here: godot --main-pack build/android/dead-party.pck
	XDG_CONFIG_HOME=$KIT/config timeout ${TIME:-300} "$GODOT" --headless --path "$STAGE" --export-pack Android "$OUT/dead-party.pck" >>"$OUT/export.log" 2>&1 || true
fi
echo "--- what a phone reads"; "$TOOLS/aapt2" dump badging "$APK" | grep "^package\|^minSdk\|^sdkV\|^targetSdk\|uses-permission\|^native\|application-label:\|launchable" ; "$TOOLS/aapt2" dump xmltree "$APK" --file AndroidManifest.xml | grep -i "screenOrientation"
echo "--- signature"; "$TOOLS/apksigner" verify --verbose "$APK" 2>&1 | grep -i "verif\|error\|signers"; "$TOOLS/zipalign" -c -P 16 4 "$APK" && echo "aligned (16 KB pages too)"
unzip -l "$APK" | awk '{print $4, $1}' >"$OUT/contents.txt"; echo "--- contents: $(wc -l <"$OUT/contents.txt") entries, list in $OUT/contents.txt"
if grep "assets/\(tests\|tools\|server\|web\|build\)/\|assets/art/\(old\|mesh\|sdf\|monsters\|fonts\)/\|/bake/\|/sdf/\|sound/tools\|stage\.\(gd\|tscn\)\|_test\." "$OUT/contents.txt"; then echo "BAD: these do not belong into the app"; exit 1; fi
ls -la "$APK" | awk '{printf "%s  %.1f MB\n", $9, $5/1048576}'
