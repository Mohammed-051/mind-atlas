// Render an HTML mockup in headless Chrome with real phone-viewport emulation (CDP), save a PNG, optional audit.
// Zero dependencies: Node 22+ (global WebSocket, fetch). Run `node shot.mjs --selftest` to check the setup.
// Shortcuts: ancestor opacity/transforms/pseudo-elements/text shadows are ignored by the audit; upgrade if a false result matters.
import { spawn } from 'node:child_process';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const CHROME = process.env.CHROME || 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const USAGE = 'usage: node shot.mjs <input.html|URL> <out.png> [--w 412] [--h 915] [--dpr 2] [--full] [--motion] [--wait 400] [--audit <out.json>] | --selftest';

// Runs inside the page. Returned by value, so it must be plain JSON.
function audit() {
  const R = (n) => Math.round(n * 100) / 100;
  const cv = document.createElement('canvas').getContext('2d', { willReadFrequently: true });
  const COLOR = /rgba?\([^)]*\)|color\([^)]*\)|ok?lch\([^)]*\)|oklab\([^)]*\)|lab\([^)]*\)|#[0-9a-f]{3,8}\b/i;
  // -> [r, g, b, a]; canvas fallback for colour syntaxes other than rgb()/rgba()
  const parse = (s) => {
    const m = /^rgba?\(\s*([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)(?:\s*[,/]\s*([\d.]+%?))?\s*\)$/.exec(s);
    if (m) return [+m[1], +m[2], +m[3], m[4] === undefined ? 1 : m[4].endsWith('%') ? parseFloat(m[4]) / 100 : +m[4]];
    cv.clearRect(0, 0, 1, 1); cv.fillStyle = 'rgba(0,0,0,0)'; cv.fillStyle = s; cv.fillRect(0, 0, 1, 1);
    const d = cv.getImageData(0, 0, 1, 1).data;
    return [d[0], d[1], d[2], d[3] / 255];
  };
  const over = (top, base) => [0, 1, 2].map((i) => top[i] * top[3] + base[i] * (1 - top[3]));
  const lum = (c) => { const [r, g, b] = c.map((v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4; }); return 0.2126 * r + 0.7152 * g + 0.0722 * b; };
  const path = (el) => {
    const p = [];
    for (let e = el; e && e !== document.documentElement && p.length < 4; e = e.parentElement) {
      let t = e.localName;
      if (e.id) { p.unshift(t + '#' + e.id); break; }
      const c = typeof e.className === 'string' && e.className.trim().split(/\s+/)[0];
      if (c) t += '.' + c;
      const sib = e.parentElement ? [...e.parentElement.children].filter((x) => x.localName === e.localName) : [];
      if (sib.length > 1) t += `:nth-of-type(${sib.indexOf(e) + 1})`;
      p.unshift(t);
    }
    return p.join('>');
  };
  const rect = (e) => { const r = e.getBoundingClientRect(); return { x: R(r.x), y: R(r.y), w: R(r.width), h: R(r.height) }; };
  const vis = (e) => { const r = e.getBoundingClientRect(), s = getComputedStyle(e); return r.width > 0 && r.height > 0 && s.visibility === 'visible' && s.display !== 'none' && s.opacity !== '0'; };
  const name = (e) => [e.getAttribute('aria-label'), (e.getAttribute('aria-labelledby') || '').split(/\s+/).map((i) => document.getElementById(i)?.textContent).join(' '),
    e.textContent, e.querySelector('img[alt]')?.alt, e.title, e.value, e.placeholder].map((x) => (x || '').replace(/\s+/g, ' ').trim()).find(Boolean) || '';
  const own = (e) => [...e.childNodes].filter((n) => n.nodeType === 3 && n.nodeValue.trim()).map((n) => n.nodeValue).join(' ').replace(/\s+/g, ' ').trim();
  const all = [...document.querySelectorAll('body, body *')];

  // Effective background: composite layers up the ancestors until one is opaque. A gradient counts as its first colour stop.
  const bgOf = (el) => {
    const layers = []; let approx = false;
    for (let e = el; e; e = e.parentElement) {
      const s = getComputedStyle(e);
      if (s.backgroundImage !== 'none') {
        approx = true;
        const m = s.backgroundImage.includes('gradient(') && COLOR.exec(s.backgroundImage);
        if (m) layers.push(parse(m[0]));
      }
      layers.push(parse(s.backgroundColor));
      if (layers.some((l) => l[3] >= 0.999)) break;
    }
    return { rgb: layers.reduceRight((base, l) => over(l, base), [255, 255, 255]), approx };
  };

  const iw = innerWidth;
  const faces = [...document.fonts].map((f) => ({ family: f.family.replace(/["']/g, ''), weight: f.weight, status: f.status }));
  const fonts = {
    faces,
    computed: [...document.querySelectorAll('body, h1, h2, h3')].map((e) => {
      const s = getComputedStyle(e), first = s.fontFamily.split(',')[0].trim().replace(/^["']|["']$/g, '');
      const loaded = faces.some((f) => f.family === first && f.status === 'loaded') && document.fonts.check(`${s.fontWeight} ${s.fontSize} "${first}"`);
      return { el: path(e), fontFamily: s.fontFamily, first, loaded };
    }),
  };
  const horizontalOverflow = {
    page: document.documentElement.scrollWidth > iw,
    scrollWidth: document.documentElement.scrollWidth,
    elements: all.filter((e) => vis(e) && e.getBoundingClientRect().right > iw + 1).map((e) => ({ el: path(e), rect: rect(e) })),
  };
  const clipped = (v) => v === 'hidden' || v === 'clip';
  const clippedText = all.filter((e) => {
    if (!own(e)) return false;
    const s = getComputedStyle(e);
    return (clipped(s.overflowX) && e.scrollWidth > e.clientWidth + 1) || (clipped(s.overflowY) && e.scrollHeight > e.clientHeight + 1);
  }).map((e) => ({ el: path(e), text: own(e).slice(0, 40) }));

  let checked = 0; const failures = [];
  for (const e of all) {
    const text = own(e);
    if (!text || !vis(e)) continue;
    checked++;
    const s = getComputedStyle(e), fg = parse(s.color), { rgb: bg, approx } = bgOf(e);
    const size = parseFloat(s.fontSize), weight = parseInt(s.fontWeight, 10);
    const [a, b] = [lum(over(fg, bg)), lum(bg)];
    const ratio = (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
    const required = size >= 24 || (size >= 18.66 && weight >= 700) ? 3 : 4.5;
    if (ratio < required || (approx && ratio < 4.5)) {
      failures.push({ el: path(e), text: text.slice(0, 40), fg: over(fg, bg).map(Math.round), bg: bg.map(Math.round), approx, size, weight, ratio: R(ratio), required });
    }
  }
  const tapTargets = [...document.querySelectorAll('a[href], button, input, select, textarea, [role=button], [tabindex]:not([tabindex="-1"]), label[for]')]
    .filter((e) => { if (!vis(e)) return false; const r = e.getBoundingClientRect(); return r.width < 48 || r.height < 48; })
    .map((e) => ({ el: path(e), w: rect(e).w, h: rect(e).h, name: name(e).slice(0, 40) }));
  const unnamedControls = [...document.querySelectorAll('button, a[href]')].filter((e) => vis(e) && !name(e)).map((e) => ({ el: path(e) }));
  const images = [...document.querySelectorAll('img:not([alt])')].map((e) => ({ el: path(e), src: (e.getAttribute('src') || '').slice(0, 60) }));
  return {
    viewport: { innerWidth: iw, innerHeight: innerHeight, devicePixelRatio },
    fonts, horizontalOverflow, clippedText, contrast: { checked, failures }, tapTargets, unnamedControls, images,
  };
}

const within = (ms, p, what) => {
  let t;
  return Promise.race([p, new Promise((_, rej) => { t = setTimeout(() => rej(new Error(`timeout: ${what}`)), ms); })]).finally(() => clearTimeout(t));
};

// Launch Chrome, emulate the phone, render, return { png: Buffer, audit?: object }. Always kills Chrome and deletes the profile.
async function render(o) {
  const dir = mkdtempSync(join(tmpdir(), 'shot-'));
  const chrome = spawn(CHROME, ['--headless=new', '--remote-debugging-port=0', '--no-first-run', '--no-default-browser-check',
    '--disable-extensions', '--hide-scrollbars', `--user-data-dir=${dir}`, 'about:blank'], { stdio: ['ignore', 'ignore', 'pipe'] });
  const exited = new Promise((r) => chrome.once('exit', r));
  let ws;
  try {
    const endpoint = await within(20000, new Promise((res, rej) => {
      let buf = '';
      chrome.once('error', (e) => rej(new Error(`cannot start Chrome (${CHROME}): ${e.message}`)));
      exited.then(() => rej(new Error('Chrome exited before DevTools was ready')));
      chrome.stderr.on('data', (d) => { buf += d; const m = /DevTools listening on (ws:\/\/\S+)/.exec(buf); if (m) res(m[1]); });
    }), 'Chrome DevTools endpoint');

    ws = new WebSocket(endpoint);
    await within(10000, new Promise((res, rej) => { ws.onopen = res; ws.onerror = () => rej(new Error('DevTools WebSocket failed')); }), 'DevTools connect');
    let seq = 0; const pending = new Map(); const listeners = [];
    ws.onmessage = (e) => {
      const m = JSON.parse(e.data);
      if (!m.id) return listeners.forEach((l) => l(m));
      const p = pending.get(m.id); pending.delete(m.id);
      m.error ? p.rej(new Error(`${p.method}: ${m.error.message}`)) : p.res(m.result);
    };
    ws.onclose = () => pending.forEach((p) => p.rej(new Error('DevTools connection closed')));
    const send = (method, params = {}, sessionId) => new Promise((res, rej) => { pending.set(++seq, { res, rej, method }); ws.send(JSON.stringify({ id: seq, method, params, sessionId })); });

    const { targetId } = await send('Target.createTarget', { url: 'about:blank' });
    const { sessionId } = await send('Target.attachToTarget', { targetId, flatten: true });
    const page = (m, p) => send(m, p, sessionId);
    const ev = async (expression) => {
      const r = await within(60000, page('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true }), 'page script');
      if (r.exceptionDetails) throw new Error(`page script: ${r.exceptionDetails.exception?.description ?? r.exceptionDetails.text}`);
      return r.result.value;
    };
    await page('Page.enable');
    await page('Emulation.setDeviceMetricsOverride', { width: o.w, height: o.h, deviceScaleFactor: o.dpr, mobile: true });
    await page('Emulation.setEmulatedMedia', { features: [{ name: 'prefers-color-scheme', value: 'dark' }, ...(o.motion ? [] : [{ name: 'prefers-reduced-motion', value: 'reduce' }])] });

    const loaded = new Promise((res) => listeners.push((m) => m.method === 'Page.loadEventFired' && m.sessionId === sessionId && res()));
    const nav = await page('Page.navigate', { url: o.url });
    if (nav.errorText) throw new Error(`cannot load ${o.input ?? 'page'}: ${nav.errorText}`);
    await within(30000, loaded, 'page load');
    await ev(`document.fonts.ready.then(() => new Promise((r) => setTimeout(r, ${o.wait})))`);

    const shot = { format: 'png' };
    if (o.full) {
      const { cssContentSize } = await page('Page.getLayoutMetrics');
      Object.assign(shot, { captureBeyondViewport: true, clip: { x: 0, y: 0, width: o.w, height: Math.ceil(cssContentSize.height), scale: 1 } });
    }
    const png = Buffer.from((await page('Page.captureScreenshot', shot)).data, 'base64');
    return { png, audit: o.audit ? await ev(`(${audit})()`) : undefined };
  } finally {
    try { ws?.close(); } catch { /* already closed */ }
    chrome.kill();
    await within(5000, exited, 'Chrome exit').catch(() => {});
    try { rmSync(dir, { recursive: true, force: true, maxRetries: 10, retryDelay: 300 }); } catch (e) { console.error(`shot: could not delete ${dir}: ${e.message}`); }
  }
}

const pngSize = (b) => (b.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a])) ? { w: b.readUInt32BE(16), h: b.readUInt32BE(20) } : null);

async function selftest() {
  const html = '<!doctype html><meta name="viewport" content="width=device-width,initial-scale=1"><body style="margin:0;background:#fff">' +
    '<p style="color:#bbb">deliberately low contrast</p><button style="width:20px;height:20px;padding:0">x</button>';
  const { png, audit: a } = await render({ url: 'data:text/html;charset=utf-8,' + encodeURIComponent(html), w: 412, h: 915, dpr: 2, wait: 100, motion: false, audit: true });
  const s = pngSize(png);
  const checks = [
    ['PNG signature', !!s], ['IHDR 824x1830', s?.w === 824 && s?.h === 1830], ['innerWidth 412', a.viewport.innerWidth === 412],
    ['contrast failure', a.contrast.failures.length >= 1], ['small tap target', a.tapTargets.length >= 1],
  ];
  const bad = checks.filter(([, ok]) => !ok).map(([n]) => n);
  console.log(bad.length ? `FAIL selftest: ${bad.join(', ')}` : `PASS selftest: png ${s.w}x${s.h}, innerWidth ${a.viewport.innerWidth}, contrast failures ${a.contrast.failures.length}, small tap targets ${a.tapTargets.length}`);
  if (bad.length) process.exitCode = 1;
}

function parseArgs(argv) {
  const o = { w: 412, h: 915, dpr: 2, wait: 400, pos: [] };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (['--full', '--motion', '--selftest'].includes(a)) o[a.slice(2)] = true;
    else if (['--w', '--h', '--dpr', '--wait'].includes(a)) {
      const v = Number(argv[++i]);
      if (!Number.isFinite(v) || v < 0 || (v === 0 && a !== '--wait')) throw new Error(`bad value for ${a}. ${USAGE}`);
      o[a.slice(2)] = v;
    } else if (a === '--audit') { o.audit = argv[++i]; if (!o.audit) throw new Error(`--audit needs a path. ${USAGE}`); }
    else if (a.startsWith('--')) throw new Error(`unknown option ${a}. ${USAGE}`);
    else o.pos.push(a);
  }
  if (!o.selftest && o.pos.length !== 2) throw new Error(USAGE);
  return o;
}

async function main() {
  const o = parseArgs(process.argv.slice(2));
  if (o.selftest) return selftest();
  const [input, out] = o.pos;
  const url = /^(https?|data|file):/i.test(input) ? input : pathToFileURL(resolve(input)).href;
  const { png, audit: a } = await render({ ...o, input, url, audit: !!o.audit });
  writeFileSync(out, png);
  const s = pngSize(png);
  let line = `${out} ${s.w}x${s.h}px`;
  if (a) {
    writeFileSync(o.audit, JSON.stringify(a, null, 2));
    line += ` | audit ${o.audit}: innerWidth ${a.viewport.innerWidth}, overflow ${a.horizontalOverflow.elements.length}${a.horizontalOverflow.page ? ' (page scrolls sideways)' : ''}, clipped ${a.clippedText.length}, contrast fails ${a.contrast.failures.length}, tap ${a.tapTargets.length}, unnamed ${a.unnamedControls.length}, img-no-alt ${a.images.length}`;
  }
  console.log(line);
}

main().catch((e) => { console.error(`shot: ${String(e.message).split('\n')[0]}`); process.exit(1); });
