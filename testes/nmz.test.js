// اختبار مزامنة المؤذن الأصلي وقرار نمط التشغيل (بواجهة Plugin وهمية)
const fs=require('fs'),assert=require('assert');
const html=fs.readFileSync(__dirname+'/../index.html','utf8');
const m=html.match(/\/\* NMZ-BEGIN \*\/([\s\S]*?)\/\* NMZ-END \*\//);assert(m,'bloc NMZ introuvable');
function env(MZ,sel){
  const els={muez:{value:sel},muezn:{textContent:''}};const calls=[];let resolvers=[];
  const RA={setMuezzin:(o)=>{calls.push(o);return new Promise((res,rej)=>resolvers.push({res,rej}))},stopAdhan:()=>Promise.resolve()};
  const api=new Function('RA','MZ','$',m[1]+';return {nmz,adhanMode,nstop,NMZ}')(RA,MZ,k=>els[k]);
  return{els,calls,resolvers,api,RA};
}
const MZ=[{name:'A',url:'https://x.co/a.mp3'},{name:'B',url:'https://x.co/b.mp3'},{name:'C',url:'http://insecure/c.mp3'}];
const tests=[];function t(n,f){tests.push([n,f])}
t('يرسل المؤذن المختار مرة واحدة فقط ولا يكرّر أثناء التنزيل',()=>{
  const e=env(MZ,'B');e.api.nmz();e.api.nmz();e.api.nmz();assert.strictEqual(e.calls.length,1);assert.strictEqual(e.calls[0].url,'https://x.co/b.mp3')});
t('بعد النجاح لا يعيد التنزيل لنفس المؤذن، وتظهر رسالة النجاح',async()=>{
  const e=env(MZ,'A');e.api.nmz();e.resolvers[0].res({status:'downloaded'});await Promise.resolve();await Promise.resolve();
  assert(/✓/.test(e.els.muezn.textContent));e.api.nmz();assert.strictEqual(e.calls.length,1)});
t('عند الفشل: رسالة صريحة، ويُسمح بإعادة المحاولة لاحقاً',async()=>{
  const e=env(MZ,'A');e.api.nmz();e.resolvers[0].res({status:'error',message:'http-404'});await Promise.resolve();await Promise.resolve();
  assert(/المضمَّن/.test(e.els.muezn.textContent));e.api.nmz();assert.strictEqual(e.calls.length,2)});
t('تغيّر الاختيار أثناء التنزيل: يُنزَّل المؤذن الجديد بعد انتهاء الأول',async()=>{
  const e=env(MZ,'A');e.api.nmz();e.els.muez.value='B';e.resolvers[0].res({status:'downloaded'});await Promise.resolve();await Promise.resolve();
  assert.strictEqual(e.calls.length,2);assert.strictEqual(e.calls[1].url,'https://x.co/b.mp3')});
t('روابط غير https لا تُرسل أبداً',()=>{const e=env(MZ,'C');e.api.nmz();assert.strictEqual(e.calls.length,0)});
t('adhanMode: يشغّل الأصلي → playing | أصلي متاح لكنه متوقف → manual (لا تشغيل مزدوج) | APK قديم → js',()=>{
  const e=env(MZ,'A'),f=e.api.adhanMode;
  assert.strictEqual(f({native:true,playing:true}),'playing');assert.strictEqual(f({native:true,playing:false}),'manual');
  assert.strictEqual(f(undefined),'js');assert.strictEqual(f({}),'js')});
t('nstop لا يرمي خطأ حتى لو رفض الـ Plugin الطلب',()=>{const e=env(MZ,'A');e.RA.stopAdhan=()=>Promise.reject(new Error('not implemented'));e.api.nstop()});
(async()=>{let ok=0;for(const [n,f] of tests){try{await f();ok++;console.log('  ✔',n)}catch(x){console.log('  ✘',n,'\n     ',x.message);process.exitCode=1}}
  console.log(ok+'/'+tests.length+' tests NMZ réussis')})();
