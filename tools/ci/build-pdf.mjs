// Prints the resume / portfolio print pages of a built Jekyll site to PDF.
// Shared by CI (PR) and deploy, and usable locally:  node tools/ci/build-pdf.mjs _site
// Output: <site>/assets/pdf/resume.pdf, portfolio.pdf  (stable public URLs)
// A QR code (inline SVG) linking to the live site is injected into #qr at build time.
import fs from 'node:fs';
import path from 'node:path';
import { chromium } from 'playwright';
import QRCode from 'qrcode';
import { serveSite } from './serve.mjs';

const MAX_BYTES = 10 * 1024 * 1024;
const TARGETS = [
  { url: '/resume/', file: 'resume.pdf' },
  { url: '/portfolio/print/', file: 'portfolio.pdf' },
];

async function main() {
  const site = await serveSite(process.argv[2] || '_site');
  const outDir = path.join(site.root, 'assets', 'pdf');
  fs.mkdirSync(outDir, { recursive: true });
  const browser = await chromium.launch();
  let failed = false;
  try {
    const page = await browser.newPage();
    for (const t of TARGETS) {
      const resp = await page.goto(site.base + t.url, { waitUntil: 'networkidle' });
      if (!resp || !resp.ok()) throw new Error(`${t.url} returned ${resp && resp.status()}`);
      const qrUrl = await page.evaluate(() => document.querySelector('#qr')?.dataset.url || null);
      if (qrUrl) {
        const svg = await QRCode.toString(qrUrl, { type: 'svg', margin: 0, errorCorrectionLevel: 'M' });
        await page.evaluate((s) => { document.querySelector('#qr').innerHTML = s; }, svg);
      }
      await page.evaluate(() => document.fonts.ready);
      await page.emulateMedia({ media: 'print' });
      const out = path.join(outDir, t.file);
      await page.pdf({ path: out, format: 'A4', printBackground: true, preferCSSPageSize: true });
      const size = fs.statSync(out).size;
      console.log(`${t.file}: ${size} bytes`);
      if (size > MAX_BYTES) { console.error(`${t.file} exceeds 10 MB`); failed = true; }
    }
  } finally {
    await browser.close();
    site.close();
  }
  if (failed) process.exit(1);
}

main().catch((e) => { console.error(e.message || e); process.exit(1); });
