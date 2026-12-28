const CACHE_NAME = 'ljs-shawarma-v14';
const PRECACHE = ['./', './index.html', './manifest.webmanifest', './icons/icon-192.png', './icons/icon-512.png', './icons/maskable-512.png'];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(PRECACHE)).then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter((k) => k !== CACHE_NAME).map((k) => caches.delete(k)));

    // Tabs that were open under the previous service worker may still be showing
    // an older (even broken) cached page. Reload them once the new worker takes over.
    let oldClients = [];
    try { oldClients = await self.clients.matchAll({ type: 'window' }); } catch (e) {}

    await self.clients.claim();

    await Promise.all(oldClients.map((client) => {
      try {
        if (typeof client.navigate !== 'function') return Promise.resolve();
        const u = new URL(client.url);
        if (u.origin !== self.location.origin) return Promise.resolve();
        u.searchParams.set('sw', CACHE_NAME.replace(/\D+/g, '') || '1');
        return client.navigate(u.href).catch(() => {});
      } catch (e) {
        return Promise.resolve();
      }
    }));
  })());
});

function isHtmlRequest(request) {
  if (request.mode === 'navigate') return true;
  const accept = request.headers.get('accept') || '';
  if (accept.indexOf('text/html') !== -1) return true;
  const url = new URL(request.url);
  return url.pathname === '/' || url.pathname === '/index.html';
}

self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') return;
  const url = new URL(event.request.url);
  if (url.origin !== self.location.origin) return;
  if (url.pathname.indexOf('/api/') === 0) return;

  // HTML: network-first so new deploys show up immediately; cache is only an offline fallback.
  if (isHtmlRequest(event.request)) {
    event.respondWith(
      fetch(event.request, { cache: 'no-store' }).then((response) => {
        if (response && response.status === 200 && response.type === 'basic') {
          const copy = response.clone();
          caches.open(CACHE_NAME).then((cache) => cache.put('./index.html', copy)).catch(() => {});
        }
        return response;
      }).catch(() => caches.match('./index.html').then((cached) => cached || caches.match('./')))
    );
    return;
  }

  // Other same-origin files (manifest): serve from cache and refresh in the background.
  event.respondWith(
    caches.match(event.request).then((cached) => {
      const fetchPromise = fetch(event.request).then((response) => {
        if (response && response.status === 200 && response.type === 'basic') {
          const copy = response.clone();
          caches.open(CACHE_NAME).then((cache) => cache.put(event.request, copy)).catch(() => {});
        }
        return response;
      }).catch(() => cached);
      return cached || fetchPromise;
    })
  );
});
