ح
#!/usr/bin/env bash
set -euo pipefail

PKG="com.riwaa.app"
BASE="android/app/src/main/java/com/riwaa/app"
RES="android/app/src/main/res"
mkdir -p "$BASE" "$RES/layout" "$RES/xml"

# Native tasbeeh/widget sync bridge
cat > "$BASE/AlarmPlugin.java" <<'JAVA'
package com.riwaa.app;

import android.content.Context;
import android.content.SharedPreferences;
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
            call.resolve();
        } catch (Exception e) {
            call.reject("Widget sync error", e);
        }
    }
}
JAVA


# Shared widget engine
cat > "$BASE/RiwaaWidgetBase.java" <<'JAVA'
package com.riwaa.app;

import android.app.*;
import android.appwidget.*;
import android.content.*;
import android.widget.*;
import android.view.*;
import org.json.*;
import java.text.*;

public abstract class RiwaaWidgetBase extends AppWidgetProvider {
    public static final String ADD="WIDGET_TASBEEH_ADD";
    protected abstract String title();
    protected abstract String field();

    @Override
    public void onUpdate(Context c, AppWidgetManager m, int[] ids) {
        for(int id:ids) render(c,m,id);
    }

    public static void refreshAll(Context c) {
        AppWidgetManager m=AppWidgetManager.getInstance(c);
        for(Class<?> cl:new Class<?>[]{
            PrayerWidget.class,QuranWidget.class,AzkarWidget.class,
            TasbeehWidget.class,NextPrayerWidget.class
        }) {
            ComponentName n=new ComponentName(c,cl);
            int[] ids=m.getAppWidgetIds(n);
            if(ids!=null && ids.length>0)
                m.notifyAppWidgetViewDataChanged(ids,0);
            try {
                ((AppWidgetProvider)c.getClass().getClassLoader()
                    .loadClass(cl.getName()).newInstance()).onUpdate(c,m,ids);
            } catch(Exception ignored) {}
        }
    }

