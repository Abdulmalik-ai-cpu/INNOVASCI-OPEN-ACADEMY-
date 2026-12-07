#!/usr/bin/env node
// Guard: each app ships the icons and metadata files its layout advertises.
import { existsSync, readFileSync } from 'node:fs';

const apps = {
  www: '',
  apply: '/apply',
  learn: '/learn',
  staff: '/staff',
  verify: '/verify',
};

const assets = [
  'favicon.ico',
  'icon-blue-32.png',
  'icon-blue-192.png',
  'icon-blue-180.png',
  'icon-blue-512.png',
  'manifest.json',
  'og-image.png',
];

const problems = [];

for (const app of Object.keys(apps)) {
  for (const asset of assets) {
    const path = `apps/${app}/public/${asset}`;
    if (!existsSync(path)) problems.push(`${path} is missing`);
  }

  const layout = readFileSync(`apps/${app}/src/app/layout.tsx`, 'utf8');
  for (const asset of assets.filter((name) => name !== 'icon-blue-512.png')) {
    if (!layout.includes(`\${basePath}/${asset}`)) {
      problems.push(`${app} layout does not resolve ${asset} through basePath`);
    }
  }

  const dockerfile = readFileSync(`apps/${app}/Dockerfile`, 'utf8');
  if (!dockerfile.includes(`/app/apps/${app}/public ./public`)) {
    problems.push(`${app} Dockerfile does not copy public assets`);
  }

  try {
    JSON.parse(readFileSync(`apps/${app}/public/manifest.json`, 'utf8'));
  } catch {
    problems.push(`apps/${app}/public/manifest.json is not valid JSON`);
  }
}

if (problems.length) {
  console.error('App asset guard failed:');
  for (const problem of problems) console.error(' - ' + problem);
  process.exit(1);
}

console.log('App asset guard passed.');
