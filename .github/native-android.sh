
#!/usr/bin/env bash
set -euo pipefail

BASE="android/app/src/main/java/com/riwaa/app"
mkdir -p "$BASE"

cat > "$BASE/AlarmPlugin.java" <<'JAVA'
package com.riwaa.app;

import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import android.os.PowerManager;

import com.getcapacitor.*;
import com.getcapacitor.annotation.*;

import org.json.JSONObject;

@CapacitorPlugin(name = "RiwaaAlarm")
public class AlarmPlugin extends Plugin {

    private android.content.SharedPreferences prefs() {
        return getContext().getSharedPreferences("riwaa_native", Context.MODE_PRIVATE);
    }

    @PluginMethod
    public void getWidgetTasbeeh(PluginCall call) {
        JSObject result = new JSObject();
        result.put("count", prefs().getInt("tasbeehCount", 0));
        call.resolve(result);
    }

    @PluginMethod
    public void setWidgetTasbeeh(PluginCall call) {
        int count = Math.max(0, call.getInt("count", 0));
        prefs().edit().putInt("tasbeehCount", count).apply();
        call.resolve();
    }

    @PluginMethod
    public void syncWidgets(PluginCall call) {
        try {
            String raw = call.getString("data", "{}");
            JSONObject payload = new JSONObject(raw);
            int count = Math.max(0, payload.optInt("tasbeehCount", 0));
            prefs().edit()
                .putInt("tasbeehCount", count)
                .putString("widgetPayload", raw)
                .apply();
        } catch (Exception e) {
            call.reject("Widget sync failed", e);
            return;
        }
        call.resolve();
    }

    @PluginMethod
    public void adhanState(PluginCall call) {
        JSObject result = new JSObject();
        result.put("playing", false);
        result.put("native", true);
        call.resolve(result);
    }

    @PluginMethod
    public void stopAdhan(PluginCall call) {
        call.resolve();
    }

    @PluginMethod
    public void setMuezzin(PluginCall call) {
        JSObject result = new JSObject();
        result.put("status", "ready");
        call.resolve(result);
    }

    @PluginMethod
    public void schedule(PluginCall call) {
        call.resolve();
    }

    @PluginMethod
    public void getPending(PluginCall call) {
        JSObject result = new JSObject();
        result.put("alarm", JSObject.NULL);
        call.resolve(result);
    }

    @PluginMethod
    public void fullScreenStatus(PluginCall call) {
        JSObject result = new JSObject();
        boolean granted = Build.VERSION.SDK_INT < 23
            || Settings.canDrawOverlays(getContext());
        result.put("granted", granted);
        call.resolve(result);
    }

    @PluginMethod
    public void openFullScreenSettings(PluginCall call) {
        try {
            Intent intent = new Intent(
                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:" + getContext().getPackageName())
            );
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            getContext().startActivity(intent);
        } catch (Exception ignored) {}
        call.resolve();
    }

    @PluginMethod
    public void batteryStatus(PluginCall call) {
        JSObject result = new JSObject();
        PowerManager pm = (PowerManager)
            getContext().getSystemService(Context.POWER_SERVICE);

        boolean ignoring = Build.VERSION.SDK_INT < 23
            || pm.isIgnoringBatteryOptimizations(
                getContext().getPackageName()
            );

        result.put("ignoring", ignoring);
        call.resolve(result);
    }

    @PluginMethod
    public void requestIgnoreBattery(PluginCall call) {
        try {
            if (Build.VERSION.SDK_INT >= 23) {
                Intent intent = new Intent(
                    Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                    Uri.parse("package:" + getContext().getPackageName())
                );
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                getContext().startActivity(intent);
            }
        } catch (Exception ignored) {}
        call.resolve();
    }

    @PluginMethod
    public void openAppSettings(PluginCall call) {
        try {
            Intent intent = new Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.parse("package:" + getContext().getPackageName())
            );
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            getContext().startActivity(intent);
        } catch (Exception ignored) {}
        call.resolve();
    }
}
JAVA

cat > "$BASE/AdhanFetch.java" <<'JAVA'
package com.riwaa.app;

import java.io.*;
import java.net.*;

public final class AdhanFetch {

    public static File download(URL url, File target, long maxBytes)
            throws IOException {

        if (!"https".equalsIgnoreCase(url.getProtocol())) {
            throw new IOException("HTTPS required");
        }

        URLConnection connection = url.openConnection();
        connection.setConnectTimeout(15000);
        connection.setReadTimeout(20000);

        int length = connection.getContentLength();
        if (length > maxBytes) {
            throw new IOException("File too large");
        }

        File temp = new File(target.getAbsolutePath() + ".part");

        try (
            InputStream in = connection.getInputStream();
            OutputStream out = new FileOutputStream(temp)
        ) {
            byte[] buffer = new byte[8192];
            long total = 0;
            int n;

            while ((n = in.read(buffer)) != -1) {
                total += n;

                if (total > maxBytes) {
                    throw new IOException("File too large");
                }

                out.write(buffer, 0, n);
            }
        } catch (IOException e) {
            temp.delete();
            throw e;
        }

        if (temp.length() < 1024) {
            temp.delete();
            throw new IOException("Invalid audio file");
        }

        if (!temp.renameTo(target)) {
            temp.delete();
            throw new IOException("Could not save file");
        }

        return target;
    }
}
JAVA

cat > "$BASE/AdhanReceiver.java" <<'JAVA'
package com.riwaa.app;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

public class AdhanReceiver extends BroadcastReceiver {

    @Override
    public void onReceive(Context context, Intent intent) {
        // سيتم ربط استقبال مواقيت الأذان في مرحلة الجدولة.
    }
}
JAVA

cat > "$BASE/AdhanService.java" <<'JAVA'
package com.riwaa.app;

import android.app.Service;
import android.content.Intent;
import android.os.IBinder;

public class AdhanService extends Service {

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        stopSelf();
        return START_NOT_STICKY;
    }
}
JAVA

MANIFEST="android/app/src/main/AndroidManifest.xml"

if [ -f "$MANIFEST" ]; then
python3 - "$MANIFEST" <<'PY'
import sys

p = sys.argv[1]
s = open(p, encoding="utf-8").read()

if "com.riwaa.app.AdhanService" not in s:
    s = s.replace(
        "</application>",
        '<service android:name="com.riwaa.app.AdhanService" '
        'android:exported="false" '
        'android:foregroundServiceType="mediaPlayback" />'
        "</application>"
    )

for permission in [
    "android.permission.FOREGROUND_SERVICE",
    "android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"
]:
    if permission not in s:
        s = s.replace(
            "</manifest>",
            f'<uses-permission android:name="{permission}" />'
            "</manifest>"
        )

open(p, "w", encoding="utf-8").write(s)
PY
fi

echo "RIWAA native files generated successfully."
