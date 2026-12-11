// Prints the resume / portfolio print pages of a built Jekyll site to PDF.
// Shared by CI (PR) and deploy, and usable locally:  node tools/ci/build-pdf.mjs _site
// Output: <site>/assets/pdf/resume.pdf, portfolio.pdf  (stable public URLs)
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { chromium } from 'playwright';

const SITE = path.resolve(process.argv[2] || '_site');
const OUT_DIR = path.join(SITE, 'assets', 'pdf');
const MAX_BYTES = 10 * 1024 * 1024;
const TARGETS = [
  { url: '/resume/', file: 'resume.pdf' },
  { url: '/portfolio/print/', file: 'portfolio.pdf' },
];
const MIME = {
  '.html': 'text/html; charset=utf-8', '.css': 'text/css', '.js': 'text/javascript',
  '.svg': 'image/svg+xml', '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg',
  '.webp': 'image/webp', '.woff2': 'font/woff2', '.woff': 'font/woff', '.json': 'application/json',
};

function serve(root) {
  return http.createServer((req, res) => {
    try {
      const urlPath = decodeURIComponent(new URL(req.url, 'http://x').pathname);
      let file = path.normalize(path.join(root, urlPath));
      if (!file.startsWith(root)) { res.writeHead(403); return res.end(); }
      if (fs.existsSync(file) && fs.statSync(file).isDirectory()) file = path.join(file, 'index.html');
      if (!fs.existsSync(file)) { res.writeHead(404); return res.end('not found'); }
      res.writeHead(200, { 'content-type': MIME[path.extname(file).toLowerCase()] || 'application/octet-stream' });
      fs.createReadStream(file).pipe(res);
    } catch (e) { res.writeHead(500); res.end(String(e)); }
  });
}

async function main() {
  if (!fs.existsSync(SITE)) throw new Error(`site dir not found: ${SITE} (run jekyll build first)`);
  fs.mkdirSync(OUT_DIR, { recursive: true });
  const server = serve(SITE);
  await new Promise((r) => server.listen(0, '127.0.0.1', r));
  const base = `http://127.0.0.1:${server.address().port}`;
  const browser = await chromium.launch();
  let failed = false;
  try {
    const page = await browser.newPage();
    for (const t of TARGETS) {
      const resp = await page.goto(base + t.url, { waitUntil: 'networkidle' });
      if (!resp || !resp.ok()) throw new Error(`${t.url} returned ${resp && resp.status()}`);
      await page.evaluate(() => document.fonts.ready);
      await page.emulateMedia({ media: 'print' });
      const out = path.join(OUT_DIR, t.file);
      await page.pdf({ path: out, format: 'A4', printBackground: true, preferCSSPageSize: true });
      const size = fs.statSync(out).size;
      console.log(`${t.file}: ${size} bytes`);
      if (size > MAX_BYTES) { console.error(`${t.file} exceeds 10 MB`); failed = true; }
    }
  } finally {
    await browser.close();
    server.close();
  }
  if (failed) process.exit(1);
}

main().catch((e) => { console.error(e.message || e); process.exit(1); });
