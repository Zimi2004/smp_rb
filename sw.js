// МЕНЯЙ ВЕРСИЮ (v1.2, v1.3 и т.д.) ПЕРЕД КАЖДОЙ НОВОЙ СБОРКОЙ!
const CACHE_NAME = 'smp-rb-offline-v1.2';

const CORE_ASSETS = [
  './',
  './index.html',
  './main.dart.js',
  './flutter_bootstrap.js',
  './manifest.json',
  './favicon.png',
  './icons/Icon-192.png',
  './icons/Icon-512.png',
];

// Установка: сразу кэшируем базовые файлы и активируем новый Service Worker без ожидания
self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => {
      return cache.addAll(CORE_ASSETS).catch(() => {});
    })
  );
});

// Активация: удаляем все старые версии кэша (v1.1 и т.д.)
self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) => {
      return Promise.all(
        keys
          .filter((key) => key !== CACHE_NAME)
          .map((key) => caches.delete(key))
      );
    }).then(() => self.clients.claim())
  );
});

// Перехват запросов:
// 1. Если есть интернет — берём свежий файл с сервера и обновляем кэш (Network-First).
// 2. Если интернета нет (на вызове, в подвале, в пути) — мгновенно отдаём из кэша телефона.
self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') return;

  event.respondWith(
    fetch(event.request)
      .then((networkResponse) => {
        if (networkResponse && networkResponse.status === 200) {
          const responseClone = networkResponse.clone();
          caches.open(CACHE_NAME).then((cache) => {
            cache.put(event.request, responseClone);
          });
        }
        return networkResponse;
      })
      .catch(() => {
        return caches.match(event.request).then((cachedResponse) => {
          return cachedResponse || caches.match('./index.html');
        });
      })
  );
});
