// set-virtual-path.js
const fs = require('fs');
const path = require('path');
const { clientTitles } = require('./src/environments/client-config.js');

if (process.argv.length < 3) {
  console.error('Usage: node set-virtual-path.js <path-to-index.html> [--MergedDotNetCoreVirtualPath <value>] [--CLIENTCODE <value>] [--SUB_legacyBasePath <value>]');
  console.error('Examples:');
  console.error('  node set-virtual-path.js dist/angular/index.html --MergedDotNetCoreVirtualPath ngapp --CLIENTCODE CTS --SUB_legacyBasePath ""');
  console.error('  node set-virtual-path.js dist/angular/index.html --CLIENTCODE CTS --SUB_legacyBasePath /legacy');
  console.error('  node set-virtual-path.js dist/angular/index.html --vpath NG --CLIENTCODE CTS');
  process.exit(1);
}

const indexPath = process.argv[2];
let virtualPath = '';
let clientCode = '';
let legacyBasePath = '';

if (!fs.existsSync(indexPath)) {
  console.error('index.html not found:', indexPath);
  process.exit(1);
}

// Parse command line arguments for flags
for (let i = 3; i < process.argv.length; i++) {
  const arg = process.argv[i];
  if (arg === '--vpath' || arg === '--virtualPath') {
    if (i + 1 < process.argv.length) {
      virtualPath = process.argv[i + 1];
      i++; // Skip the next argument as it's the value
    } else {
      console.error('Error: --MergedDotNetCoreVirtualPath requires a value');
      process.exit(1);
    }
  } else if (arg === '--CLIENTCODE' || arg === '--clientCode' || arg === '--clientcode') {
    if (i + 1 < process.argv.length) {
      clientCode = process.argv[i + 1];
      i++; // Skip the next argument as it's the value
    } else {
      console.error('Error: --CLIENTCODE requires a value');
      process.exit(1);
    }
  } else if (arg === '--SUB_legacyBasePath' || arg === '--sub_legacyBasePath') {
    if (i + 1 < process.argv.length) {
      legacyBasePath = process.argv[i + 1];
      i++; // Skip the next argument as it's the value
    } else {
      console.error('Error: --SUB_legacyBasePath requires a value');
      process.exit(1);
    }
  } else {
    console.error(`Error: Unknown argument '${arg}'`);
    console.error('Usage: node set-virtual-path.js <path-to-index.html> [--vpath <value>] [--CLIENTCODE <value>] [--SUB_legacyBasePath <value>]');
    process.exit(1);
  }
}

let html = fs.readFileSync(indexPath, 'utf8');

// Set MergedDotNetCoreVirtualPath if virtualPath is provided
if (virtualPath) {
  html = html.replace(
    /(<meta property="MergedDotNetCoreVirtualPath" content=")[^"]*(")/,
    `$1${virtualPath}$2`
  );
}
// Set SUB_legacyBasePath if legacyBasePath is provided
if (legacyBasePath !== undefined) {
  html = html.replace(
    /(<meta property="SUB_legacyBasePath" content=")[^"]*(")/ ,
    `$1${legacyBasePath}$2`
  );
}
// Set title based on clientCode
const title = clientTitles[clientCode] || 'WebtransAngular';
html = html.replace(
  /(<title>)[^<]*(<\/title>)/,
  `$1${title}$2`
);

// Add or update client-code meta tag
if (clientCode) {
  const metaTag = `<meta name="client-code" content="${clientCode}">`;
  if (html.includes('<meta name="client-code"')) {
    html = html.replace(
      /<meta name="client-code" content="[^"]*">/,
      metaTag
    );
  } else {
    // Insert after the title or somewhere in head
    html = html.replace(
      /(<\/title>)/,
      `$1\n  ${metaTag}`
    );
  }
}

fs.writeFileSync(indexPath, html, 'utf8');
if (virtualPath) {
  console.log('MergedDotNetCoreVirtualPath set to:', virtualPath);
}
if (legacyBasePath !== undefined) {
  console.log('SUB_legacyBasePath set to:', legacyBasePath);
}
if (clientCode) {
  console.log('Client code set to:', clientCode);
  console.log('Title set to:', title);
}