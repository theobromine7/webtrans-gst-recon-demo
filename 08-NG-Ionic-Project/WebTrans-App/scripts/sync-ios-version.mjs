#!/usr/bin/env node
// Stamps the iOS project's version from app-versions.json, so iOS uses the SAME single source of
// truth as Android (android/app/build.gradle reads the same file). The last entry in
// app-versions.json is the build being made; this writes its versionName -> MARKETING_VERSION and
// its versionCode -> CURRENT_PROJECT_VERSION into ios/App/App.xcodeproj/project.pbxproj.
//
// Why iOS needs this and Android does not: Gradle reads the JSON live at build time, but Xcode has
// the numbers baked into the pbxproj, so they must be written in. This runs automatically from
// scripts/new-release.mjs (so a new release updates both platforms at once); run it directly before
// `npx cap sync ios` if the pbxproj ever drifts:
//   node scripts/sync-ios-version.mjs
import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const logFile = join(root, 'app-versions.json');
const pbxproj = join(root, 'ios', 'App', 'App.xcodeproj', 'project.pbxproj');

const fail = (message) => { console.error(`[sync-ios-version] ${message}`); process.exit(1); };

const release = JSON.parse(readFileSync(logFile, 'utf8')).releases?.at(-1);
if (!release) fail('app-versions.json has no releases');

const versionName = String(release.versionName ?? '');
const versionCode = Number(release.versionCode);
if (!/^\d+\.\d+(\.\d+)?$/.test(versionName)) fail(`bad versionName "${versionName}" (expected e.g. 2.0.0)`);
if (!Number.isInteger(versionCode) || versionCode < 1) fail(`bad versionCode "${release.versionCode}" (expected a positive integer)`);

const before = readFileSync(pbxproj, 'utf8');
// Both the Debug and Release build configs carry these keys; replace every occurrence so they stay in step.
const after = before
  .replace(/MARKETING_VERSION = [^;]+;/g, `MARKETING_VERSION = ${versionName};`)
  .replace(/CURRENT_PROJECT_VERSION = [^;]+;/g, `CURRENT_PROJECT_VERSION = ${versionCode};`);

if (!/MARKETING_VERSION = /.test(before) || !/CURRENT_PROJECT_VERSION = /.test(before)) {
  fail('could not find MARKETING_VERSION / CURRENT_PROJECT_VERSION in project.pbxproj');
}

if (after === before) {
  console.log(`[sync-ios-version] iOS already at ${versionName} (build ${versionCode}) — no change`);
} else {
  writeFileSync(pbxproj, after);
  console.log(`[sync-ios-version] iOS set to ${versionName} (build ${versionCode}) from app-versions.json`);
}
