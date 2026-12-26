// Offline spelen. De pagina zelf komt altijd eerst van het net, dus een nieuwe versie is er meteen.
const BAK = 'versteen-1';
const VAST = ['/fonts/rubik.woff2', '/fonts/bungee.woff2', '/js/lib/three.module.min.js', '/manifest.webmanifest', '/icoon-192.png'];

async function bewaar(html) {
  const bak = await caches.open(BAK), nodig = new Set(VAST.map(p => new URL(p, location.origin).href));
  for (const m of html.matchAll(/"(?:\.\/)?((?:css|js)\/[^"]+)"/g)) nodig.add(new URL('/' + m[1], location.origin).href);
  const heb = new Set((await bak.keys()).map(r => r.url));
  await Promise.all([...nodig].filter(u => !heb.has(u)).map(u => bak.add(u)));
  // pas als alles binnen is: nieuwe pagina bewaren en oude versies opruimen
  await bak.put('/', new Response(html, { headers: { 'Content-Type': 'text/html; charset=utf-8' } }));
  for (const u of heb) if (!nodig.has(u) && new URL(u).pathname !== '/') await bak.delete(u);
}
self.addEventListener('install', e => e.waitUntil(fetch('/', { cache: 'no-store' }).then(r => { if (!r.ok) throw new Error(r.status); return r.text(); }).then(bewaar).then(() => self.skipWaiting())));
self.addEventListener('activate', e => e.waitUntil((async () => { for (const k of await caches.keys()) if (k !== BAK) await caches.delete(k); await self.clients.claim(); })()));
self.addEventListener('fetch', e => {
  const u = new URL(e.request.url);
  if (e.request.method !== 'GET' || u.origin !== location.origin || u.pathname === '/api.php') return;
  if (e.request.mode === 'navigate') {
    if (u.pathname !== '/' && u.pathname !== '/index.php') return;
    e.respondWith((async () => {
      const c = new AbortController(), t = setTimeout(() => c.abort(), 5000);
      try {
        const r = await fetch('/', { cache: 'no-store', signal: c.signal });
        if (!r.ok) throw new Error(r.status);
        e.waitUntil(r.clone().text().then(bewaar).catch(() => {}));
        return r;
      } catch { return (await caches.match('/')) || Response.error(); } finally { clearTimeout(t); }
    })());
    return;
  }
  e.respondWith(caches.match(e.request).then(r => r || fetch(e.request)));
});
