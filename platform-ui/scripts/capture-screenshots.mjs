// Run after verify-all.ps1: npm run screenshots
// Uses installed Chrome, so Playwright does not download a browser binary.
import { chromium } from 'playwright';
import { spawn, spawnSync } from 'node:child_process';
import { readFile, mkdir, access } from 'node:fs/promises';
import path from 'node:path';

const root = path.resolve('..');
const output = path.join(root, 'docs', 'screenshots');
const chrome = 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
const processes = [];
const delay = ms => new Promise(resolve => setTimeout(resolve, ms));
async function waitFor(url) {
  for (let attempt = 0; attempt < 60; attempt++) {
    try { const response = await fetch(url); if (response.ok) return; } catch { /* still starting */ }
    await delay(500);
  }
  throw new Error('Timed out waiting for ' + url);
}
async function startVite(cwd, port) {
  const child = spawn('cmd.exe', ['/d', '/s', '/c', 'npm.cmd run dev -- --port ' + Number(port)],
    { cwd, stdio: 'ignore', windowsHide: true });
  processes.push(child);
  await waitFor('http://localhost:' + port);
}

await mkdir(output, { recursive: true });
const browser = await chromium.launch({ executablePath: chrome, headless: true });
try {
  await startVite(path.join(root, 'platform-ui'), 5173);
  const page = await browser.newPage({ viewport: { width: 1440, height: 1000 }, deviceScaleFactor: 1 });
  await page.route('**/api/**', async route => {
    const url = route.request().url();
    if (url.includes('/preset')) {
      const type = url.includes('/portfolio/') ? 'portfolio' : 'crud';
      const data = await readFile(path.join(root, 'platform-backend', 'src', 'main', 'resources', 'packs', type, 'preset.json'), 'utf8');
      await route.fulfill({ status: 200, contentType: 'application/json', body: data });
    } else if (url.endsWith('/validate')) {
      await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify({ valid: true, errors: [] }) });
    } else if (url.endsWith('/preview')) {
      await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify({ files: ['frontend/src/App.jsx', 'frontend/src/content.json', 'frontend/src/styles.css', 'README.md'] }) });
    } else await route.abort();
  });
  await page.goto('http://localhost:5173');
  await page.getByRole('button', { name: /Choose portfolio/ }).click();
  await page.getByRole('button', { name: /C# ASP.NET Core/ }).click();
  await page.getByRole('button', { name: /Continue/ }).click();
  await page.getByRole('button', { name: /Open builder/ }).click();
  const outlineSections = await page.locator('.outline .outline-row.depth-1').count();
  const previewSections = await page.locator('.mini-site .mini-section').count();
  if (outlineSections !== previewSections || outlineSections !== 6) {
    throw new Error('Outline and preview disagree: ' + outlineSections + ' vs ' + previewSections);
  }
  await page.getByRole('button', { name: /\+ Add field/ }).first().click();
  await page.screenshot({ path: path.join(output, 'builder.png'), fullPage: true });
  await page.getByRole('button', { name: /Learn/ }).click();
  if (!(await page.getByText('Your project spec').isVisible())) throw new Error('Learn panel did not open');
  await page.getByRole('button', { name: 'Review', exact: true }).click();
  if (!(await page.getByText('Review your project.').isVisible())) throw new Error('Review did not open');
  console.log('PASS builder wizard and screenshot');

  const generated = path.join(process.env.TEMP || '', 'student-app-builder-verify');
  for (const [spec, name, port] of [
    ['crud-student', 'crud-app.png', 5174],
    ['portfolio-java-contact', 'portfolio-app.png', 5175],
  ]) {
    const frontend = path.join(generated, spec, 'app', 'frontend');
    try { await access(path.join(frontend, 'node_modules')); }
    catch { console.log('SKIP ' + name + ': run verify-all.ps1 first'); continue; }
    await startVite(frontend, port);
    const appPage = await browser.newPage({ viewport: { width: 1440, height: 960 }, deviceScaleFactor: 1 });
    if (spec === 'crud-student') {
      await appPage.route('**/api/students', route => route.fulfill({
        status: 200, contentType: 'application/json',
        body: JSON.stringify([{ id: 1, fullName: 'Alex Morgan', email: 'alex@college.edu', cgpa: 9.2 },
          { id: 2, fullName: 'Priya Shah', email: 'priya@college.edu', cgpa: 8.7 }]),
      }));
    }
    await appPage.goto('http://localhost:' + port);
    if (spec === 'crud-student') await appPage.getByText('Alex Morgan').waitFor();
    await appPage.screenshot({ path: path.join(output, name), fullPage: true });
    console.log('PASS ' + name);
    await appPage.close();
  }
  await page.close();
} finally {
  await browser.close();
  for (const child of processes) {
    if (process.platform === 'win32') spawnSync('taskkill', ['/PID', String(child.pid), '/T', '/F'], { windowsHide: true, stdio: 'ignore' });
    else child.kill();
  }
}
