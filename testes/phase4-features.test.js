const fs=require('fs');const assert=require('assert');const html=fs.readFileSync('index.html','utf8');
const tests=[
 ['khatma controls and persistent plan exist',/id="kh-days"/.test(html)&&/riwaa\.khatma/.test(html)&&/id="kh-done"/.test(html)&&/id="kh-today"/.test(html)],
 ['khatma portions use Quran ayah count and navigation',/function totalAyahs\(\)/.test(html)&&/function locate\(index\)/.test(html)&&/openS\(loc\.s,loc\.a\)/.test(html)],
 ['custom khatma duration is bounded',/d>365/.test(html)&&/d<1/.test(html)],
 ['reader selector lists surahs and supports audio',/id="reader-select"/.test(html)&&/id="reader-surah"/.test(html)&&/audio\.src=src/.test(html)],
 ['reader online limitation is visible',/لا يتم تنزيل الصوت أو حفظه دون اتصال/.test(html)&&/يتطلب اتصالاً بالإنترنت/.test(html)],
 ['reader playback error messaging exists',/تعذر تحميل ملف التلاوة من المصدر/.test(html)&&/تعذر تشغيل التلاوة/.test(html)],
 ['hadith panel includes source references',/id="hadith-source"/.test(html)&&/صحيح البخاري/.test(html)&&/صحيح مسلم/.test(html)],
 ['hadith panel rotates daily and manually',/function renderHadith\(\)/.test(html)&&/id="hadith-next"/.test(html)],
 ['Hijri calendar uses Intl islamic calendar',/Intl\.DateTimeFormat\('ar-DZ-u-ca-islamic'/.test(html)],
 ['Hijri date variation disclaimer included',/قد يختلف التاريخ الهجري بيوم/.test(html)],
 ['new panels are reachable from Quran tools',/kh-open.*reader-open.*hadith-open.*hijri-open/.test(html)],
 ['khatma reset clears saved local plan',/localStorage\.removeItem\('riwaa\.khatma'\)/.test(html)]
];let failures=0;tests.forEach(([n,ok])=>{try{assert.ok(ok,n);console.log('PASS',n)}catch(e){failures++;console.error('FAIL',n)}});console.log(`${tests.length-failures}/${tests.length} phase4 checks passed`);process.exit(failures?1:0);
