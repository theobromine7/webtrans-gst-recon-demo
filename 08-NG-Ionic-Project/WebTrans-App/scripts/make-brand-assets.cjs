/* Derives the neutral WebTrans launcher/splash sources from the "W" of the wordmark.
   Input : assets/w-mark.png  (the W cut out of Webtrans_logo_.png, transparent, 160x107)
   Output: assets/icon-only.png, icon-foreground.png, icon-background.png, splash.png, splash-dark.png,
           src/assets/icon/webtrans-mark.png   (in-app neutral mark)
   Run: node scripts/make-brand-assets.cjs  then  npx @capacitor/assets generate --android */
const sharp = require('sharp');
const ORANGE = '#FFAE02', DARK = '#0F172A';

// Upscale the alpha mask and re-threshold it so the flat-colour W keeps crisp edges at any size.
async function wMask(width) {
  const { data, info } = await sharp('assets/w-mark.png').ensureAlpha().extractChannel(3)
    .resize({ width: width * 2, kernel: 'cubic' }).blur(1.6).linear(5, 128 - 5 * 128).raw().toBuffer({ resolveWithObject: true });
  return sharp(data, { raw: { width: info.width, height: info.height, channels: 1 } })
    .resize({ width }).png().toBuffer();
}
async function coloured(width, color) {
  const { data, info } = await sharp(await wMask(width)).greyscale().raw().toBuffer({ resolveWithObject: true });
  const [r, g, b] = [1, 3, 5].map(i => parseInt(color.slice(i, i + 2), 16));
  const out = Buffer.alloc(info.width * info.height * 4);
  for (let i = 0; i < data.length; i++) { out[i * 4] = r; out[i * 4 + 1] = g; out[i * 4 + 2] = b; out[i * 4 + 3] = data[i]; }
  return sharp(out, { raw: { width: info.width, height: info.height, channels: 4 } }).png().toBuffer();
}
async function onCanvas(size, bg, markColor, markWidth, out) {
  const mark = await coloured(markWidth, markColor);
  const mh = (await sharp(mark).metadata()).height;
  const layers = [{ input: mark, left: Math.round((size - markWidth) / 2), top: Math.round((size - mh) / 2) }];
  const base = bg ? sharp({ create: { width: size, height: size, channels: 4, background: bg } })
                  : sharp({ create: { width: size, height: size, channels: 4, background: { r: 0, g: 0, b: 0, alpha: 0 } } });
  await base.composite(layers).png().toFile(out);
}
(async () => {
  // Adaptive-icon safe zone is the centre 66% (432/1024 diameter circle of the 108dp canvas): keep the W within ~50%.
  await onCanvas(1024, ORANGE, '#FFFFFF', 520, 'assets/icon-only.png');
  await onCanvas(1024, null, '#FFFFFF', 520, 'assets/icon-foreground.png');
  await sharp({ create: { width: 1024, height: 1024, channels: 3, background: ORANGE } }).png().toFile('assets/icon-background.png');
  await onCanvas(2732, '#FFFFFF', ORANGE, 560, 'assets/splash.png');
  await onCanvas(2732, DARK, ORANGE, 560, 'assets/splash-dark.png');
  await onCanvas(512, null, ORANGE, 400, 'src/assets/icon/webtrans-mark.png');
  console.log('brand assets written');
})();
