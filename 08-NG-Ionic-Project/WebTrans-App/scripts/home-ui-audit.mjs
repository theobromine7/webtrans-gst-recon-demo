import { spawn } from 'node:child_process';
import { mkdir, writeFile } from 'node:fs/promises';
import { setTimeout as delay } from 'node:timers/promises';

const chromePath = 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
const port = 9333;
const outDir = new URL('../artifacts/home-ui-audit/', import.meta.url);
await mkdir(outDir, { recursive: true });

const chrome = spawn(chromePath, [
  '--headless=new', '--disable-gpu', '--no-first-run', '--hide-scrollbars',
  '--force-device-scale-factor=1', `--remote-debugging-port=${port}`,
  `--user-data-dir=${new URL(`../.chrome-home-audit-${Date.now()}/`, import.meta.url).pathname.slice(1)}`,
  'about:blank'
], { stdio: 'ignore' });

async function endpoint(path, options) {
  for (let i = 0; i < 40; i++) {
    try { return await (await fetch(`http://127.0.0.1:${port}${path}`, options)).json(); }
    catch { await delay(250); }
  }
  throw new Error('Chrome DevTools endpoint did not start');
}

await endpoint('/json/version');
const target = await endpoint('/json/new?http://127.0.0.1:8200/domain/home', { method: 'PUT' });
const socket = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((resolve, reject) => { socket.onopen = resolve; socket.onerror = reject; });
let sequence = 0;
const pending = new Map();
let browserErrors = [];
socket.onmessage = ({ data }) => {
  const message = JSON.parse(data);
  if (message.method === 'Runtime.exceptionThrown') browserErrors.push(message.params.exceptionDetails.text || 'Runtime exception');
  if (message.method === 'Log.entryAdded' && ['error', 'warning'].includes(message.params.entry.level)) browserErrors.push(message.params.entry.text);
  if (!message.id || !pending.has(message.id)) return;
  const { resolve, reject } = pending.get(message.id); pending.delete(message.id);
  message.error ? reject(new Error(message.error.message)) : resolve(message.result);
};
const send = (method, params = {}) => new Promise((resolve, reject) => {
  const id = ++sequence; pending.set(id, { resolve, reject });
  socket.send(JSON.stringify({ id, method, params }));
});

await send('Page.enable');
await send('Runtime.enable');
await send('Log.enable');

const sizes = [[360, 800], [412, 915], [1280, 800]];
const themes = ['light', 'dark'];
const results = [];
for (const theme of themes) {
  for (const [width, height] of sizes) {
    browserErrors = [];
    await send('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 1, mobile: width < 600 });
    await send('Emulation.setEmulatedMedia', { features: [
      { name: 'prefers-color-scheme', value: theme },
      { name: 'prefers-reduced-motion', value: 'reduce' }
    ]});
    await send('Page.navigate', { url: 'http://127.0.0.1:8200/domain/home' });
    await delay(2500);
    await send('Runtime.evaluate', { expression: `document.documentElement.classList.toggle('ion-palette-dark', ${theme === 'dark'})` });
    await delay(250);
    const checked = await send('Runtime.evaluate', { returnByValue: true, expression: `(() => {
      const all = s => [...document.querySelectorAll(s)];
      const style = e => getComputedStyle(e);
      const visible = e => !!e && e.getBoundingClientRect().width > 0 && e.getBoundingClientRect().height > 0;
      const cards = all('.kpi-card'); const quick = document.querySelector('.quick-actions');
      const modules = all('.module-card'); const grid = document.querySelector('.module-grid');
      const widgets = all('.widget-card'); const heading = document.querySelector('.section-head h2');
      const icons = all('app-home ion-icon'); const visibleIcons = icons.filter(visible);
      const gridCols = grid ? style(grid).gridTemplateColumns.split(' ').filter(Boolean).length : 0;
      return {
        viewport: innerWidth + 'x' + innerHeight, theme: document.documentElement.classList.contains('ion-palette-dark') ? 'dark' : 'light',
        kpis: cards.length === 3 && cards.every(c => visible(c) && parseFloat(style(c).borderRadius) > 0 && style(c).backgroundColor !== 'rgba(0, 0, 0, 0)'),
        quickActions: !!quick && style(quick).display === 'flex' && ['auto','scroll'].includes(style(quick).overflowX) && all('.quick-actions button').every(b => parseFloat(style(b).borderRadius) > 0 && parseFloat(style(b).paddingLeft) > 0),
        operations: style(grid).display === 'grid' && modules.length === 6 && gridCols === (${width < 600 ? 2 : width < 960 ? 3 : 4}),
        widgets: widgets.length === 4 && widgets.every(w => visible(w) && parseFloat(style(w).borderRadius) > 0 && parseFloat(style(w).paddingLeft) > 0),
        headings: !!heading && parseFloat(style(heading).fontSize) >= 13 && parseInt(style(heading).fontWeight) >= 700,
        icons: visibleIcons.length > 0 && visibleIcons.every(i => Math.min(i.getBoundingClientRect().width, i.getBoundingClientRect().height) >= 16),
        noHorizontalScroll: document.documentElement.scrollWidth <= innerWidth,
        avatar: visible(document.querySelector('app-home .avatar')) && document.querySelector('app-home .avatar').getBoundingClientRect().width >= 44,
        menu: visible(document.querySelector('.hero-nav ion-menu-button')) && document.querySelector('.hero-nav ion-menu-button').getBoundingClientRect().top >= 8,
        clientLogo: visible(document.querySelector('.client-logo img')),
        search: visible(document.querySelector('.hero-search input')),
        scan: visible(document.querySelector('.scan-button')),
        consoleErrors: ${JSON.stringify(browserErrors)}.length,
        columns: gridCols
      };
    })()` });
    const audit = checked.result.value;
    audit.pass = audit.consoleErrors === 0 && Object.entries(audit).filter(([key]) => !['viewport','theme','columns','consoleErrors','pass'].includes(key)).every(([, value]) => value === true);
    results.push(audit);
    const shot = await send('Page.captureScreenshot', { format: 'png', captureBeyondViewport: false });
    await writeFile(new URL(`home-${width}x${height}-${theme}.png`, outDir), Buffer.from(shot.data, 'base64'));
  }
}
await writeFile(new URL('results.json', outDir), JSON.stringify(results, null, 2));
console.table(results);
socket.close(); chrome.kill();
