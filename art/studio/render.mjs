import puppeteer from 'puppeteer-core';
import { mkdirSync, readdirSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const STUDIO = dirname(fileURLToPath(import.meta.url));
const REPO = resolve(STUDIO, '..', '..');
const ASSETS = resolve(REPO, 'audio_listen', 'Assets.xcassets');
const args = Object.fromEntries(process.argv.slice(2).map(a => { const [key, value] = a.replace(/^--/, '').split('='); return [key, value ?? true]; }));
const chromePath = args.chrome || '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';

const spriteFiles = readdirSync(resolve(STUDIO, 'sprites')).filter(f => f.endsWith('.js')).sort();
const html = `<!doctype html><meta charset="utf-8"><body style="margin:0">
<script src="${pathToFileURL(resolve(STUDIO, 'kit.js')).href}"></script>
${spriteFiles.map(f => `<script src="${pathToFileURL(resolve(STUDIO, 'sprites', f)).href}"></script>`).join('\n')}
<script>
async function toPng(canvas) {
  const blob = await canvas.convertToBlob({ type: 'image/png' });
  const bytes = new Uint8Array(await blob.arrayBuffer());
  let binary = '';
  for (let i = 0; i < bytes.length; i += 32768) binary += String.fromCharCode(...bytes.subarray(i, i + 32768));
  return btoa(binary);
}
async function still(name, t, variant, layer = 'sticker') {
  const full = paintSprite(name, t, variant, layer);
  const size = SPRITES[name].options.installSize ?? SIZE;
  if (size === SIZE) return toPng(full);
  const scaled = new OffscreenCanvas(size, size);
  scaled.getContext('2d').drawImage(full, 0, 0, size, size);
  return toPng(scaled);
}
function installLayers(name) { return SPRITES[name].options.layers ?? ['sticker']; }
async function sheet(cells, cols, tile) {
  const rows = Math.ceil(cells.length / cols), label = 26;
  const canvas = new OffscreenCanvas(cols * tile, rows * (tile + label));
  const ctx = canvas.getContext('2d');
  cells.forEach((cell, i) => {
    const x = (i % cols) * tile, y = Math.floor(i / cols) * (tile + label);
    ctx.fillStyle = cell.dark ? '#2A1D17' : '#FBE6C8';
    ctx.fillRect(x, y, tile, tile + label);
    ctx.drawImage(paintSprite(cell.name, cell.t, cell.variant), x, y + label, tile, tile);
    ctx.fillStyle = cell.dark ? '#FFF6EC' : '#3B2414';
    ctx.font = '600 15px -apple-system, sans-serif';
    ctx.fillText(cell.label, x + 8, y + 18);
  });
  return toPng(canvas);
}
</script>`;

const pagePath = resolve(STUDIO, 'out', 'studio.html');
mkdirSync(dirname(pagePath), { recursive: true });
writeFileSync(pagePath, html);

const browser = await puppeteer.launch({ executablePath: chromePath, headless: true, args: ['--allow-file-access-from-files'] });
const page = await browser.newPage();
const pageErrors = [];
page.on('pageerror', error => pageErrors.push(error.message));
await page.goto(pathToFileURL(pagePath).href, { waitUntil: 'load' });
if (pageErrors.length) { await browser.close(); throw new Error(`Sprite code failed to load:\n${pageErrors.join('\n')}`); }

const known = await page.evaluate(() => Object.keys(SPRITES));
const names = args.names ? String(args.names).split(',') : known;
const unknown = names.filter(name => !known.includes(name));
if (unknown.length) { await browser.close(); throw new Error(`Unknown sprites: ${unknown.join(', ')}. Known: ${known.join(', ')}`); }
const times = String(args.t ?? '1').split(',').map(Number);
const save = (path, base64) => { mkdirSync(dirname(path), { recursive: true }); writeFileSync(path, Buffer.from(base64, 'base64')); };

if (args.sheet) {
  const cells = names.flatMap(name => times.flatMap(t => [false, true].map(dark => ({ name, t, dark, variant: {}, label: `${name}  t=${t}` }))));
  const out = resolve(STUDIO, args.out || 'out/sheet.png');
  save(out, await page.evaluate((c, cols, tile) => sheet(c, cols, tile), cells, +(args.cols || 4), +(args.tile || 320)));
  console.log(`sheet of ${cells.length} tiles → ${out}`);
} else if (args.install) {
  for (const name of names) {
    for (const layer of await page.evaluate(n => installLayers(n), name)) {
      const asset = layer === 'edge' ? `${name}-edge` : name;
      const folder = resolve(ASSETS, `${asset}.imageset`);
      save(resolve(folder, `${asset}.png`), await page.evaluate((n, t, l) => still(n, t, {}, l), name, times[0], layer));
      writeFileSync(resolve(folder, 'Contents.json'), JSON.stringify({
        images: [{ filename: `${asset}.png`, idiom: 'universal', scale: '1x' }, { idiom: 'universal', scale: '2x' }, { idiom: 'universal', scale: '3x' }],
        info: { author: 'xcode', version: 1 },
      }, null, 2) + '\n');
      console.log(`installed ${asset} → ${folder}`);
    }
  }
} else {
  const outDir = resolve(STUDIO, args.out || 'out/stills');
  for (const name of names) for (const t of times) {
    const suffix = times.length > 1 ? `@${t}` : '';
    save(resolve(outDir, `${name}${suffix}.png`), await page.evaluate((n, time) => still(n, time, {}), name, t));
  }
  console.log(`${names.length * times.length} stills → ${outDir}`);
}
await browser.close();
