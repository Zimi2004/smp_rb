/*
 * СМП РБ — PWA offline service worker.
 * Build production Web with:
 *   flutter build web --release --web-content-hash
 * Flutter 3.50.x precache_manifest.json format:
 *   { "version": 1, "entries": [{ "url": "...", ... }] }
 */

const CACHE_PREFIX = 'smp-rb-pwa-';
const CACHE_NAME = 'smp-rb-pwa-v6';

const APP_SHELL = [
  './',
  './index.html',
  './flutter_bootstrap.js',
  // Keep Flutter's CanvasKit renderer local; it otherwise defaults to gstatic.
  './canvaskit/canvaskit.js',
  './canvaskit/canvaskit.wasm',
  './manifest.json',
  './favicon.png',
  './icons/Icon-192.png',
  './icons/Icon-512.png',
  './icons/Icon-maskable-192.png',
  './icons/Icon-maskable-512.png',
];

// Cropper.js is an optional external dependency during installation.
// If the CDN is unavailable, the application shell must still install.
// A successful first online load can populate these entries for offline use.
const EXTERNAL_ASSETS = [
  'https://cdnjs.cloudflare.com/ajax/libs/cropperjs/1.6.2/cropper.css',
  'https://cdnjs.cloudflare.com/ajax/libs/cropperjs/1.6.2/cropper.min.js',
];

async function cacheExternalAsset(cache, url) {
  const request = new Request(url, { mode: 'no-cors', credentials: 'omit' });
  const response = await fetch(request);
  if (response.type === 'opaque' || response.ok) {
    await cache.put(request, response);
    return true;
  }
  throw new Error('HTTP error while caching external asset: ' + url);
}

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE_NAME);

    const manifestResponse = await fetch('./precache_manifest.json', {
      cache: 'no-store',
    });
    if (!manifestResponse.ok) {
      throw new Error(
        'precache_manifest.json is missing. Build with --web-content-hash.',
      );
    }

    const manifest = await manifestResponse.json();

    // Flutter 3.50.x uses an object with an "entries" array,
    // not an array at the root of the JSON document.
    if (
      !manifest ||
      typeof manifest !== 'object' ||
      !Array.isArray(manifest.entries) ||
      manifest.entries.length === 0
    ) {
      throw new Error(
        'Invalid Flutter precache manifest: expected a non-empty entries array.',
      );
    }

    const generatedAssets = manifest.entries
      .map((entry) => entry && entry.url)
      .filter((url) => typeof url === 'string' && url.length > 0)
      .filter((url) => !/^https?:\/\//i.test(url))
      .map((url) => new URL(url, self.registration.scope))
      .filter((url) => url.origin === self.location.origin)
      .map((url) => url.href);

    if (generatedAssets.length === 0) {
      throw new Error('Flutter precache manifest contains no local assets.');
    }

    // Cache resources one at a time. Safari can fail a large cache.addAll()
    // batch as a single atomic operation; sequential requests avoid that
    // all-or-nothing failure while still requiring every Flutter asset.
    const shellAssets = [...new Set([
      ...APP_SHELL.map((url) => new URL(url, self.registration.scope).href),
      new URL('./precache_manifest.json', self.registration.scope).href,
    ])];

    for (const assetUrl of shellAssets) {
      const response = await fetch(assetUrl, { cache: 'reload' });
      if (!response.ok) {
        throw new Error('Required app-shell asset failed: ' + assetUrl +
          ' (HTTP ' + response.status + ')');
      }
      await cache.put(assetUrl, response);
    }

    const uniqueGeneratedAssets = [...new Set(generatedAssets)];
    let cachedCount = 0;
    for (const assetUrl of uniqueGeneratedAssets) {
      const response = await fetch(assetUrl, { cache: 'reload' });
      if (!response.ok) {
        throw new Error('Required Flutter asset failed: ' + assetUrl +
          ' (HTTP ' + response.status + ')');
      }
      await cache.put(assetUrl, response);
      cachedCount += 1;
    }

    console.info('[СМП РБ] Offline cache installed:', {
      shellAssets: shellAssets.length,
      flutterAssets: cachedCount,
    });

    // CDN assets are useful but must never prevent the core app from installing.
    await Promise.all(EXTERNAL_ASSETS.map(async (url) => {
      try {
        await cacheExternalAsset(cache, url);
      } catch (error) {
        console.warn('[СМП РБ] Optional offline asset was not cached:', url, error);
      }
    }));

    // Do not call skipWaiting(): don't replace an app during an active session.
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
