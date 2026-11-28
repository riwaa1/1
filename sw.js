const V='riwaa-v9';
const SHELL=[
  './','./index.html','./manifest.json',
  './icon-192.png','./icon-512.png',
  './icon-maskable-192.png','./icon-maskable-512.png'
];
// Install resiliently: one missing resource must not abort the whole shell cache.
self.addEventListener('install',e=>{e.waitUntil(caches.open(V).then(c=>Promise.all(SHELL.map(u=>c.add(u).catch(()=>{})))).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==V).map(x=>caches.delete(x)))).then(()=>self.clients.claim()))});
self.addEventListener('fetch',e=>{
  const r=e.request;if(r.method!=='GET')return;
  const u=new URL(r.url);
  // Do not cache third-party content, streams, audio, video or byte-range requests.
  if(u.origin!==self.location.origin||r.destination==='audio'||r.destination==='video'||r.headers.has('range')||/\.(mp3|ogg|m4a|wav|aac)$/i.test(u.pathname))return;
  if(r.mode==='navigate'){
    e.respondWith(fetch(r).then(res=>{if(res&&res.status===200){const cp=res.clone();caches.open(V).then(c=>c.put(r,cp)).catch(()=>{})}return res}).catch(()=>caches.match(r).then(m=>m||caches.match('./index.html').then(x=>x||caches.match('./')))));
    return;
  }
  // Cache-first for same-origin app resources. Fresh responses update the cache;
  // offline requests can use previously cached content without touching APIs.
  e.respondWith(caches.match(r).then(cached=>{
    if(cached){e.waitUntil(fetch(r).then(res=>{if(res&&res.status===200){const cp=res.clone();return caches.open(V).then(c=>c.put(r,cp))}}).catch(()=>{}));return cached}
    return fetch(r).then(res=>{if(res&&res.status===200){const cp=res.clone();caches.open(V).then(c=>c.put(r,cp)).catch(()=>{})}return res}).catch(()=>undefined);
  }));
});
self.addEventListener('notificationclick',e=>{e.notification.close();e.waitUntil(clients.matchAll({type:'window'}).then(l=>l.length?l[0].focus():clients.openWindow('./')))});
