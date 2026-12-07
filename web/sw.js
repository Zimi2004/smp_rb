/*
 * СМП РБ — PWA offline service worker.
 * Build production Web with:
 *   flutter build web --release --web-content-hash
 * The build creates precache_manifest.json, which is used to precache
 * the complete Flutter application bundle and declared assets.
 */

const CACHE_PREFIX = 'smp-rb-pwa-';
const CACHE_NAME = 'smp-rb-pwa-v2';

const APP_SHELL = [
  './',
  './index.html',
  './flutter_bootstrap.js',
  './manifest.json',
  './favicon.png',
  './icons/Icon-192.png',
  './icons/Icon-512.png',
  './icons/Icon-maskable-192.png',
  './icons/Icon-maskable-512.png',
];

// image_cropper 8.x requires Cropper.js on Web.
// Cache the exact version used by the app so ECG image cropping can
// continue to work after the first successful online load.
const EXTERNAL_ASSETS = [
  'https://cdnjs.cloudflare.com/ajax/libs/cropperjs/1.6.2/cropper.css',
  'https://cdnjs.cloudflare.com/ajax/libs/cropperjs/1.6.2/cropper.min.js',
];

async function cacheExternalAsset(cache, url) {
  const request = new Request(url, { mode: 'no-cors', credentials: 'omit' });
  const response = await fetch(request);
  // Opaque responses are expected for cross-origin no-cors assets.
  if (response.type === 'opaque' || response.ok) {
    await cache.put(request, response);
  } else {
    throw new Error('Failed to cache external asset: ' + url);
  }
}

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE_NAME);

    // The release build must contain this manifest. It lists Flutter's
    // content-hashed entrypoints and every declared app asset.
    const manifestResponse = await fetch('./precache_manifest.json', {
      cache: 'no-store',
    });
    if (!manifestResponse.ok) {
      throw new Error(
        'precache_manifest.json is missing. Build with --web-content-hash.',
      );
    }

    const manifest = await manifestResponse.json();
    if (!Array.isArray(manifest) || manifest.length === 0) {
      throw new Error('Flutter precache manifest is empty or invalid.');
    }

    const generatedAssets = manifest
      .map((entry) => entry && entry.url)
      .filter((url) => typeof url === 'string' && url.length > 0)
      .filter((url) => !/^https?:\/\//i.test(url))
      .map((url) => new URL(url, self.registration.scope).href)
      .filter((url) => new URL(url).origin === self.location.origin);

    await cache.addAll([
      ...APP_SHELL,
      './precache_manifest.json',
      ...generatedAssets,
    ]);

    // Keep the image cropper usable offline as well.
    await Promise.all(
      EXTERNAL_ASSETS.map((url) => cacheExternalAsset(cache, url)),
    );

    // Do not call skipWaiting(): an already-open old app must not be
    // switched to a new worker halfway through a work session.
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(
      keys
        .filter((key) => key.startsWith(CACHE_PREFIX) && key !== CACHE_NAME)
        .map((key) => caches.delete(key)),
    );
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET' || request.headers.has('range')) return;

  const url = new URL(request.url);

  // Only the explicitly approved Cropper.js files are cached cross-origin.
  if (url.origin !== self.location.origin) {
    if (!EXTERNAL_ASSETS.includes(url.href)) return;

    event.respondWith((async () => {
      const cache = await caches.open(CACHE_NAME);
      const cached = await cache.match(request);
      if (cached) return cached;

      try {
        const response = await fetch(request);
        if (response.type === 'opaque' || response.ok) {
          await cache.put(request, response.clone());
        }
        return response;
      } catch (_) {
        return new Response('Offline resource unavailable', {
          status: 503,
          statusText: 'Offline',
        });
      }
    })());
    return;
  }

  // HTML navigations use network-first so users receive a new app shell
  // when online, while an already cached shell remains available offline.
  if (request.mode === 'navigate') {
    event.respondWith((async () => {
      const cache = await caches.open(CACHE_NAME);
      try {
        const response = await fetch(request);
        if (response && response.ok) {
          await cache.put('./index.html', response.clone());
        }
        return response;
      } catch (_) {
        return (await cache.match('./index.html')) ||
          (await cache.match('./'));
      }
    })());
    return;
  }

  // Flutter entrypoints and assets are precached. Cache-first keeps the
  // app responsive and allows every screen to work without connectivity.
  event.respondWith((async () => {
    const cache = await caches.open(CACHE_NAME);
    const cached = await cache.match(request);
    if (cached) return cached;

    try {
      const response = await fetch(request);
      if (response && response.ok && response.type === 'basic') {
        await cache.put(request, response.clone());
      }
      return response;
    } catch (_) {
      return new Response('Offline resource unavailable', {
        status: 503,
        statusText: 'Offline',
      });
    }
  })());
});
