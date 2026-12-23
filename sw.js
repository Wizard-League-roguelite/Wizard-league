// ===== sw.js — service worker =====
// Makes the game open and play offline.
//
// The whole game (page, scripts, styles, fonts, icons) is stored under the version in version.js,
// which CI bumps on every merge to main. Browsers re-check version.js along with this file, so each
// release downloads as one complete set and replaces the old one: old and new scripts never mix.
// The file list is read from index.html, so new scripts need no change here.
// Music (35 MB) is stored one track at a time, after it is first played.

importScripts('version.js');

const SHELL = 'wl-shell-' + GAME_VERSION.version + '-' + GAME_VERSION.hash;
const AUDIO = 'wl-audio-v1'; // bump if a track is replaced under the same file name
const ROOT = new URL('./', self.location).href;
const EXTRA = ['manifest.webmanifest', 'fonts/Cinzel-Regular.woff2', 'fonts/Cinzel-Bold.woff2',
  'icons/icon-192.png', 'icons/icon-512.png'];

self.addEventListener('install', event => {
  event.waitUntil((async () => {
    const page = await fetch(ROOT, { cache: 'reload' });
    if (!page.ok) throw new Error('index.html: ' + page.status);
    const html = await page.clone().text();
    const linked = [...html.matchAll(/<(?:script|link)\b[^>]*?\b(?:src|href)="([^"]+)"/g)].map(m => m[1]);
    const urls = new Set([...linked, ...EXTRA].map(u => new URL(u, ROOT).href).filter(u => u.startsWith(ROOT)));
    const cache = await caches.open(SHELL);
    await cache.put(ROOT, page);
    await cache.addAll([...urls].map(u => new Request(u, { cache: 'reload' })));
    // Safe while a game is open: a running page has already loaded every script it needs
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    for (const key of await caches.keys()) {
      if (key.startsWith('wl-') && key !== SHELL && key !== AUDIO) await caches.delete(key);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', event => {
  const { request } = event;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);
  url.search = ''; url.hash = '';
  if (!url.href.startsWith(ROOT)) return;
  const path = url.href.slice(ROOT.length);
  if (path.startsWith('play/')) return; // the Godot build looks after itself

  if (path.startsWith('audio/')) { event.respondWith(audio(event, url.href)); return; }
  const key = path === 'index.html' ? ROOT : url.href;
  event.respondWith(caches.open(SHELL).then(c => c.match(key)).then(hit => hit || fetch(request)));
});

const saving = new Set();

async function audio(event, href) {
  const cache = await caches.open(AUDIO);
  const hit = await cache.match(href);
  if (hit) return slice(event.request, hit);
  if (!saving.has(href)) {
    saving.add(href);
    event.waitUntil(fetch(href).then(r => r.status === 200 && cache.put(href, r))
      .catch(() => {}).finally(() => saving.delete(href)));
  }
  return fetch(event.request);
}

// Media players ask for byte ranges, and Safari refuses to play audio that isn't answered with one
async function slice(request, response) {
  const m = /^bytes=(\d*)-(\d*)$/.exec(request.headers.get('range') || '');
  if (!m || (!m[1] && !m[2])) return response;
  const blob = await response.blob();
  const size = blob.size;
  const start = m[1] ? Number(m[1]) : Math.max(0, size - Number(m[2]));
  const end = m[1] && m[2] ? Math.min(Number(m[2]), size - 1) : size - 1;
  if (start > end) return new Response(null, { status: 416, headers: { 'Content-Range': `bytes */${size}` } });
  return new Response(blob.slice(start, end + 1), {
    status: 206,
    headers: {
      'Content-Type': response.headers.get('Content-Type') || 'audio/mpeg',
      'Content-Range': `bytes ${start}-${end}/${size}`,
      'Content-Length': String(end - start + 1),
      'Accept-Ranges': 'bytes',
    },
  });
}