    protected void render(Context c,AppWidgetManager m,int id) {
        RemoteViews v=new RemoteViews(c.getPackageName(),R.layout.riwaa_widget);
        v.setTextViewText(R.id.widget_title,title());
        String raw=c.getSharedPreferences("riwaa_native",0)
            .getString("widgetPayload","{}");
        String body="افتح تطبيق رِواء لتحديث البيانات";
        try {
            JSONObject o=new JSONObject(raw);
            String f=field();
            if("prayerTimes".equals(f)) {
                JSONArray a=o.optJSONArray(f);
                if(a!=null) body=a.toString();
            } else if("tasbeehCount".equals(f)) {
                body="عدد التسبيحات: "+o.optInt(f,0);
            } else {
                String val=o.optString(f,"");
                if(!val.isEmpty()) body=val;
            }
            if("NextPrayerWidget".equals(getClass().getSimpleName())) {
                body=o.optString("nextPrayer","الصلاة القادمة")
                    +"  •  "+o.optString("countdown","");
            }
            if("PrayerWidget".equals(getClass().getSimpleName())) {
                JSONArray times=o.optJSONArray("prayerTimes");
                if(times!=null) body=times.toString();
                String status=o.optString("prayerStatus","");
                if(!status.isEmpty()) body+="\n"+status;
            }
            if("QuranWidget".equals(getClass().getSimpleName())) {
                body=o.optString("ayah","افتح القرآن")
                    +"\n"+o.optString("ayahInfo","");
            }
            if("AzkarWidget".equals(getClass().getSimpleName())) {
                body=o.optString("zikr","ذكر الله")
                    +"\n"+o.optString("zikrInfo","");
            }
        } catch(Exception ignored) {}
        v.setTextViewText(R.id.widget_body,body);
        Intent i=new Intent(c,RiwaaWidgetAction.class);
        i.setAction(ADD);
        PendingIntent p=PendingIntent.getBroadcast(c,100,
            i,PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
        v.setOnClickPendingIntent(R.id.widget_tasbeeh_button,p);
        m.updateAppWidget(id,v);
    }
}
JAVA

# Native widget click action
cat > "$BASE/RiwaaWidgetAction.java" <<'JAVA'
package com.riwaa.app;
import android.content.*;
import android.app.*;
public class RiwaaWidgetAction extends BroadcastReceiver {
 @Override public void onReceive(Context c,Intent i) {
  if(RiwaaWidgetBase.ADD.equals(i.getAction())) {
   android.content.SharedPreferences p=c.getSharedPreferences("riwaa_native",0);
   int count=p.getInt("tasbeehCount",0)+1;
   p.edit().putInt("tasbeehCount",count).apply();
   RiwaaWidgetBase.refreshAll(c);
  }
 }
}
JAVA

# Create five widget providers
for spec in "PrayerWidget|الصلاة|prayerTimes" \
 "QuranWidget|القرآن|ayah" \
 "AzkarWidget|الأذكار|zikr" \
 "TasbeehWidget|التسبيح|tasbeehCount" \
 "NextPrayerWidget|الصلاة القادمة|nextPrayer"; do
 IFS='|' read -r CLASS TITLE FIELD <<< "$spec"
 cat > "$BASE/$CLASS.java" <<JAVA
package com.riwaa.app;
public class $CLASS extends RiwaaWidgetBase {
 protected String title(){return "$TITLE";}
 protected String field(){return "$FIELD";}
}
JAVA
 KEY="$(echo "$CLASS" | sed 's/Widget//')"
 cat > "$RES/xml/riwaa_${KEY,,}_widget.xml" <<'XML'
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
 android:minWidth="180dp" android:minHeight="110dp"
 android:updatePeriodMillis="0" android:initialLayout="@layout/riwaa_widget"
 android:resizeMode="horizontal|vertical" android:widgetCategory="home_screen"/>
XML
done

# Shared widget layout
cat > "$RES/layout/riwaa_widget.xml" <<'XML'
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
 android:id="@+id/widget_main"
 android:orientation="vertical" android:padding="12dp"
 android:background="#10201C"
 android:layout_width="match_parent" android:layout_height="match_parent">
 <TextView android:id="@+id/widget_title"
  android:text="رِواء" android:textColor="#D6B86A"
  android:textSize="16sp" android:textStyle="bold"
  android:layout_width="match_parent" android:layout_height="wrap_content"/>
 <TextView android:id="@+id/widget_body"
  android:text="ذكر الله" android:textColor="#FFFFFF"
  android:textSize="14sp" android:paddingTop="6dp"
  android:layout_width="match_parent" android:layout_height="0dp"
  android:layout_weight="1"/>
 <Button android:id="@+id/widget_tasbeeh_button"
  android:text="سبّح +1" android:layout_width="match_parent"
  android:layout_height="wrap_content"/>
</LinearLayout>
XML

# Register widget providers and permissions in manifest
MANIFEST="android/app/src/main/AndroidManifest.xml"
python3 - "$MANIFEST" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding="utf-8").read()
widgets=["PrayerWidget","QuranWidget","AzkarWidget","TasbeehWidget","NextPrayerWidget"]
for w in widgets:
 name="com.riwaa.app."+w
 if name not in s:
  s=s.replace("</application>",
   '<receiver android:name="'+name+'" android:exported="true">'
   '<intent-filter><action android:name="android.appwidget.action.APPWIDGET_UPDATE"/></intent-filter>'
   '<meta-data android:name="android.appwidget.provider" android:resource="@xml/riwaa_'
   +w.replace("Widget","").lower()+'_widget"/></receiver></application>')
if "RiwaaWidgetAction" not in s:
 s=s.replace("</application>",
  '<receiver android:name="com.riwaa.app.RiwaaWidgetAction" android:exported="false"/>'
  '</application>')
for perm in ["android.permission.FOREGROUND_SERVICE",
 "android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"]:
 if perm not in s:
  s=s.replace("</manifest>",'<uses-permission android:name="'+perm+'"/></manifest>')
open(p,"w",encoding="utf-8").write(s)
PY

echo "RIWAA: native widgets generated."
