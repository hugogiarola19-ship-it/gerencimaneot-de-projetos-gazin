// Service worker do aplicativo: guarda os arquivos do sistema para abrir como app e sem internet.
// Sempre tenta a versão mais nova na rede primeiro; sem conexão, usa a cópia guardada.
// Os dados (Supabase) e as fontes do Google não passam por aqui.
const CACHE = 'gestao-gz-v1';
const ARQUIVOS = [
  './', 'index.html', 'styles.css', 'app.js', 'cidades.js', 'supabase-config.js', 'manifest.webmanifest',
  'assets/logo-gazin-expansao.png', 'assets/vendor/supabase.js', 'assets/vendor/pptxgen.bundle.js',
  'assets/icones/icone-192.png', 'assets/icones/icone-512.png', 'assets/icones/favicon-32.png'
];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(ARQUIVOS)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', e => {
  e.waitUntil(caches.keys()
    .then(nomes => Promise.all(nomes.filter(n => n !== CACHE).map(n => caches.delete(n))))
    .then(() => self.clients.claim()));
});

self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET' || new URL(req.url).origin !== self.location.origin) return;
  e.respondWith(
    fetch(req)
      .then(resp => {
        if (resp.ok) {
          const copia = resp.clone();
          caches.open(CACHE).then(c => c.put(req, copia));
        }
        return resp;
      })
      .catch(() => caches.match(req, { ignoreSearch: true }).then(r => r || caches.match('index.html')))
  );
});
