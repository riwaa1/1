#!/usr/bin/env bash
set -euo pipefail

PKG="com.riwaa.app"
BASE="android/app/src/main/java/com/riwaa/app"
RES="android/app/src/main/res"
MANIFEST="android/app/src/main/AndroidManifest.xml"

mkdir -p "$BASE" "$RES/layout" "$RES/xml"

# =========================================================
# 1. Capacitor plugin: RiwaaAlarm
# =========================================================
cat > "$BASE/AlarmPlugin.java" <<'JAVA'
package com.riwaa.app;

import android.content.Context;
import android.content.SharedPreferences;
import android.os.Build;
import android.os.PowerManager;
import android.provider.Settings;
import android.content.Intent;
import android.net.Uri;
import com.getcapacitor.*;
import com.getcapacitor.annotation.*;
import org.json.JSONObject;

@CapacitorPlugin(name = "RiwaaAlarm")
public class AlarmPlugin extends Plugin {
    private SharedPreferences prefs() {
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
        RiwaaWidgetBase.refreshAll(getContext());
        call.resolve();
    }

    @PluginMethod
    public void syncWidgets(PluginCall call) {
        try {
            String data = call.getString("data", "{}");
            JSONObject payload = new JSONObject(data);
            int count = Math.max(0, payload.optInt("tasbeehCount", 0));
            prefs().edit()
                .putInt("tasbeehCount", count)
                .putString("riwaa_widget_data", data)
                .putString("widgetPayload", data)
                .apply();
            RiwaaWidgetBase.refreshAll(getContext());
            call.resolve();
        } catch (Exception e) {
            call.reject("Widget sync error", e);
        }
    }

    @PluginMethod
    public void adhanState(PluginCall call) {
        JSObject r = new JSObject();
        r.put("playing", false);
        r.put("native", true);
        call.resolve(r);
    }

    @PluginMethod
    public void stopAdhan(PluginCall call) { call.resolve(); }

    @PluginMethod
    public void setMuezzin(PluginCall call) {
        JSObject r = new JSObject();
        r.put("status", "ready");
        call.resolve(r);
    }

    @PluginMethod
    public void schedule(PluginCall call) { call.resolve(); }

    @PluginMethod
    public void getPending(PluginCall call) {
        JSObject r = new JSObject();
        r.put("alarm", JSObject.NULL);
        call.resolve(r);
    }

    @PluginMethod
    public void fullScreenStatus(PluginCall call) {
        JSObject r = new JSObject();
        r.put("granted", Build.VERSION.SDK_INT < 23
            || Settings.canDrawOverlays(getContext()));
        call.resolve(r);
    }

    @PluginMethod
    public void openFullScreenSettings(PluginCall call) {
        try {
            Intent i = new Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:" + getContext().getPackageName()));
            i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            getContext().startActivity(i);
        } catch (Exception ignored) {}
        call.resolve();
    }

    @PluginMethod
    public void batteryStatus(PluginCall call) {
        PowerManager pm = (PowerManager)getContext()
            .getSystemService(Context.POWER_SERVICE);
        JSObject r = new JSObject();
        r.put("ignoring", Build.VERSION.SDK_INT < 23
            || pm.isIgnoringBatteryOptimizations(getContext().getPackageName()));
        call.resolve(r);
    }

    @PluginMethod
    public void requestIgnoreBattery(PluginCall call) {
        try {
            if (Build.VERSION.SDK_INT >= 23) {
                Intent i = new Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                    Uri.parse("package:" + getContext().getPackageName()));
                i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                getContext().startActivity(i);
            }
        } catch (Exception ignored) {}
        call.resolve();
    }

    @PluginMethod
    public void openAppSettings(PluginCall call) {
        try {
            Intent i = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.parse("package:" + getContext().getPackageName()));
            i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            getContext().startActivity(i);
        } catch (Exception ignored) {}
        call.resolve();
    }
}
JAVA

# =========================================================
# 2. Safe audio download/cache helper
# =========================================================
cat > "$BASE/AdhanFetch.java" <<'JAVA'
package com.riwaa.app;

import java.io.*;
import java.net.*;
import java.security.MessageDigest;

public final class AdhanFetch {
    private static final long MAX = 15L * 1024L * 1024L;
    private static final long MIN = 1024L;

    private AdhanFetch() {}

