// Replaces Flutter's service worker in dist/.
// Flutter's service worker caches a whole build, and an old one can leave a phone
// stuck on a stale app (this is what happened on 29 Nov). Nothing registers this
// file any more; it exists so that a browser still holding an older service worker
// picks this up on its next update check, then removes itself and its caches.
self.addEventListener('install', function () { self.skipWaiting(); });
self.addEventListener('activate', function (event) {
  event.waitUntil((async function () {
    try {
      var keys = await caches.keys();
      await Promise.all(keys.map(function (k) { return caches.delete(k); }));
    } catch (e) {}
    try { await self.registration.unregister(); } catch (e) {}
    try { await self.clients.claim(); } catch (e) {}
  })());
});
