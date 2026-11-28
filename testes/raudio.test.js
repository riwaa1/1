// اختبار منطق مشغّل الأذان (RAudio) بعنصر صوت وهمي ومؤقّتات وهمية — لا يستبدل الاختبار على جهاز حقيقي
const fs=require('fs'),assert=require('assert');
const html=fs.readFileSync(__dirname+'/../index.html','utf8');
const m=html.match(/\/\* RAUDIO-BEGIN \*\/([\s\S]*?)\/\* RAUDIO-END \*\//);
assert(m,'RAudio block not found');
let now=0,timers=[],tid=0;
const fake={setTimeout:(f,ms)=>{timers.push({id:++tid,at:now+ms,f});return tid},clearTimeout:id=>{timers=timers.filter(t=>t.id!==id)}};
function advance(ms){now+=ms;let t;while((t=timers.filter(x=>x.at<=now).sort((a,b)=>a.at-b.at)[0])){timers=timers.filter(x=>x!==t);t.f()}}
const created=[];
class FakeAudio{
  constructor(){this.currentTime=0;this.paused=true;this._src='';this.history=[];this.rejectPlay=false;this.playCalls=0;created.push(this)}
  set src(v){this._src=v;if(v)this.history.push(v)} get src(){return this._src}
  play(){this.playCalls++;this.paused=false;return this.rejectPlay?Promise.reject(new Error('blocked')):Promise.resolve()}
  pause(){this.paused=true} load(){} removeAttribute(k){if(k==='src')this._src=''}
}
function fresh(){created.length=0;timers=[];now=0;
  return new Function('Audio','setTimeout','clearTimeout',m[1]+';return RAudio;')(FakeAudio,fake.setTimeout,fake.clearTimeout)}
const U1='https://cdn.example/muezzin-A.mp3',tests=[];
function t(n,f){tests.push([n,f])}
function rec(){const ev=[];return{ev,cb:(s)=>ev.push(s)}}

t('lecture normale: loading → playing → ended, un seul élément Audio',()=>{
  const R=fresh(),r=rec();R.play({name:'A',url:U1},r.cb);
  const el=created[0];assert.deepStrictEqual(r.ev,['loading']);
  el.oncanplay();assert.strictEqual(el.playCalls,1);el.onplaying();el.onended();
  assert.deepStrictEqual(r.ev,['loading','playing','ended']);assert.strictEqual(R.active(),false);
  assert.strictEqual(created.length,1);assert.strictEqual(el.src,'');
});
t('nouvelle lecture: l\'ancien lecteur est arrêté d\'abord, et ses événements tardifs sont ignorés',()=>{
  const R=fresh(),r1=rec(),r2=rec();R.play({name:'A',url:U1},r1.cb);const el=created[0];el.oncanplay();el.onplaying();
  const staleEnded=el.onended,staleErr=el.onerror;
  R.play({name:'B',url:'https://cdn.example/muezzin-B.mp3'},r2.cb);
  assert.strictEqual(created.length,1,'jamais deux lecteurs');
  staleEnded();staleErr();                       // événements de l'ancienne session
  assert.deepStrictEqual(r2.ev,['loading']);assert.strictEqual(R.active(),true);
  assert(!r1.ev.includes('ended'));
});
t('coupure réseau: réessaie le MÊME fichier (jamais un autre muezzin) puis signale error',()=>{
  const R=fresh(),r=rec();R.play({name:'A',url:U1},r.cb);const el=created[0];
  el.oncanplay();el.onplaying();el.currentTime=40;el.ontimeupdate();
  el.onerror();el.onerror();el.onerror();
  assert.strictEqual(r.ev[r.ev.length-1],'error');
  assert(el.history.length===3&&el.history.every(u=>u===U1),'tous les essais sur le même URL: '+el.history);
  assert.strictEqual(R.active(),false);
});
t('reprise après erreur: continue à la position où le son s\'est arrêté',()=>{
  const R=fresh(),r=rec();R.play({name:'A',url:U1},r.cb);const el=created[0];
  el.oncanplay();el.onplaying();el.currentTime=40;el.ontimeupdate();el.onerror();el.onerror();el.onerror();
  const r2=rec();R.play({name:'A',url:U1},r2.cb,{resume:true});el.oncanplay();
  assert.strictEqual(el.currentTime,40);
});
t('lecture ordinaire (sans resume) repart de zéro',()=>{
  const R=fresh(),r=rec();R.play({name:'A',url:U1},r.cb);const el=created[0];
  el.oncanplay();el.onplaying();el.currentTime=40;el.ontimeupdate();el.onerror();el.onerror();el.onerror();
  R.play({name:'A',url:U1},rec().cb);el.currentTime=0;el.oncanplay();assert.strictEqual(el.currentTime,0);
});
t('blocage au chargement (aucun canplay): 3 essais puis error après les délais',()=>{
  const R=fresh(),r=rec();R.play({name:'A',url:U1},r.cb);const el=created[0];
  advance(20000);advance(20000);advance(20000);
  assert.strictEqual(r.ev[r.ev.length-1],'error');assert.strictEqual(el.history.length,3);
});
t('micro-coupure < 15 s puis reprise: aucune relance',()=>{
  const R=fresh(),r=rec();R.play({name:'A',url:U1},r.cb);const el=created[0];
  el.oncanplay();el.onplaying();el.onwaiting();advance(8000);el.onplaying();advance(60000);
  assert.strictEqual(el.history.length,1);assert.strictEqual(R.active(),true);
});
t('blocage prolongé (> 15 s) en cours de lecture: relance le même fichier',()=>{
  const R=fresh(),r=rec();R.play({name:'A',url:U1},r.cb);const el=created[0];
  el.oncanplay();el.onplaying();el.currentTime=12;el.ontimeupdate();el.onwaiting();advance(15000);
  assert.strictEqual(el.history.length,2);assert.strictEqual(el.history[1],U1);
  el.oncanplay();assert.strictEqual(el.currentTime,12);
});
t('autoplay refusé par le WebView: état blocked (le bouton ▶ s\'affiche)',async()=>{
  const R=fresh(),r=rec();R.play({name:'A',url:U1},r.cb);const el=created[0];el.rejectPlay=true;el.oncanplay();
  await Promise.resolve();await Promise.resolve();
  assert.strictEqual(r.ev[r.ev.length-1],'blocked');assert.strictEqual(R.active(),false);
});
t('stop(): libère la ressource, ignore tout événement ultérieur',()=>{
  const R=fresh(),r=rec();R.play({name:'A',url:U1},r.cb);const el=created[0];el.oncanplay();el.onplaying();
  const late=el.onended;R.stop();
  assert.strictEqual(R.active(),false);assert.strictEqual(el.src,'');assert.strictEqual(el.paused,true);
  late&&late();advance(120000);assert.deepStrictEqual(r.ev,['loading','playing']);
});
(async()=>{let ok=0;for(const [n,f] of tests){try{await f();ok++;console.log('  ✔',n)}catch(e){console.log('  ✘',n,'\n     ',e.message);process.exitCode=1}}
  console.log(ok+'/'+tests.length+' tests RAudio réussis')})();
