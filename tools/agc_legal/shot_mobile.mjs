// 用 Chrome DevTools Protocol 以真实移动端视口（390x844, mobile）截图协议页面，校验响应式渲染。
import { spawn } from 'node:child_process';
import { mkdirSync, writeFileSync } from 'node:fs';
import { setTimeout as sleep } from 'node:timers/promises';

const CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const OUT = 'D:/projects/hair_style/tools/agc_legal/_preview/legal';
const PORT = 9333;
mkdirSync(OUT, { recursive: true });

const pages = [
  { file: 'privacy-policy.html', name: 'privacy' },
  { file: 'user-agreement.html', name: 'terms' },
  { file: 'index.html', name: 'index' },
];

const chrome = spawn(CHROME, [
  '--headless=new', '--disable-gpu', '--hide-scrollbars', '--no-first-run',
  `--remote-debugging-port=${PORT}`, '--user-data-dir=D:/projects/hair_style/tools/agc_legal/_chrome_profile',
  'about:blank',
], { stdio: 'ignore' });

async function getTarget() {
  for (let i = 0; i < 40; i++) {
    try {
      const r = await fetch(`http://127.0.0.1:${PORT}/json/list`);
      const list = await r.json();
      const page = list.find((t) => t.type === 'page');
      if (page) return page.webSocketDebuggerUrl;
    } catch (e) { /* retry */ }
    await sleep(250);
  }
  throw new Error('devtools not ready');
}

const wsUrl = await getTarget();
const ws = new WebSocket(wsUrl);
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });

let seq = 0;
const pending = new Map();
const events = [];
ws.onmessage = (ev) => {
  const msg = JSON.parse(ev.data);
  if (msg.id && pending.has(msg.id)) {
    const { resolve, reject } = pending.get(msg.id);
    pending.delete(msg.id);
    msg.error ? reject(new Error(JSON.stringify(msg.error))) : resolve(msg.result);
  } else if (msg.method) {
    events.push(msg.method);
  }
};
function send(method, params = {}) {
  const id = ++seq;
  ws.send(JSON.stringify({ id, method, params }));
  return new Promise((resolve, reject) => pending.set(id, { resolve, reject }));
}
async function waitEvent(method, timeout = 8000) {
  const start = Date.now();
  while (Date.now() - start < timeout) {
    if (events.includes(method)) { events.splice(events.indexOf(method), 1); return; }
    await sleep(80);
  }
  throw new Error('timeout waiting ' + method);
}

await send('Page.enable');
await send('Emulation.setDeviceMetricsOverride', { width: 390, height: 844, deviceScaleFactor: 2, mobile: true });

const section = process.argv[2]; // 形如 privacy-policy.html#s3 的额外滚动截图
if (section) {
  const [file, hash] = section.split('#');
  events.length = 0;
  await send('Page.navigate', { url: 'file:///D:/projects/hair_style/deliverables/agc/legal/' + file });
  await waitEvent('Page.loadEventFired');
  await sleep(300);
  const pos = await send('Runtime.evaluate', { expression: `JSON.stringify((() => { const r = document.getElementById('${hash}').getBoundingClientRect(); return { top: r.top + window.scrollY, h: r.height }; })())`, returnByValue: true });
  const { top, h } = JSON.parse(pos.result.value);
  const clipH = Math.min(h + 24, 2400);
  const shot = await send('Page.captureScreenshot', { format: 'png', captureBeyondViewport: true, clip: { x: 0, y: Math.max(0, top - 12), width: 390, height: clipH, scale: 2 } });
  writeFileSync(`${OUT}/section_${hash}.png`, Buffer.from(shot.data, 'base64'));
  console.log('section pos', top, h);
  console.log('section', hash, 'captured');
}

for (const p of pages) {
  events.length = 0;
  const url = 'file:///D:/projects/hair_style/deliverables/agc/legal/' + p.file;
  await send('Page.navigate', { url });
  await waitEvent('Page.loadEventFired');
  await sleep(400);
  const metrics = await send('Page.getLayoutMetrics');
  const size = metrics.cssContentSize;
  const overflow = await send('Runtime.evaluate', {
    expression: 'JSON.stringify({sw: document.documentElement.scrollWidth, cw: document.documentElement.clientWidth, sh: document.documentElement.scrollHeight})',
    returnByValue: true,
  });
  console.log(p.name, 'content', size.width, 'x', size.height, 'viewport-metrics', overflow.result.value);
  const top = await send('Page.captureScreenshot', { format: 'png' });
  writeFileSync(`${OUT}/${p.name}_mobile_top.png`, Buffer.from(top.data, 'base64'));
  const full = await send('Page.captureScreenshot', {
    format: 'jpeg', quality: 80, captureBeyondViewport: true,
    clip: { x: 0, y: 0, width: size.width, height: size.height, scale: 0.35 },
  });
  writeFileSync(`${OUT}/${p.name}_mobile_full.jpg`, Buffer.from(full.data, 'base64'));
}

ws.close();
chrome.kill();
console.log('done');
