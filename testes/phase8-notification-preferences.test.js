const fs=require('fs'),assert=require('assert'),html=fs.readFileSync(__dirname+'/../index.html','utf8');
const checks=[
 ['notification preferences inherit existing prayer/azkar toggles when unset',/NP\[d\[0\]\]===undefined\?\(d\[2\]\?RU\[d\[2\]\]!==false:false\)/.test(html)],
 ['prayer preference gates foreground notifications',/notifyOn\('prayer','p'\)&&a\.on!==false/.test(html)],
 ['prayer preference gates native scheduled alarms',/LOC&&notifyOn\('prayer','p'\)&&rcfg\('adhan'\)\.on!==false/.test(html)],
 ['morning evening sleep toggles use preference helper',html.includes('if(!notifyOn(x[0],x[1])||c.on===false')],
 ['custom reminders preference gates custom alarm lists',/notifyOn\('custom','c'\)\?ALM:\[\]/.test(html)],
 ['supported preference changes update legacy settings',/if\(d\[2\]\)\{RU\[d\[2\]\]=cb\.checked;sv\('rmu',RU\)\}/.test(html)],
 ['custom reminder toggle refreshes Android schedule',/if\(d\[2\]\|\|d\[0\]==='custom'\)setTimeout\(schedNative,100\)/.test(html)],
 ['quran and friday notification toggles clearly disabled until scheduling is added',/cb\.disabled=!d\[2\]&&d\[0\]!=='custom'/.test(html)&&/غير مفعّل بعد/.test(html)]
];let failed=0;for(const [n,ok] of checks){try{assert.ok(ok,n);console.log('PASS',n)}catch(e){failed++;console.error('FAIL',n)}}console.log(`${checks.length-failed}/${checks.length} Phase 8 checks passed`);process.exit(failed?1:0);