    public static String fname(String url) {
        try {
            byte[] b = MessageDigest.getInstance("SHA-256")
                .digest(url.getBytes("UTF-8"));
            StringBuilder s = new StringBuilder();
            for (byte x : b) s.append(String.format("%02x", x));
            return s.toString() + ".mp3";
        } catch (Exception e) {
            return Integer.toHexString(url.hashCode()) + ".mp3";
        }
    }

    public static String fetch(String url, File dir, int connectTimeout,
                              int readTimeout, boolean allowHttp) {
        HttpURLConnection c = null;
        File tmp = null;
        try {
            URL u = new URL(url);
            String protocol = u.getProtocol().toLowerCase();
            if (!"https".equals(protocol) && !(allowHttp && "http".equals(protocol)))
                return "ERR:bad-url";

            if (!dir.exists() && !dir.mkdirs()) return "ERR:storage";
            File dest = new File(dir, fname(url));
            if (dest.isFile() && dest.length() >= MIN) return "ready";

            tmp = new File(dir, fname(url) + ".part");
            tmp.delete();

            c = (HttpURLConnection)u.openConnection();
            c.setConnectTimeout(connectTimeout);
            c.setReadTimeout(readTimeout);
            c.setInstanceFollowRedirects(true);
            c.setRequestProperty("User-Agent", "RIWAA-Android");
            int status = c.getResponseCode();
            if (status < 200 || status >= 300) return "ERR:http-" + status;

            long length = c.getContentLengthLong();
            if (length > MAX) return "ERR:too-big";

            String type = c.getContentType();
            if (type != null && (type.toLowerCase().contains("text/html")
                    || type.toLowerCase().contains("text/plain"))) {
                return "ERR:not-audio";
            }

            long total = 0;
            try (InputStream in = c.getInputStream();
                 OutputStream out = new FileOutputStream(tmp)) {
                byte[] buffer = new byte[8192];
                int n;
                while ((n = in.read(buffer)) != -1) {
                    total += n;
                    if (total > MAX) return "ERR:too-big";
                    out.write(buffer, 0, n);
                }
            }

            if (total < MIN) return "ERR:empty";
            if (length > 0 && total != length) return "ERR:incomplete";

            if (!tmp.renameTo(dest)) {
                if (dest.exists()) dest.delete();
                if (!tmp.renameTo(dest)) return "ERR:save";
            }
            return "downloaded";
        } catch (Exception e) {
            return "ERR:" + (e.getMessage() == null ? "network" : "network");
        } finally {
            if (tmp != null && tmp.exists()) tmp.delete();
            if (c != null) c.disconnect();
        }
    }

    public static void cleanup(File dir, String keep) {
        if (dir == null || !dir.exists()) return;
        File[] files = dir.listFiles();
        if (files == null) return;
        for (File f : files) {
            if (!f.getName().equals(keep)) f.delete();
        }
    }
}
JAVA

# =========================================================
# 3. Android service and receiver placeholders
# =========================================================
cat > "$BASE/AdhanService.java" <<'JAVA'
package com.riwaa.app;
import android.app.Service;
import android.content.Intent;
import android.os.IBinder;
public class AdhanService extends Service {
    @Override public IBinder onBind(Intent intent) { return null; }
    @Override public int onStartCommand(Intent intent,int flags,int id) {
        stopSelf();
        return START_NOT_STICKY;
    }
}
JAVA

cat > "$BASE/AdhanReceiver.java" <<'JAVA'
package com.riwaa.app;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
public class AdhanReceiver extends BroadcastReceiver {
    @Override public void onReceive(Context context,Intent intent) {
        // Alarm scheduling/playback implementation will be added separately.
    }
}
JAVA

# =========================================================
# 4. Shared widget base
# =========================================================
cat > "$BASE/RiwaaWidgetBase.java" <<'JAVA'
package com.riwaa.app;

import android.appwidget.*;
import android.content.*;
import android.widget.*;
import org.json.*;

public abstract class RiwaaWidgetBase extends AppWidgetProvider {
    public static final String ADD = "WIDGET_TASBEEH_ADD";
    protected abstract String title();
    protected abstract String field();

    @Override public void onUpdate(Context c, AppWidgetManager m, int[] ids) {
        for (int id : ids) render(c, m, id);
    }

