#!/bin/bash
# يستخرج ملفات Android من native-android.sh ويفحص صياغة الجافا والمانيفست ثم يختبر منطق تنزيل المؤذن (يلزم JDK 11+)
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"; mkdir -p "$T/android/app/src/main"
cat > "$T/android/app/src/main/AndroidManifest.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:label="x"><activity android:name=".MainActivity"/></application>
</manifest>
XML
(cd "$T" && bash "$ROOT/.github/native-android.sh")
J="$T/android/app/src/main/java/com/riwaa/app"
# نفس تعديلات الـ workflow بعد التوليد
sed -i 's/openBatterySettings/requestIgnoreBattery/' "$J/AlarmPlugin.java"
sed -i '/setOnlyAlertOnce(false)/d' "$J/AlarmReceiver.java"
JAVAC="javac"; command -v javac >/dev/null || JAVAC="java -m jdk.compiler/com.sun.tools.javac.Main"
echo "== صياغة ملفات Java =="; java -Dfile.encoding=UTF-8 -Dstdout.encoding=UTF-8 "$ROOT/tests/ParseJava.java" "$J"/*.java 2>&1 | grep -v "Picked up"
echo "== المانيفست =="; M="$T/android/app/src/main/AndroidManifest.xml"
grep -q 'com.riwaa.app.AdhanService' "$M"
grep -q 'foregroundServiceType="mediaPlayback"' "$M"
grep -q 'FOREGROUND_SERVICE_MEDIA_PLAYBACK' "$M"
echo "  ✔ الخدمة والصلاحيات مُعلنة"
mkdir -p "$T/out"
$JAVAC -d "$T/out" "$J/AdhanFetch.java" "$ROOT/tests/AdhanFetchTest.java"
echo "== اختبار التنزيل =="
java -Dfile.encoding=UTF-8 -Dstdout.encoding=UTF-8 -cp "$T/out" AdhanFetchTest
