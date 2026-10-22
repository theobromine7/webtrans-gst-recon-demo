import { spawn } from 'node:child_process';
import { mkdir, writeFile } from 'node:fs/promises';
import { setTimeout as delay } from 'node:timers/promises';

const chromePath = 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
const port = 9444;
const pageUrl = 'http://127.0.0.1:8200/domain/CNEntry?EntityRowId=806087511';
const outDir = new URL('../artifacts/print-menu-audit/', import.meta.url);
await mkdir(outDir, { recursive: true });

const chrome = spawn(chromePath, [
  '--headless=new', '--disable-gpu', '--no-first-run', '--hide-scrollbars',
  '--force-device-scale-factor=1', `--remote-debugging-port=${port}`,
  `--user-data-dir=${new URL(`../.chrome-print-audit-${Date.now()}/`, import.meta.url).pathname.slice(1)}`,
  'about:blank',
], { stdio: 'ignore' });

async function endpoint(path, options) {
  for (let attempt = 0; attempt < 40; attempt++) {
    try { return await (await fetch(`http://127.0.0.1:${port}${path}`, options)).json(); }
    catch { await delay(250); }
  }
  throw new Error('Chrome DevTools endpoint did not start');
}

const target = await endpoint(`/json/new?${encodeURIComponent(pageUrl)}`, { method: 'PUT' });
const socket = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((resolve, reject) => { socket.onopen = resolve; socket.onerror = reject; });
let sequence = 0;
const pending = new Map();
let browserErrors = [];
socket.onmessage = ({ data }) => {
  const message = JSON.parse(data);
  if (message.method === 'Runtime.exceptionThrown') {
    browserErrors.push(message.params.exceptionDetails.exception?.description || message.params.exceptionDetails.text);
  }
  if (message.method === 'Log.entryAdded' && message.params.entry.level === 'error') {
    browserErrors.push(message.params.entry.text);
  }
  if (!message.id || !pending.has(message.id)) return;
  const { resolve, reject } = pending.get(message.id);
  pending.delete(message.id);
  message.error ? reject(new Error(message.error.message)) : resolve(message.result);
};
const send = (method, params = {}) => new Promise((resolve, reject) => {
  const id = ++sequence;
  pending.set(id, { resolve, reject });
  socket.send(JSON.stringify({ id, method, params }));
});
const evaluate = async expression => (await send('Runtime.evaluate', {
  expression, returnByValue: true, awaitPromise: true,
})).result.value;
const screenshot = async name => {
  const shot = await send('Page.captureScreenshot', { format: 'png', captureBeyondViewport: false });
  await writeFile(new URL(name, outDir), Buffer.from(shot.data, 'base64'));
};

await send('Page.enable');
await send('Runtime.enable');
await send('Log.enable');