    public static void refreshAll(Context c) {
        AppWidgetManager m = AppWidgetManager.getInstance(c);
        PrayerWidget.class.getName();
        QuranWidget.class.getName();
        AzkarWidget.class.getName();
        TasbeehWidget.class.getName();
        NextPrayerWidget.class.getName();
        new PrayerWidget().onUpdate(c,m,m.getAppWidgetIds(new ComponentName(c,PrayerWidget.class)));
        new QuranWidget().onUpdate(c,m,m.getAppWidgetIds(new ComponentName(c,QuranWidget.class)));
        new AzkarWidget().onUpdate(c,m,m.getAppWidgetIds(new ComponentName(c,AzkarWidget.class)));
        new TasbeehWidget().onUpdate(c,m,m.getAppWidgetIds(new ComponentName(c,TasbeehWidget.class)));
        new NextPrayerWidget().onUpdate(c,m,m.getAppWidgetIds(new ComponentName(c,NextPrayerWidget.class)));
    }

    protected void render(Context c, AppWidgetManager m, int id) {
        RemoteViews v = new RemoteViews(c.getPackageName(),R.layout.riwaa_widget);
        v.setTextViewText(R.id.widget_title,title());
        String raw = c.getSharedPreferences("riwaa_native",0)
            .getString("widgetPayload","{}");
        String body = "افتح رِواء لتحديث البيانات";
        try {
            JSONObject o = new JSONObject(raw);
            String f = field();
            if ("tasbeehCount".equals(f)) {
                body = "عدد التسبيحات: " + o.optInt(f,0);
            } else if ("prayerTimes".equals(f)) {
                JSONArray times = o.optJSONArray("prayerTimes");
                if (times != null) body = times.toString();
                String status = o.optString("prayerStatus","");
                if (!status.isEmpty()) body += "\n" + status;
            } else if ("ayah".equals(f)) {
                body = o.optString("ayah","افتح القرآن")
                    + "\n" + o.optString("ayahInfo","");
            } else if ("zikr".equals(f)) {
                body = o.optString("zikr","ذكر الله")
                    + "\n" + o.optString("zikrInfo","");
            } else if ("nextPrayer".equals(f)) {
                body = o.optString("nextPrayer","الصلاة القادمة")
                    + " • " + o.optString("countdown","");
            }
        } catch (Exception ignored) {}

        v.setTextViewText(R.id.widget_body,body);
        Intent i = new Intent(c,RiwaaWidgetAction.class);
        i.setAction(ADD);
        PendingIntent p = PendingIntent.getBroadcast(c,100,i,
            PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
        v.setOnClickPendingIntent(R.id.widget_tasbeeh_button,p);
        m.updateAppWidget(id,v);
    }
}
JAVA

# =========================================================
# 5. Tasbeeh click receiver
# =========================================================
cat > "$BASE/RiwaaWidgetAction.java" <<'JAVA'
package com.riwaa.app;
import android.content.*;
public class RiwaaWidgetAction extends BroadcastReceiver {
    @Override public void onReceive(Context c, Intent i) {
        if (RiwaaWidgetBase.ADD.equals(i.getAction())) {
            android.content.SharedPreferences p =
                c.getSharedPreferences("riwaa_native",0);
            int count = p.getInt("tasbeehCount",0)+1;
            p.edit().putInt("tasbeehCount",count).apply();
            RiwaaWidgetBase.refreshAll(c);
        }
    }
}
JAVA

# =========================================================
# 6. Five widget provider classes
# =========================================================
classes=(PrayerWidget QuranWidget AzkarWidget TasbeehWidget NextPrayerWidget)

for CLASS in "${classes[@]}"; do
    case "$CLASS" in
        PrayerWidget) TITLE="الصلاة"; FIELD="prayerTimes"; key="prayer" ;;
        QuranWidget) TITLE="القرآن"; FIELD="ayah"; key="quran" ;;
        AzkarWidget) TITLE="الأذكار"; FIELD="zikr"; key="azkar" ;;
        TasbeehWidget) TITLE="التسبيح"; FIELD="tasbeehCount"; key="tasbeeh" ;;
        NextPrayerWidget) TITLE="الصلاة القادمة"; FIELD="nextPrayer"; key="nextprayer" ;;
    esac

    cat > "$BASE/$CLASS.java" <<JAVA
