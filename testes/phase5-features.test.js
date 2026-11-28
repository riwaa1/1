const fs=require('fs'),assert=require('assert');const html=fs.readFileSync('index.html','utf8');
const tests=[
 ['new features section exists and is reachable from home',/id="riwaa-tools"/.test(html)&&/id="tools-open"/.test(html)&&/tab\('riwaa-tools'\)/.test(html)],
 ['internal search control and live search are wired',/id="riwaa-search"/.test(html)&&/oninput=function\(\)\{search\(this\.value\)\}/.test(html)&&/function search\(q\)/.test(html)],
 ['search includes Quran verses, Azkar and hadith',/Q\.forEach\(function\(s,si\)/.test(html)&&/Object\.keys\(AD\|\|\{\}\)/.test(html)&&/\(H\|\|\[\]\)\.forEach/.test(html)],
 ['unified favorites storage exists',/riwaa\.favorites/.test(html)&&/function riwaaSaveFav/.test(html)&&/function riwaaDrawFavs/.test(html)],
 ['Quran selected verse can be saved to favorites',/id="fav-ayah"/.test(html)&&/type:'ayah'/.test(html)],
 ['hadith favorites control and source are supported',/id="hadith-fav"/.test(html)&&/source:H\[ix\]\[1\]/.test(html)],
 ['favorites can be removed from list',/FAV\.splice\(FAV\.length-1-rev,1\)/.test(html)],
 ['personal notes save locally with date',/riwaa\.notes/.test(html)&&/toLocaleString\('ar-DZ'\)/.test(html)&&/riwaa-note-save/.test(html)],
 ['notification preferences are stored independently',/riwaa\.notify\.preferences/.test(html)&&/prefDefs/.test(html)&&/sv\('riwaa\.notify\.preferences',NP\)/.test(html)],
 ['notification page clearly avoids claiming unimplemented schedules',/لا ينشئ جدولاً جديداً ما لم تكن آلية التنبيه الحالية تدعمها/.test(html)],
 ['tranquility mode has verse and links',/id="riwaa-sakina"/.test(html)&&/id="sakina-verse"/.test(html)&&/id="sakina-quran"/.test(html)&&/id="sakina-azkar"/.test(html)],
 ['tranquility verse persists across reloads',/riwaa\.sakina\.verse/.test(html)&&/function updateSakina\(\)/.test(html)],
 ['favorites and notes use safe text rendering for stored content',/body.textContent=item.text/.test(html)&&/p.textContent=note.text/.test(html)],
 ['service worker cache version bumped',/const V='riwaa-v9'/.test(fs.readFileSync('sw.js','utf8'))]
];let failures=0;tests.forEach(([name,ok])=>{try{assert.ok(ok,name);console.log('PASS',name)}catch(e){failures++;console.error('FAIL',name)}});console.log(`${tests.length-failures}/${tests.length} phase5 checks passed`);process.exit(failures?1:0);
