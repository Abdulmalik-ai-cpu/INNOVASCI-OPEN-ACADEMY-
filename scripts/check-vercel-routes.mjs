#!/usr/bin/env node
// Guard: every service in vercel.json is publicly routable at its own base path.
// A rewrite such as "/apply/(.*)" does not match the bare "/apply" request, so a
// service without an exact-path rewrite is unreachable at its root.
import { readFileSync } from 'node:fs';

const manifest = JSON.parse(readFileSync('vercel.json', 'utf8'));
const services = manifest.services ?? {};
const rewrites = manifest.rewrites ?? [];
const problems = [];

const fallbackService = 'www';

for (const [name, service] of Object.entries(services)) {
  if (name === fallbackService) continue;

  const root = service.root ?? `apps/${name}`;
  const config = readFileSync(`${root}/next.config.js`, 'utf8');
  const match = config.match(/basePath\s*[:=]\s*['"]([^'"]+)['"]/);

  if (!match) {
    problems.push(`${name} next.config.js does not declare a basePath`);
    continue;
  }

  const basePath = match[1];
  if (basePath !== `/${name}`) {
    problems.push(`${name} basePath is ${basePath}, expected /${name}`);
  }

  for (const source of [basePath, `${basePath}/(.*)`]) {
    const routed = rewrites.some(
      (rewrite) => rewrite.source === source && rewrite.destination?.service === name
    );
    if (!routed) {
      problems.push(`${name} has no rewrite for ${source}`);
    }
  }
}

const fallback = rewrites[rewrites.length - 1];
if (fallback?.source !== '/(.*)' || fallback?.destination?.service !== fallbackService) {
  problems.push(`the last rewrite must send /(.*) to the ${fallbackService} service`);
}

for (const rewrite of rewrites) {
  const target = rewrite.destination?.service;
  if (target && !services[target]) {
    problems.push(`rewrite ${rewrite.source} targets unknown service ${target}`);
  }
}

for (const name of Object.keys(services)) {
  if (!rewrites.some((rewrite) => rewrite.destination?.service === name)) {
    problems.push(`service ${name} is never routed to`);
  }
}

if (problems.length) {
  console.error('Vercel route guard failed:');
  for (const problem of problems) console.error(' - ' + problem);
  process.exit(1);
}

console.log('Vercel route guard passed.');
