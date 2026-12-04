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

// Approved RGB values (for rgba/hsla variants)
const APPROVED_RGB = new Set([
  '120, 10, 250',   // purple
  '6, 127, 242',    // blue
  '3, 93, 247',     // deepBlue
  '3, 201, 202',    // cyan
  '58, 49, 248',    // electricBlue
  '255, 255, 255',  // white
  '16, 42, 114',    // darkNavy
]);

// Approved named CSS colors (map to approved hex)
const APPROVED_NAMED = new Set([
  'white',  // #FFFFFF
]);

// File extensions to check
const EXTENSIONS = ['.ts', '.tsx', '.js', '.jsx', '.css', '.scss'];

// Directories to ignore
const IGNORE_DIRS = ['node_modules', '.git', '.next', 'dist', 'build', 'coverage'];

// Files to ignore
const IGNORE_FILES = ['certificate.html', 'css.html', 'enrolment_confirmation.html', 'exam_slip.html', 'invoice.html', 'letterhead.html'];

// Regex to find color values (hex, rgb, hsl, named colors)
const COLOR_REGEX = /(#[0-9a-fA-F]{3,8}|rgb\([^)]+\)|rgba\([^)]+\)|hsl\([^)]+\)|hsla\([^)]+\)|(?:color|background|border|fill|stroke)\s*:\s*[^;}]*(?:red|green|blue|yellow|orange|purple|pink|teal|indigo|gray|grey|black|white)(?:\s|;|\}))/gi;

function shouldCheckFile(filePath) {
  const ext = path.extname(filePath);
  if (!EXTENSIONS.includes(ext)) return false;

  const parts = filePath.split(path.sep);
  if (parts.some(part => IGNORE_DIRS.includes(part))) return false;

  const fileName = path.basename(filePath);
  if (IGNORE_FILES.includes(fileName)) return false;

  return true;
}

function isApprovedColor(color) {
  // Check exact match
  if (APPROVED_COLORS.has(color)) return true;

  // Check if it's a CSS variable reference
  if (color.startsWith('var(--') || color.startsWith('--colour-')) return true;

  // Check if it's a Tailwind color class (these are compiled away)
  if (color.match(/^(text|bg|border|fill|stroke|ring|outline)-(innovasci|primary|secondary|accent|success|warning|error|info|focus|ai)-/)) return true;

  // Check rgba/rgb variants of approved colors
  const rgbaMatch = color.match(/rgba?\((\d+)\s*,\s*(\d+)\s*,\s*(\d+)(?:\s*,\s*[\d.]+)?\)/);
  if (rgbaMatch) {
    const rgbKey = `${rgbaMatch[1]}, ${rgbaMatch[2]}, ${rgbaMatch[3]}`;
    if (APPROVED_RGB.has(rgbKey)) return true;
  }

  // Check approved named CSS colors
  if (APPROVED_NAMED.has(color.toLowerCase())) return true;

  // Check hsla/hsl variants (convert to rgb would be complex, skip for now)

  return false;
}

function validateColorsInFile(filePath) {
  const content = fs.readFileSync(filePath, 'utf-8');
  const violations = [];

  // Find all color-like patterns
  const matches = content.matchAll(COLOR_REGEX);

  for (const match of matches) {
    const fullMatch = match[0].trim();
    const beforeMatch = content.substring(0, match.index);
    const lineContent = beforeMatch.split('\n').pop() + match[0].split('\n')[0];
    
    // Extract the actual color value from the match
    // For hex colors
    const hexMatch = fullMatch.match(/#[0-9a-fA-F]{3,8}/);
    // For rgb/rgba
    const rgbaMatch = fullMatch.match(/rgba?\([\d\s,.]+\)/);
    // For hsl/hsla
    const hslaMatch = fullMatch.match(/hsla?\([\d\s,.%]+\)/);
    // For named colors in CSS property context
    const namedMatch = fullMatch.match(/\b(red|green|blue|yellow|orange|purple|pink|teal|indigo|gray|grey|black|white)\b/);
    
    const color = hexMatch ? hexMatch[0] : rgbaMatch ? rgbaMatch[0] : hslaMatch ? hslaMatch[0] : namedMatch ? namedMatch[0] : fullMatch;
    
    // Skip if it's in a comment
    if (lineContent.trim().startsWith('//') || lineContent.trim().startsWith('/*') || lineContent.includes('//')) {
      const commentIndex = lineContent.indexOf('//');
      if (commentIndex !== -1 && match.index > beforeMatch.lastIndexOf('\n') + commentIndex) continue;
    }
    
    // Skip template literal references to color constants (e.g., ${colours.deepBlue})
    if (fullMatch.includes('${colours.') || fullMatch.includes('colours.')) continue;
    
    // Skip variable references like colours.deepBlue
    if (fullMatch.match(/colours\.(purple|blue|deepBlue|cyan|electricBlue|white|darkNavy)/)) continue;
    
    // Skip if it's in a string that's a comment-like context
    if (lineContent.includes('Color:') || lineContent.includes('background:') || lineContent.includes('color:')) {
      // These are likely JSDoc comments or style object keys, not actual color values
      const isLikelyComment = lineContent.trim().startsWith('*') || lineContent.includes('//') || lineContent.includes('/*');
      if (isLikelyComment) continue;
    }

    // Skip if it's a CSS variable reference or approved color
    if (isApprovedColor(color)) continue;

    violations.push({
      file: filePath,
      line: beforeMatch.split('\n').length,
      color: color,
      context: match[0].substring(0, 100),
    });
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