const fs=require('fs');const path=require('path');
const root=path.resolve(__dirname,'..');
const script=fs.readFileSync(path.join(root,'.github/native-android.sh'),'utf8');
const html=fs.readFileSync(path.join(root,'index.html'),'utf8');
const checks=[];function ok(name,cond){checks.push({name,cond:!!cond});if(!cond)console.error('FAIL:',name);}
const classes=['PrayerWidget','QuranWidget','AzkarWidget','TasbeehWidget','NextPrayerWidget'];
ok('widget base generator present',script.includes('RiwaaWidgetBase.java'));
ok('widget data sync plugin present',script.includes('syncWidgets')&&script.includes('riwaa_widget_data'));
ok('shared remote view layout generated',script.includes('riwaa_widget.xml')&&script.includes('widget_main'));
ok('native tasbeeh click action exists',script.includes('WIDGET_TASBEEH_ADD')&&script.includes('tasbeeh'));
for(const c of classes)ok(`provider ${c} generated`,script.includes(`${c}.java`));
ok('provider XML generation loop',script.includes('riwaa_${key}_widget.xml')&&script.includes('appwidget-provider'));
for(const field of ['prayerTimes','prayerStatus','ayah','ayahInfo','zikr','zikrInfo','tasbeehCount','nextPrayer','countdown'])ok(`widget field ${field} handled`,script.includes(`\"${field}\"`));
ok('widget manifest receiver declarations',classes.every(c=>script.includes(`com.riwaa.app.${c}`)));
ok('WebView calls syncWidgets bridge',html.includes('RA.syncWidgets({data:JSON.stringify(payload)}'));
ok('WebView refreshes widget values on startup',html.includes('syncNativeWidgets();'));
ok('WebView schedules foreground widget refresh',html.includes('setInterval(syncNativeWidgets,60000)'));
for(const field of ['prayerTimes','ayah','zikr','nextPrayer','countdown'])ok(`web widget data ${field}`,html.includes(field));
const failures=checks.filter(x=>!x.cond);console.log(`Native widget source checks: ${checks.length-failures.length}/${checks.length} passed`);if(failures.length)process.exit(1);
