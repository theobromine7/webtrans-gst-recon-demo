import { spawn } from 'node:child_process';
import { mkdir, writeFile } from 'node:fs/promises';
import { setTimeout as delay } from 'node:timers/promises';

const chromePath = 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
const port = 9555;
const origin = 'http://127.0.0.1:8200';
const savedRowId = '806087511';
const pages = [
  { key: 'cn-new', component: 'app-cnentry', url: `${origin}/domain/CNEntry?EntityRowId=-1` },
  { key: 'cn-saved', component: 'app-cnentry', url: `${origin}/domain/CNEntry?EntityRowId=${savedRowId}` },
  { key: 'short-gc-new', component: 'app-short-gcentry', url: `${origin}/domain/short-gcentry?EntityRowId=-1` },
  { key: 'short-gc-saved', component: 'app-short-gcentry', url: `${origin}/domain/short-gcentry?EntityRowId=${savedRowId}` },
];
const sizes = [[360, 800], [412, 915], [1280, 800]];
const outDir = new URL('../artifacts/entry-header-audit/', import.meta.url);
await mkdir(outDir, { recursive: true });

const chrome = spawn(chromePath, [
  '--headless=new', '--disable-gpu', '--no-first-run', '--hide-scrollbars',
  '--force-device-scale-factor=1', `--remote-debugging-port=${port}`,
  `--user-data-dir=${new URL(`../.chrome-entry-header-${Date.now()}/`, import.meta.url).pathname.slice(1)}`,
  'about:blank',
], { stdio: 'ignore' });

async function endpoint(path, options) {
  for (let attempt = 0; attempt < 40; attempt++) {
    try { return await (await fetch(`http://127.0.0.1:${port}${path}`, options)).json(); }
    catch { await delay(250); }
  }
  throw new Error('Chrome DevTools endpoint did not start');
}
const target = await endpoint('/json/new?about:blank', { method: 'PUT' });
const socket = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((resolve, reject) => { socket.onopen = resolve; socket.onerror = reject; });
let sequence = 0;
let errors = [];
const pending = new Map();
socket.onmessage = ({ data }) => {
  const message = JSON.parse(data);
  if (message.method === 'Runtime.exceptionThrown') errors.push(message.params.exceptionDetails.exception?.description || message.params.exceptionDetails.text);
  if (message.method === 'Log.entryAdded' && message.params.entry.level === 'error') errors.push(message.params.entry.text);
  if (!message.id || !pending.has(message.id)) return;
  const item = pending.get(message.id); pending.delete(message.id);
  message.error ? item.reject(new Error(message.error.message)) : item.resolve(message.result);
};
const send = (method, params = {}) => new Promise((resolve, reject) => {
  const id = ++sequence; pending.set(id, { resolve, reject }); socket.send(JSON.stringify({ id, method, params }));
});
const evaluate = async expression => (await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true })).result.value;
const screenshot = async name => {
  const shot = await send('Page.captureScreenshot', { format: 'png', captureBeyondViewport: false });
  await writeFile(new URL(name, outDir), Buffer.from(shot.data, 'base64'));
};

await send('Page.enable'); await send('Runtime.enable'); await send('Log.enable');
try { await send('Browser.grantPermissions', { origin, permissions: ['clipboardReadWrite', 'clipboardSanitizedWrite'] }); } catch {}

