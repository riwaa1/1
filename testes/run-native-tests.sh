#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

mkdir -p "$T/android/app/src/main"

cat > "$T/android/app/src/main/AndroidManifest.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:label="RIWAA">
        <activity android:name=".MainActivity"/>
    </application>
</manifest>
XML

(cd "$T" && bash "$ROOT/.github/native-android.sh")

J="$T/android/app/src/main/java/com/riwaa/app"

echo "== Verify generated native files =="

test -f "$J/AlarmPlugin.java"
test -f "$J/AdhanFetch.java"
test -f "$J/AdhanService.java"

echo "Native files exist."

echo "== Java syntax checks =="

java -Dfile.encoding=UTF-8 \
     -Dstdout.encoding=UTF-8 \
     "$ROOT/testes/ParseJava.java" \
     "$J"/*.java

echo "== Manifest checks =="

M="$T/android/app/src/main/AndroidManifest.xml"

grep -q 'com.riwaa.app.AdhanService' "$M"
grep -q 'foregroundServiceType="mediaPlayback"' "$M"
grep -q 'FOREGROUND_SERVICE_MEDIA_PLAYBACK' "$M"

echo "Manifest declarations verified."

echo "== Compile AdhanFetch =="

mkdir -p "$T/out"

javac -d "$T/out" \
    "$J/AdhanFetch.java" \
    "$ROOT/testes/AdhanFetchTest.java"

echo "== Run AdhanFetch tests =="

java -Dfile.encoding=UTF-8 \
     -Dstdout.encoding=UTF-8 \
     -cp "$T/out" \
     AdhanFetchTest

echo "ALL NATIVE TESTS COMPLETED"