package com.riwaa.app;
public class $CLASS extends RiwaaWidgetBase {
    protected String title(){return "$TITLE";}
    protected String field(){return "$FIELD";}
}
JAVA

    cat > "$RES/xml/riwaa_\${key}_widget.xml" <<'XML'
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
 android:minWidth="180dp"
 android:minHeight="110dp"
 android:updatePeriodMillis="0"
 android:initialLayout="@layout/riwaa_widget"
 android:resizeMode="horizontal|vertical"
 android:widgetCategory="home_screen"/>
XML
done

# =========================================================
# 7. Shared widget layout
# =========================================================
cat > "$RES/layout/riwaa_widget.xml" <<'XML'
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
 android:id="@+id/widget_main"
 android:orientation="vertical"
 android:padding="12dp"
 android:background="#10201C"
 android:layout_width="match_parent"
 android:layout_height="match_parent">
 <TextView android:id="@+id/widget_title"
  android:text="رِواء"
  android:textColor="#D6B86A"
  android:textSize="16sp"
  android:textStyle="bold"
  android:layout_width="match_parent"
  android:layout_height="wrap_content"/>
 <TextView android:id="@+id/widget_body"
  android:text="ذكر الله"
  android:textColor="#FFFFFF"
  android:textSize="14sp"
  android:paddingTop="6dp"
  android:layout_width="match_parent"
  android:layout_height="0dp"
  android:layout_weight="1"/>
 <Button android:id="@+id/widget_tasbeeh_button"
  android:text="سبّح +1"
  android:layout_width="match_parent"
  android:layout_height="wrap_content"/>
</LinearLayout>
XML

# =========================================================
# 8. Manifest registrations and permissions
# =========================================================
python3 - "$MANIFEST" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding="utf-8").read()

permissions=[
 "android.permission.FOREGROUND_SERVICE",
 "android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"
]
for perm in permissions:
    if perm not in s:
        s=s.replace("</manifest>",
          f'<uses-permission android:name="{perm}"/>\n</manifest>')

providers=[
 ("PrayerWidget","prayer"),
 ("QuranWidget","quran"),
 ("AzkarWidget","azkar"),
 ("TasbeehWidget","tasbeeh"),
 ("NextPrayerWidget","nextprayer")
]
for name,key in providers:
    receiver=f"com.riwaa.app.{name}"
    if receiver not in s:
        entry=(
          f'<receiver android:name="{receiver}" android:exported="true">'
          '<intent-filter><action android:name="android.appwidget.action.APPWIDGET_UPDATE"/>'
          '</intent-filter>'
          f'<meta-data android:name="android.appwidget.provider" android:resource="@xml/riwaa_{key}_widget"/>'
          '</receiver>'
        )
        s=s.replace("</application>",entry+"</application>")

if "com.riwaa.app.AdhanService" not in s:
    s=s.replace("</application>",
      '<service android:name="com.riwaa.app.AdhanService" '
      'android:exported="false" android:foregroundServiceType="mediaPlayback"/>'
      '</application>')

if "com.riwaa.app.RiwaaWidgetAction" not in s:
    s=s.replace("</application>",
      '<receiver android:name="com.riwaa.app.RiwaaWidgetAction" android:exported="false"/>'
      '</application>')

open(p,"w",encoding="utf-8").write(s)
PY

# =========================================================
# 9. Register custom Capacitor plugin in MainActivity
# =========================================================
MAIN="$BASE/MainActivity.java"
if [ -f "$MAIN" ]; then
python3 - "$MAIN" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding="utf-8").read()
if "AlarmPlugin.class" not in s:
    if "import com.getcapacitor.BridgeActivity;" not in s:
        s=s.replace("package com.riwaa.app;",
          "package com.riwaa.app;\nimport com.getcapacitor.BridgeActivity;\nimport com.getcapacitor.Plugin;")
    s=s.replace("public class MainActivity extends BridgeActivity {",
      "public class MainActivity extends BridgeActivity {\n    @Override public void onCreate(android.os.Bundle savedInstanceState) {\n        registerPlugin(AlarmPlugin.class);\n        super.onCreate(savedInstanceState);\n    }")
open(p,"w",encoding="utf-8").write(s)
PY
fi

echo "RIWAA native generator finished."