const results = [];
for (const theme of ['light', 'dark']) {
  for (const [width, height] of sizes) {
    for (const page of pages) {
      errors = [];
      await send('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 1, mobile: width < 600 });
      await send('Emulation.setEmulatedMedia', { features: [{ name: 'prefers-color-scheme', value: theme }] });
      await send('Page.navigate', { url: page.url });
      await delay(4500);
      await evaluate(`document.documentElement.classList.toggle('ion-palette-dark', ${theme === 'dark'})`);
      await delay(300);
      const loaded = await evaluate(`!!document.querySelector('${page.component} app-entry-header-card .entry-header-card')`);
      if (!loaded) {
        results.push({ page: page.key, theme, viewport: `${width}x${height}`, pass: false, loaded: false, url: await evaluate('location.href'), consoleErrors: [...new Set(errors)] });
        continue;
      }

      await screenshot(`${page.key}-${width}x${height}-${theme}-auto.png`);
      const autoChecks = await evaluate(`(() => {
        const card = document.querySelector('${page.component} app-entry-header-card');
        const q = selector => card.querySelector(selector);
        const shown = element => !!element && element.getBoundingClientRect().width > 0 && element.getBoundingClientRect().height > 0;
        const inside = element => { const box = element.getBoundingClientRect(); return box.left >= 0 && box.right <= innerWidth && box.top >= 0 && box.bottom <= innerHeight; };
        const checkbox = q('.entry-manual-toggle input');
        const copy = q('.entry-copy');
        const input = q('.entry-number-field input');
        const required = ['.entry-status','.entry-date','.entry-number-label','.entry-mode-badge','.entry-manual-toggle','.entry-number-field','.entry-copy'];
        return {
          allPresent: required.every(selector => shown(q(selector))),
          notClipped: required.every(selector => inside(q(selector))),
          autoReadonly: input.readOnly && q('.entry-mode-badge').textContent.trim() === 'Auto-generated',
          toggleHeight: q('.entry-manual-toggle').getBoundingClientRect().height >= 44,
          copyHeight: copy.getBoundingClientRect().height >= 44,
          cardMetrics: { width: card.getBoundingClientRect().width, padding: getComputedStyle(q('.entry-header-card')).padding, font: getComputedStyle(q('.entry-number-field input')).fontSize },
          number: input.value,
          copyDisabled: copy.disabled,
          checkboxDisabled: checkbox.disabled,
        };
      })()`);

      const toggleChecks = await evaluate(`(() => {
        const card = document.querySelector('${page.component} app-entry-header-card');
        const checkbox = card.querySelector('.entry-manual-toggle input');
        checkbox.click();
        return new Promise(resolve => setTimeout(() => {
          const input = card.querySelector('.entry-number-field input');
          const manual = !input.readOnly && card.querySelector('.entry-mode-badge').textContent.trim() === 'Manual';
          input.value = '998877'; input.dispatchEvent(new Event('input', { bubbles:true }));
          checkbox.click();
          setTimeout(() => resolve({ manual, autoAgain: input.readOnly && card.querySelector('.entry-mode-badge').textContent.trim() === 'Auto-generated' }), 50);
        }, 50));
      })()`);

      await evaluate(`document.querySelector('${page.component} app-entry-header-card .entry-manual-toggle input').click()`);
      await delay(100);
      await screenshot(`${page.key}-${width}x${height}-${theme}-manual.png`);

      const copyChecks = await evaluate(`(() => {
        const host = document.querySelector('${page.component} app-entry-header-card');
        const component = globalThis.ng?.getComponent(host);
        component.numberValue = '998877';
        component.copyNumber();
        return new Promise(resolve => setTimeout(async () => {
          let clipboard = ''; try { clipboard = await navigator.clipboard.readText(); } catch {}
          resolve({ clipboard: clipboard === '998877', confirmation: component.copied === true || document.body.innerText.includes('Copied') });
        }, 250));
      })()`);

      const result = {
        page: page.key, theme, viewport: `${width}x${height}`, loaded: true,
        ...autoChecks, toggle: toggleChecks.manual && toggleChecks.autoAgain,
        copy: copyChecks.clipboard && copyChecks.confirmation,
        validationRegion: !!(await evaluate(`document.querySelector('${page.component} app-entry-header-card .entry-number-error')`)),
        consoleErrors: [...new Set(errors)],
      };
      result.pass = result.allPresent && result.notClipped && result.autoReadonly && result.toggle && result.copy && result.toggleHeight && result.copyHeight && result.consoleErrors.length === 0;
      results.push(result);
    }
  }
}

const comparable = {};
for (const result of results.filter(item => item.loaded)) {
  const key = `${result.theme}-${result.viewport}`;
  comparable[key] ||= [];
  comparable[key].push(result.cardMetrics);
}
const identicalMetrics = Object.values(comparable).every(group => group.every(metric => JSON.stringify(metric) === JSON.stringify(group[0])));
await writeFile(new URL('results.json', outDir), JSON.stringify({ identicalMetrics, results }, null, 2));
console.table(results.map(({ page, theme, viewport, pass, loaded, allPresent, notClipped, autoReadonly, toggle, copy, toggleHeight, copyHeight, consoleErrors }) => ({ page, theme, viewport, pass, loaded, allPresent, notClipped, autoReadonly, toggle, copy, toggleHeight, copyHeight, consoleErrors: consoleErrors?.length })));
console.log('Identical shared-component metrics:', identicalMetrics);
socket.close(); chrome.kill();
if (!identicalMetrics || results.some(result => !result.pass)) process.exitCode = 1;
