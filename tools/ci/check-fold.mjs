// Above-the-fold check for interviewers (PLAN.md section 4).
// At 1366x768 and 390x844 the home page must show, inside the first viewport:
// name, email link, both PDF buttons, and at least 4 project rows (top edge visible).
// Screenshots go to fold-shots/ (uploaded as a CI artifact).
//   node tools/ci/check-fold.mjs _site
import fs from 'node:fs';
import { chromium } from 'playwright';
import { serveSite } from './serve.mjs';

const VIEWPORTS = [
  { name: 'desktop-1366x768', width: 1366, height: 768 },
  { name: 'mobile-390x844', width: 390, height: 844 },
];
const REQUIRED = [
  ['name', '.ndh-name'],
  ['email', 'a[href^="mailto:"]'],
  ['resume pdf', '[data-pdf="resume"]'],
  ['portfolio pdf', '[data-pdf="portfolio"]'],
];

async function main() {
  const site = await serveSite(process.argv[2] || '_site');
  fs.mkdirSync('fold-shots', { recursive: true });
  const browser = await chromium.launch();
  const problems = [];
  try {
    for (const vp of VIEWPORTS) {
      const page = await browser.newPage({ viewport: { width: vp.width, height: vp.height } });
      await page.goto(site.base + '/', { waitUntil: 'networkidle' });
      await page.evaluate(() => document.fonts.ready);
      await page.screenshot({ path: `fold-shots/${vp.name}.png` });
      for (const [label, sel] of REQUIRED) {
        const box = await page.locator(sel).first().boundingBox();
        if (!box || box.y + box.height > vp.height) problems.push(`${vp.name}: ${label} not fully in first viewport`);
      }
      // Each row (title, summary, role badges, period) must be FULLY inside the first viewport.
      const bottoms = await page.$$eval('.ndh-rows > .ndh-row', (els) => els.map((e) => e.getBoundingClientRect().bottom));
      const visible = bottoms.filter((b) => b <= vp.height).length;
      console.log(`${vp.name}: ${visible}/${bottoms.length} project rows fully in first viewport`);
      if (visible < 4) problems.push(`${vp.name}: only ${visible} project rows fully visible (need 4)`);
      await page.close();
    }
  } finally {
    await browser.close();
    site.close();
  }
  if (problems.length) { problems.forEach((p) => console.error(p)); process.exit(1); }
  console.log('above-the-fold check passed');
}

main().catch((e) => { console.error(e.message || e); process.exit(1); });
