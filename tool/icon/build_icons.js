// Generates Scam Shield launcher icon PNGs from SVG using headless Microsoft Edge.
// Usage: node tool/icon/build_icons.js   (run from the scam_shield folder)
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const outDir = path.resolve(__dirname, '..', '..', 'assets', 'icon');
const edge = 'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe';

const defs = `
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#0B1B3F"/>
      <stop offset="1" stop-color="#1E3A8A"/>
    </linearGradient>
    <radialGradient id="glow" cx="0.5" cy="0.45" r="0.5">
      <stop offset="0" stop-color="#38BDF8" stop-opacity="0.35"/>
      <stop offset="1" stop-color="#38BDF8" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="shield" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#22D3EE"/>
      <stop offset="1" stop-color="#10B981"/>
    </linearGradient>
    <linearGradient id="shine" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#FFFFFF" stop-opacity="0.35"/>
      <stop offset="0.5" stop-color="#FFFFFF" stop-opacity="0"/>
    </linearGradient>
    <filter id="shadow" x="-20%" y="-20%" width="140%" height="140%">
      <feDropShadow dx="0" dy="18" stdDeviation="22" flood-color="#020617" flood-opacity="0.55"/>
    </filter>
  </defs>`;

const background = (rx) => `
  <rect width="1024" height="1024" rx="${rx}" fill="url(#bg)"/>
  <rect width="1024" height="1024" rx="${rx}" fill="url(#glow)"/>`;

const shieldPath = 'M512 170 C610 225 700 245 792 250 L792 500 C792 680 670 800 512 870 C354 800 232 680 232 500 L232 250 C324 245 414 225 512 170 Z';

const emblem = `
  <g filter="url(#shadow)"><path d="${shieldPath}" fill="url(#shield)"/></g>
  <path d="${shieldPath}" fill="url(#shine)"/>
  <path d="M512 205 C602 254 682 274 760 280 L760 500 C760 662 652 770 512 834 C372 770 264 662 264 500 L264 280 C342 274 422 254 512 205 Z" fill="none" stroke="#FFFFFF" stroke-opacity="0.35" stroke-width="6"/>
  <rect x="352" y="360" width="320" height="240" rx="64" fill="#FFFFFF"/>
  <path d="M410 585 L392 672 L486 598 Z" fill="#FFFFFF"/>
  <g fill="none" stroke="#0B1B3F" stroke-linecap="round" stroke-linejoin="round" stroke-width="26">
    <circle cx="535" cy="398" r="15" stroke-width="14"/>
    <path d="M535 414 L535 505 A45 45 0 0 1 445 505 L445 478"/>
    <path d="M445 478 L470 500"/>
  </g>
  <line x1="414" y1="402" x2="610" y2="558" stroke="#FFFFFF" stroke-width="52" stroke-linecap="round"/>
  <line x1="414" y1="402" x2="610" y2="558" stroke="#EF4444" stroke-width="28" stroke-linecap="round"/>`;

const svg = (body) =>
  `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">${defs}${body}\n</svg>\n`;

// Adaptive icon foreground: emblem scaled into the 66dp-of-108dp safe zone.
const variants = {
  icon: svg(background(224) + emblem),                 // Android legacy icon, rounded square
  icon_ios: svg(background(0) + emblem),               // iOS (system applies the mask, no alpha)
  icon_background: svg(background(0)),                 // Adaptive icon background layer
  icon_foreground: svg(`<g transform="translate(512 512) scale(0.68) translate(-512 -520)">${emblem}</g>`),
};

for (const [name, content] of Object.entries(variants)) {
  const svgFile = path.join(outDir, `${name}.svg`);
  const htmlFile = path.join(outDir, `_${name}.html`);
  const pngFile = path.join(outDir, `${name}.png`);
  fs.writeFileSync(svgFile, content);
  fs.writeFileSync(
    htmlFile,
    `<!doctype html><html><head><style>html,body{margin:0;padding:0;background:transparent;overflow:hidden}svg{display:block}</style></head><body>${content}</body></html>`
  );
  execFileSync(edge, [
    '--headless',
    '--disable-gpu',
    '--hide-scrollbars',
    '--force-device-scale-factor=1',
    '--default-background-color=00000000',
    '--window-size=1024,1024',
    `--screenshot=${pngFile}`,
    'file:///' + htmlFile.replace(/\\/g, '/'),
  ], { stdio: 'ignore' });
  fs.unlinkSync(htmlFile);
  console.log(`${name}.png  ${fs.statSync(pngFile).size} bytes`);
}
