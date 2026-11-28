// Friday section smoke tests and date helper checks; UI/device rendering needs manual browser testing.
const fs=require('fs'),assert=require('assert');
const html=fs.readFileSync(__dirname+'/../index.html','utf8');
const itemsMatch=html.match(/var FRI_ITEMS=(\[[\s\S]*?\]);/);assert(itemsMatch,'FRI_ITEMS not found');
const items=eval(itemsMatch[1]);
const dateMatch=html.match(/function friTargetDate\(base\)\{[\s\S]*?\}/);assert(dateMatch,'Friday date function not found');
const friTargetDate=new Function(dateMatch[0]+';return friTargetDate')();
const tests=[];function t(n,f){tests.push([n,f])}
t('Friday checklist has 8 unique, non-empty items',()=>{assert.strictEqual(items.length,8);assert.strictEqual(new Set(items.map(x=>x.id)).size,8);items.forEach(x=>assert(x.label.trim().length>0))});
t('Saturday preview chooses the next Friday',()=>{const d=friTargetDate(new Date(2026,10,28));assert.strictEqual(d.getDay(),5);assert.strictEqual(d.getDate(),4);assert.strictEqual(d.getMonth(),11)});
t('Friday itself remains the selected date',()=>{const d=friTargetDate(new Date(2026,11,4));assert.strictEqual(d.getDay(),5);assert.strictEqual(d.getDate(),4);assert.strictEqual(d.getMonth(),11)});
t('Friday page and navigation are wired in the app',()=>{assert(/id="friday"/.test(html));assert(/data-t="friday"/.test(html));assert(/fri-checklist/.test(html));assert(/fri-kahf/.test(html));assert(/openS\(17\)/.test(html))});
t('Friday counters and checkboxes are persisted locally',()=>{assert(/sv\('friDone',all\)/.test(html));assert(/sv\('friSalawat-'\+k,count\)/.test(html));assert(/friDoneLoad/.test(html))});
(async()=>{let ok=0;for(const[n,f]of tests){try{await f();ok++;console.log('  ✔',n)}catch(e){console.log('  ✘',n,'\n     ',e.message);process.exitCode=1}}console.log(ok+'/'+tests.length+' Friday tests passed')})();
