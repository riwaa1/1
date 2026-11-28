const fs=require('fs'),assert=require('assert'),root=__dirname+'/..';
const html=fs.readFileSync(root+'/index.html','utf8'),sw=fs.readFileSync(root+'/sw.js','utf8');
const tests=[
 ['backup export/import UI exists',/riwaa-backup-export/.test(html)&&/riwaa-backup-file/.test(html)&&/riwaa-backup-status/.test(html)],
 ['backup format has explicit schema and version',/schema:'riwaa-backup',version:1/.test(html)],
 ['backup export uses local browser download and JSON',/new Blob\(\[payload\],\{type:'application\/json'\}\)/.test(html)&&/a\.download='riwaa-backup-/.test(html)],
 ['restore validates schema/version and limits import size',/obj\.schema!=='riwaa-backup'/.test(html)&&/obj\.version!==1/.test(html)&&/2\*1024\*1024/.test(html)],
 ['restore only accepts whitelisted data keys',/var backupKeys=\[/.test(html)&&/backupKeys\.filter/.test(html)],
 ['favorites and notes merge without unlimited growth',/current\.concat\(incoming\)\.slice\(-2000\)/.test(html)],
 ['restore asks confirmation before applying data',/confirm\('سيتم دمج البيانات المستوردة/.test(html)],
 ['restore refreshes favorites, notes, notification settings and local displays',/riwaaDrawFavs\(\);drawNotes\(\);drawNotify\(\)/.test(html)&&/renderKhatma/.test(html)&&/updateSakina/.test(html)],
 ['service worker version bumped',/const V='riwaa-v9'/.test(sw)],
 ['service worker shell pre-caches app and icon assets',/const SHELL=\[/.test(sw)&&/icon-maskable-512\.png/.test(sw)],
 ['cross-origin content is not cached',/u\.origin!==self\.location\.origin/.test(sw)],
 ['audio and range requests bypass caching',/r\.headers\.has\('range'\)/.test(sw)&&/mp3\|ogg\|m4a\|wav\|aac/.test(sw)],
 ['offline navigation falls back to cached app entry',/r\.mode==='navigate'/.test(sw)&&/caches\.match\('\.\/index\.html'\)/.test(sw)],
 ['same-origin resources use cache-first with background refresh',/if\(cached\)\{e\.waitUntil\(fetch\(r\)/.test(sw)&&/return cached/.test(sw)],
 ['SW install tolerates unavailable shell resources',/SHELL\.map\(u=>c\.add\(u\)\.catch\(\(\)=>\{\}\)\)/.test(sw)]
];let fails=0;tests.forEach(([name,ok])=>{try{assert.ok(ok,name);console.log('PASS',name)}catch(e){fails++;console.error('FAIL',name)}});console.log(`${tests.length-fails}/${tests.length} Phase 6 checks passed`);process.exit(fails?1:0);
