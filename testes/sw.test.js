// اختبار ملفات PWA: وجود الملفات المُخزَّنة، ومرونة التثبيت، وتجاوز الصوت، والرجوع دون إنترنت
const fs=require('fs'),assert=require('assert'),root=__dirname+'/..';
const code=fs.readFileSync(root+'/sw.js','utf8'),man=JSON.parse(fs.readFileSync(root+'/manifest.json','utf8'));
const L={},store={};let waited=null,skipped=false;
const caches={open:async()=>({add:async u=>{if(u==='./missing.html')throw new Error('404');store[u]=1},put:async()=>{}}),
  keys:async()=>[],delete:async()=>true,match:async k=>(k==='./index.html'?'CACHED_INDEX':undefined)};
const selfMock={location:{origin:'https://u.github.io'},addEventListener:(n,f)=>{L[n]=f},skipWaiting:()=>{skipped=true},clients:{claim:()=>{}}};
function load(c){new Function('self','caches','fetch','URL','clients',c)(selfMock,caches,async()=>{throw new Error('offline')},URL,{})}
const req=(o)=>Object.assign({method:'GET',url:'https://u.github.io/app/index.html',destination:'document',mode:'navigate',headers:{has:()=>false}},o);
const run=(r)=>{const e={request:r,p:null,respondWith(p){this.p=p}};L.fetch(e);return e};
const tests=[];function t(n,f){tests.push([n,f])}
t('chaque fichier du SHELL existe dans le dépôt',()=>{
  const shell=eval(code.match(/const SHELL=(\[[^\]]*\])/)[1]);
  shell.forEach(u=>{const f=u==='./'?'index.html':u.slice(2);assert(fs.existsSync(root+'/'+f),'fichier manquant: '+f)})});
t('manifest.start_url pointe vers un fichier existant',()=>{
  const f=man.start_url==='./'?'index.html':man.start_url.replace('./','');assert(fs.existsSync(root+'/'+f),man.start_url)});
t('manifest: tous les fichiers d’icônes déclarés existent',()=>{
  man.icons.forEach(i=>assert(fs.existsSync(root+'/'+i.src),'icon missing: '+i.src));
});
t('shell: pré-cache les icônes maskable',()=>{
  const shell=eval(code.match(/const SHELL=(\[[^\]]*\])/)[1]);
  assert(shell.includes('./icon-maskable-192.png'));
  assert(shell.includes('./icon-maskable-512.png'));
});
t('aucune référence à noor-app.html dans sw.js ni manifest.json',()=>{
  assert(!/noor-app/.test(code));assert(!/noor-app/.test(JSON.stringify(man)))});
t('install: un fichier introuvable ne fait pas échouer le Service Worker',async()=>{
  load(code.replace("'./icon-512.png'","'./missing.html'"));const e={waitUntil:p=>{waited=p}};L.install(e);await waited;assert(skipped)});
t('le son (audio/Range/.mp3) ne passe pas par le Service Worker',()=>{
  load(code);
  assert.strictEqual(run(req({url:'https://x.supabase.co/storage/a.mp3',destination:'audio'})).p,null);
  assert.strictEqual(run(req({url:'https://everyayah.com/data/x/001001.mp3',destination:''})).p,null);
  assert.strictEqual(run(req({destination:'',headers:{has:k=>k==='range'}})).p,null)});
t('navigation sans réseau: renvoie index.html du cache',async()=>{
  load(code);const e=run(req());assert(e.p);assert.strictEqual(await e.p,'CACHED_INDEX')});
(async()=>{let ok=0;for(const [n,f] of tests){try{await f();ok++;console.log('  ✔',n)}catch(e){console.log('  ✘',n,'\n     ',e.message);process.exitCode=1}}
  console.log(ok+'/'+tests.length+' tests PWA réussis')})();
