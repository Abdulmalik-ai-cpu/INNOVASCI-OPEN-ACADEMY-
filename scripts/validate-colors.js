#!/usr/bin/env node
/**
 * Color Token Validation Script
 * Validates that only approved color tokens are used in the codebase
 * Fails CI if unauthorized colors are detected
 */

const fs = require('fs');
const path = require('path');

// Approved color tokens (the seven colors + semantic aliases)
const APPROVED_COLORS = new Set([
  // Primary palette
  '#780AFA', // purple
  '#067FF2', // blue
  '#035DF7', // deepBlue
  '#03C9CA', // cyan
  '#3A31F8', // electricBlue
  '#FFFFFF', // white
  '#102A72', // darkNavy

  // Semantic aliases (these resolve to the above)
  'var(--colour-primary)',
  'var(--colour-secondary)',
  'var(--colour-accent)',
  'var(--colour-background)',
  'var(--colour-surface)',
  'var(--colour-text)',
  'var(--colour-text-muted)',
  'var(--colour-link)',
  'var(--colour-focus)',
  'var(--colour-ai)',
  'var(--colour-success)',
  'var(--colour-warning)',
  'var(--colour-error)',
  'var(--colour-info)',

  // CSS custom property references
  '--colour-purple',
  '--colour-blue',
  '--colour-deep-blue',
  '--colour-cyan',
  '--colour-electric-blue',
  '--colour-white',
  '--colour-dark-navy',
]);

// File extensions to check
const EXTENSIONS = ['.ts', '.tsx', '.js', '.jsx', '.css', '.scss', '.html'];

// Directories to ignore
const IGNORE_DIRS = ['node_modules', '.git', '.next', 'dist', 'build', 'coverage'];

// Regex to find color values (hex, rgb, hsl, named colors)
const COLOR_REGEX = /(#[0-9a-fA-F]{3,8}|rgb\([^)]+\)|rgba\([^)]+\)|hsl\([^)]+\)|hsla\([^)]+\)|(?:color|background|border|fill|stroke)\s*:\s*[^;}]*(?:red|green|blue|yellow|orange|purple|pink|teal|indigo|gray|grey|black|white)(?:\s|;|})/gi;

function shouldCheckFile(filePath) {
  const ext = path.extname(filePath);
  if (!EXTENSIONS.includes(ext)) return false;

  const parts = filePath.split(path.sep);
  return !parts.some(part => IGNORE_DIRS.includes(part));
}

function isApprovedColor(color) {
  // Check exact match
  if (APPROVED_COLORS.has(color)) return true;

  // Check if it's a CSS variable reference
  if (color.startsWith('var(--') || color.startsWith('--colour-')) return true;

  // Check if it's a Tailwind color class (these are compiled away)
  if (color.match(/^(text|bg|border|fill|stroke|ring|outline)-(innovasci|primary|secondary|accent|success|warning|error|info|focus|ai)-/)) return true;

  return false;
}

function validateColorsInFile(filePath) {
  const content = fs.readFileSync(filePath, 'utf-8');
  const violations = [];

  // Find all color-like patterns
  const matches = content.matchAll(COLOR_REGEX);

  for (const match of matches) {
    const color = match[0].trim();
    // Skip if it's in a comment or string that's clearly not a color definition
    if (!isApprovedColor(color)) {
      violations.push({
        file: filePath,
        line: content.substring(0, match.index).split('\n').length,
        color: color,
        context: match[0].substring(0, 100),
      });
    }
  }

  return violations;
}

function findFiles(dir, fileList = []) {
  const files = fs.readdirSync(dir);

  for (const file of files) {
    const filePath = path.join(dir, file);
    const stat = fs.statSync(filePath);

    if (stat.isDirectory()) {
      if (!IGNORE_DIRS.includes(file)) {
        findFiles(filePath, fileList);
      }
    } else if (shouldCheckFile(filePath)) {
      fileList.push(filePath);
    }
  }

  return fileList;
}

function main() {
  console.log('🔍 Validating color tokens...\n');

  const rootDir = process.cwd();
  const files = findFiles(rootDir);
  let totalViolations = 0;

  for (const file of files) {
    const violations = validateColorsInFile(file);
    if (violations.length > 0) {
      console.log(`❌ ${file}:`);
      for (const v of violations) {
        console.log(`  Line ${v.line}: Unauthorized color "${v.color}"`);
        console.log(`  Context: ${v.context}`);
      }
      totalViolations += violations.length;
    }
  }

  console.log('\n' + '='.repeat(50));
  if (totalViolations === 0) {
    console.log('✅ All color tokens are approved!');
    process.exit(0);
  } else {
    console.log(`❌ Found ${totalViolations} color token violation(s)`);
    console.log('\nApproved colors (the seven colours only):');
    console.log('  #780AFA (purple)');
    console.log('  #067FF2 (blue)');
    console.log('  #035DF7 (deepBlue)');
    console.log('  #03C9CA (cyan)');
    console.log('  #3A31F8 (electricBlue)');
    console.log('  #FFFFFF (white)');
    console.log('  #102A72 (darkNavy)');
    console.log('\nUse semantic aliases (var(--colour-primary), etc.) or Tailwind classes.');
    process.exit(1);
  }
}

main();