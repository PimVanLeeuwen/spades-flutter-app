// Opens the app from the device, with or without a connection.
//
// tool/prepare_offline.dart fills in the two constants after every build. A new
// build changes this file, so the browser installs it as a new version next to
// the old one. That version takes over once the app has been closed, so files
// of two builds never mix.
'use strict';

const VERSION = 'development';
const FILES = [];

const PREFIX = 'scorebord-';
const CACHE = PREFIX + VERSION;

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE).then((cache) =>
      // Past the browser's own cache, which can still hold the previous build.
      cache.addAll(FILES.map((file) => new Request(file, { cache: 'reload' })))
    )
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((names) =>
      Promise.all(
        names
          .filter((name) => name.startsWith(PREFIX) && name !== CACHE)
          .map((name) => caches.delete(name))
      )
    )
  );
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  const url = new URL(request.url);
  if (request.method !== 'GET' || url.origin !== self.location.origin) return;

  event.respondWith(
    caches.open(CACHE).then(async (cache) => {
      const stored = await cache.match(request, { ignoreSearch: true });
      return stored ?? fetch(request);
    })
  );
});