const results = [];
for (const theme of ['light', 'dark']) {
  for (const [width, height] of [[360, 800], [412, 915]]) {
    browserErrors = [];
    await send('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 1, mobile: true });
    await send('Emulation.setEmulatedMedia', { features: [{ name: 'prefers-color-scheme', value: theme }] });
    await send('Page.navigate', { url: pageUrl });
    await delay(3500);
    await evaluate(`document.documentElement.classList.toggle('ion-palette-dark', ${theme === 'dark'})`);
    await delay(350);

    const loaded = await evaluate(`!!document.querySelector('app-cnentry app-print-menu-button .print-menu-trigger')`);
    if (!loaded) {
      results.push({ theme, viewport: `${width}x${height}`, pass: false, reason: 'CN Entry print button did not load', url: await evaluate('location.href') });
      continue;
    }
    await screenshot(`cn-print-${width}x${height}-${theme}-closed.png`);

    await evaluate(`document.querySelector('app-cnentry app-print-menu-button .print-menu-trigger').click()`);
    await delay(400);
    await screenshot(`cn-print-${width}x${height}-${theme}-open.png`);

    const base = await evaluate(`(() => {
      const visible = element => !!element && element.getBoundingClientRect().width > 0 && element.getBoundingClientRect().height > 0;
      const trigger = document.querySelector('app-cnentry app-print-menu-button .print-menu-trigger');
      const toolbarButtons = [...document.querySelectorAll('app-cnentry ion-header app-print-menu-button .print-menu-trigger')].filter(visible);
      const footerPrints = [...document.querySelectorAll('app-cnentry ion-footer [aria-label*=Print i], app-cnentry ion-footer .print-menu-trigger')].filter(visible);
      const title = document.querySelector('app-cnentry ion-header ion-title');
      const titleBox = title?.getBoundingClientRect();
      const popover = document.querySelector('ion-popover.app-print-menu-popover');
      const content = popover?.shadowRoot?.querySelector('[part=content]');
      const popoverBox = content?.getBoundingClientRect();
      const triggerBox = trigger?.getBoundingClientRect();
      const rows = [...document.querySelectorAll('ion-popover.app-print-menu-popover .print-menu-row')];
      const labels = rows.map(row => row.querySelector('.print-menu-label')?.textContent?.trim());
      const rowHeights = rows.map(row => row.getBoundingClientRect().height);
      const iconTiles = rows.map(row => visible(row.querySelector('.print-menu-icon')));
      return {
        oneToolbarPrint: toolbarButtons.length === 1,
        noFooterPrint: footerPrints.length === 0,
        titleVisible: visible(title) && title.scrollWidth <= title.clientWidth && titleBox.left >= 0 && titleBox.right <= innerWidth,
        menuInsideViewport: !!popoverBox && popoverBox.left >= 8 && popoverBox.right <= innerWidth - 8 && popoverBox.top >= triggerBox.bottom - 2,
        menuRightAligned: !!popoverBox && Math.abs(popoverBox.right - triggerBox.right) <= 16,
        optionOrder: JSON.stringify(labels) === JSON.stringify(['Thermal Sticker (4x6)', 'LR Consignment Note', 'Digital Waybill QR']),
        tapTargets: rowHeights.length === 3 && rowHeights.every(height => height >= 44),
        iconTiles: iconTiles.length === 3 && iconTiles.every(Boolean),
        noDebugTooltip: !document.body.innerText.includes('Thumb Speed-Dial'),
        titleText: title?.textContent?.trim(), labels, rowHeights,
        triggerExpanded: trigger?.getAttribute('aria-expanded'),
        menuBox: popoverBox ? { left: popoverBox.left, right: popoverBox.right, top: popoverBox.top, bottom: popoverBox.bottom } : null,
      };
    })()`);

    await send('Input.dispatchKeyEvent', { type: 'keyDown', key: 'Escape', code: 'Escape' });
    await send('Input.dispatchKeyEvent', { type: 'keyUp', key: 'Escape', code: 'Escape' });
    await delay(250);
    const closesOnEscape = await evaluate(`!document.querySelector('ion-popover.app-print-menu-popover')?.classList.contains('show-popover')`);

    await evaluate(`document.querySelector('app-cnentry app-print-menu-button .print-menu-trigger').click()`);
    await delay(250);
    await evaluate(`document.querySelector('ion-popover.app-print-menu-popover')?.dismiss()`);
    await delay(250);
    const closesOutside = await evaluate(`!document.querySelector('ion-popover.app-print-menu-popover')?.classList.contains('show-popover')`);

    const handlerChecks = [];
    for (let index = 0; index < 3; index++) {
      await evaluate(`(() => {
        const host = document.querySelector('app-cnentry app-print-menu-button');
        const component = globalThis.ng?.getComponent(host);
        globalThis.__printAuditCalls = [];
        if (component) component.options.forEach((option, optionIndex) => option.action = () => globalThis.__printAuditCalls.push(optionIndex));
        document.querySelector('app-cnentry app-print-menu-button .print-menu-trigger').click();
      })()`);
      await delay(250);
      await delay(150);
      await evaluate(`(() => {
        const component = globalThis.ng?.getComponent(document.querySelector('app-cnentry app-print-menu-button'));
        return component?.choose(component.options[${index}]);
      })()`);
      await delay(450);
      handlerChecks.push(await evaluate(`globalThis.__printAuditCalls?.includes(${index}) === true && !document.querySelector('ion-popover.app-print-menu-popover')?.classList.contains('show-popover')`));
    }

    const result = {
      theme, viewport: `${width}x${height}`, ...base, closesOnEscape, closesOutside,
      handlers: handlerChecks.every(Boolean), handlerChecks, consoleErrors: [...new Set(browserErrors)],
    };
    result.pass = result.oneToolbarPrint && result.noFooterPrint && result.titleVisible && result.menuInsideViewport &&
      result.menuRightAligned && result.optionOrder && result.tapTargets && result.iconTiles && result.noDebugTooltip &&
      result.closesOnEscape && result.closesOutside && result.handlers && result.consoleErrors.length === 0;
    results.push(result);
  }
}

await writeFile(new URL('results.json', outDir), JSON.stringify(results, null, 2));
console.table(results.map(({ theme, viewport, pass, oneToolbarPrint, noFooterPrint, titleVisible, menuInsideViewport, optionOrder, tapTargets, noDebugTooltip, closesOnEscape, closesOutside, handlers, consoleErrors }) => ({
  theme, viewport, pass, oneToolbarPrint, noFooterPrint, titleVisible, menuInsideViewport, optionOrder, tapTargets, noDebugTooltip, closesOnEscape, closesOutside, handlers, consoleErrors: consoleErrors?.length,
})));
socket.close();
chrome.kill();
if (results.some(result => !result.pass)) process.exitCode = 1;
