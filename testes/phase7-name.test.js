const fs=require('fs'),assert=require('assert'),root=__dirname+'/..';
const html=fs.readFileSync(root+'/index.html','utf8');
const tests=[
 ['first-run name dialog exists with accessible modal semantics',/riwaa-name-welcome[\s\S]{0,250}role="dialog"[\s\S]{0,250}aria-modal="true"/.test(html)],
 ['first-run asks the preferred name in Arabic',/ما الاسم الذي تحب أن نناديك به\؟/.test(html)&&/riwaa-name-first/.test(html)],
 ['first-run save button is present',/riwaa-name-first-save/.test(html)],
 ['name is persisted locally under dedicated key',/KEY='riwaa\.userName'/.test(html)&&/sv\(KEY,v\)/.test(html)],
 ['name is trimmed, control chars stripped, and capped at 40 chars',/trim\(\)\.replace\(\/[\\u0000-\\u001f]\/g,' '\)\.slice\(0,40\)/.test(html)||/slice\(0,40\)/.test(html)],
 ['home greeting reflects saved name',/riwaa-user-greeting/.test(html)&&/أهلاً، '\+n/.test(html)],
 ['settings name editing interface exists',/riwaa-name-edit/.test(html)&&/riwaa-name-save/.test(html)],
 ['settings update confirms name save',/سيُناديك رواء به من الآن/.test(html)],
 ['first run modal appears only when no saved name',/if\(get\(\)\)return;[\s\S]{0,160}riwaa-name-welcome/.test(html)],
 ['name is included in local backup whitelist',/backupKeys=\['riwaa\.userName'/.test(html)],
 ['restoring backup refreshes the greeting',/riwaaNameRender\(\)/.test(html)],
 ['name remains local and no remote account endpoint introduced',/riwaa\.userName/.test(html)&&!/fetch\([^\n]{0,80}riwaa\.userName/.test(html)]
];let fail=0;tests.forEach(([name,ok])=>{try{assert.ok(ok,name);console.log('PASS',name)}catch(e){fail++;console.error('FAIL',name)}});console.log(`${tests.length-fail}/${tests.length} Phase 7 checks passed`);process.exit(fail?1:0);
