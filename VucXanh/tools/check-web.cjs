// Smoke test for the exported Godot game. Run against a local HTTP server or Pages.
// Browser dependencies are for QA only and live outside the game project.
const assert = require('node:assert/strict');
const { createHash } = require('node:crypto');
const { readFileSync } = require('node:fs');
const { join } = require('node:path');
const { setTimeout: delay } = require('node:timers/promises');
const { chromium } = require('playwright-core');

const [directory, url] = process.argv.slice(2);
assert(directory && url?.endsWith('/'), 'Usage: node check-web.cjs EXPORT_DIR URL_WITH_TRAILING_SLASH');
const digest = data => createHash('sha256').update(data).digest('hex');
const names = ['index.html', 'index.js', 'index.pck', 'index.wasm-gzip.bin'];
const expected = new Map(names.map(name => [name, digest(readFileSync(join(directory, name)))]));

async function waitForRelease(request) {
  const deadline = Date.now() + 240_000;
  while (true) {
    const response = await request.get(new URL('index.pck', url).href, { timeout: 30_000 });
    const matches = response.ok() && digest(await response.body()) === expected.get('index.pck');
    await response.dispose();
    if (matches) return;
    assert(Date.now() < deadline, 'Pages did not serve the expected PCK within four minutes');
    console.log('Waiting for Pages to serve the new PCK…');
    await delay(10_000);
  }
}

// Read only the fresh, isolated browser context created by this test.
async function readSave() {
  if (!(await indexedDB.databases()).some(db => db.name === '/userfs')) return null;
  const result = request => new Promise((resolve, reject) => {
    request.onsuccess = () => resolve(request.result);
    request.onerror = () => reject(request.error);
  });
  const db = await result(indexedDB.open('/userfs'));
  try {
    const store = db.objectStoreNames[0];
    if (!store) return null;
    const keys = await result(db.transaction(store).objectStore(store).getAllKeys());
    const file = keys.find(key => key.endsWith('/vuc_xanh_v2_save.json'));
    if (!file) return null;
    const entry = await result(db.transaction(store).objectStore(store).get(file));
    return entry && JSON.parse(new TextDecoder().decode(entry.contents));
  } finally {
    db.close();
  }
}

async function play() {
  const browser = await chromium.launch({
    executablePath: process.env.CHROME_BIN || '/usr/bin/chromium',
    headless: true,
    args: ['--enable-unsafe-swiftshader', '--use-angle=swiftshader'],
  });
  try {
    const context = await browser.newContext({ viewport: { width: 960, height: 540 } });
    await waitForRelease(context.request);
    const page = await context.newPage();
    const errors = [];
    const responses = new Map();
    page.setDefaultTimeout(120_000);
    page.on('pageerror', e => errors.push(e.message));
    page.on('console', msg => {
      if (msg.type() === 'error') errors.push(msg.text());
    });
    page.on('response', response => {
      for (const name of names) {
        if (response.url() === new URL(name === 'index.html' ? '' : name, url).href) {
          responses.set(name, response);
        }
      }
    });
    const frames = count => page.evaluate(async count => {
      for (let i = 0; i < count; i++) await new Promise(requestAnimationFrame);
    }, count);
    await page.goto(url, { waitUntil: 'domcontentloaded' });
    await page.locator('#status').waitFor({ state: 'hidden' });
    await frames(5);
    for (const [name, hash] of expected) {
      const response = responses.get(name);
      assert(response?.ok(), 'Missing HTTP success for ' + name);
      assert.equal(digest(await response.body()), hash, 'Browser received stale ' + name);
      console.log(response.status(), response.url(), hash);
    }

    // New game, dismiss the board, walk and save using browser input.
    await page.mouse.click(160, 335);
    await frames(4);
    assert.equal(await page.evaluate(() => !!document.pointerLockElement), false, 'Board captured the cursor');
    await page.mouse.click(480, 410);
    await frames(3);
    await page.keyboard.down('w');
    await frames(12);
    await page.keyboard.up('w');
    await page.keyboard.press('F5', { delay: 100 });
    const deadline = Date.now() + 60_000;
    let save;
    do {
      await delay(1000);
      save = await page.evaluate(readSave);
    } while (!save && Date.now() < deadline);
    assert(save, 'F5 did not create a game save in IndexedDB');
    assert.equal(save.version, 2);
    assert(save.pos[0] > -15.35, 'The diver did not walk east from the starting position');
    assert(save.placed_pieces.some(piece => piece.uid === 'starter_chest'));
    assert.deepEqual(errors, []);
    console.log('WEB PASS', url, 'WebGL game started, moved, saved v2 at', save.pos, 'with no browser errors');
  } finally {
    await browser.close();
  }
}

play().catch(e => {
  console.error(e);
  process.exitCode = 1;
});
