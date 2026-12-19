#!/usr/bin/env node
// Verifies WCAG AA contrast for core foreground/background pairs in both themes.
// Run: `node scripts/check-contrast.mjs`
import { readFileSync } from "node:fs";
import { composite, parseHex, resolveTokens } from "../packages/tokens/src/resolve.mjs";

// Aliases may be references ({color.ink.900}) — check the resolved values.
const tokens = resolveTokens(
  JSON.parse(readFileSync(new URL("../packages/tokens/src/tokens.json", import.meta.url), "utf8"))
);

function hexToRgb(hex) {
  const { r, g, b } = parseHex(hex);
  return [r, g, b];
}
function lum([r, g, b]) {
  const c = [r, g, b].map(v => {
    v /= 255;
    return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
  });
  return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
}
function ratio(fg, bg) {
  // A translucent foreground is judged as it renders: flattened over the background.
  const l1 = lum(hexToRgb(composite(fg, bg)));
  const l2 = lum(hexToRgb(bg));
  const [a, b] = l1 > l2 ? [l1, l2] : [l2, l1];
  return (a + 0.05) / (b + 0.05);
}

const pairs = [
  ["fg-primary", "bg-surface"],
  ["fg-secondary", "bg-surface"],
  ["fg-muted", "bg-surface"],
  ["fg-primary", "bg-canvas"],
  ["fg-muted", "bg-subtle"],
  ["brand-primary", "bg-surface"],
  // Button primary label — must stay readable in both themes.
  ["fg-inverse", "brand-primary"],
  // Every text tier on every surface it is used on.
  ["fg-muted", "bg-canvas"],
  ["fg-muted", "bg-elevated"],
  ["fg-secondary", "bg-canvas"],
  ["fg-secondary", "bg-subtle"],
  ["fg-secondary", "bg-elevated"],
  ["fg-primary", "bg-subtle"],
  ["fg-primary", "bg-elevated"],
  ["fg-inverse", "bg-inverse"],
  // Recessed tracks (segmented tabs): the idle label sits on the inset fill.
  ["fg-muted", "bg-inset"],
  ["fg-primary", "bg-inset"]
];

let fail = 0;
function check(label, fgHex, bgHex, min) {
  const r = ratio(fgHex, bgHex);
  const ok = r >= min;
  if (!ok) fail++;
  console.log(`${ok ? "✓" : "✗"} ${label} → ${r.toFixed(2)}${ok ? "" : `  <— below ${min}`}`);
}

for (const theme of ["light", "dark"]) {
  console.log(`\n── ${theme.toUpperCase()} · aliases ──`);
  for (const [fg, bg] of pairs) {
    check(`${fg} on ${bg}`, tokens.alias[theme][fg], tokens.alias[theme][bg], 4.5);
  }

  // Status chips (Badge/Tag/Alert): text on tinted bg must pass AA text (4.5),
  // the base color on the tinted bg must pass non-text 3:1 (icons, dots).
  const sem = theme === "light" ? tokens.color.semantic : tokens.color.semanticDark;
  const surface = tokens.alias[theme]["bg-surface"];
  console.log(`\n── ${theme.toUpperCase()} · status ──`);
  for (const tone of ["success", "warning", "danger", "info"]) {
    const base = sem[tone].$value;
    const bg = sem[`${tone}-bg`].$value;
    const text = sem[`${tone}-text`].$value;
    check(`${tone}-text on ${tone}-bg`, text, bg, 4.5);
    check(`${tone}-text on bg-surface`, text, surface, 4.5);
    check(`${tone} (icon) on ${tone}-bg`, base, bg, 3);
    check(`${tone} (icon) on bg-surface`, base, surface, 3);
    check(`${tone}-text on bg-canvas`, text, tokens.alias[theme]["bg-canvas"], 4.5);
  }
  // Accent hues: a label in the hue reads on its chip, its wash and the neutral
  // surfaces; the solid reads as a non-text mark on all of them and under an
  // inverse glyph; every text tier stays readable on the wash.
  console.log(`\n── ${theme.toUpperCase()} · accents ──`);
  const canvas = tokens.alias[theme]["bg-canvas"];
  for (const [hue, c] of Object.entries(tokens.accent[theme])) {
    if (hue.startsWith("$")) continue;
    check(`${hue}-text on ${hue}-bg`, c.text, c.bg, 4.5);
    check(`${hue}-text on ${hue}-subtle`, c.text, c.subtle, 4.5);
    check(`${hue}-text on bg-surface`, c.text, surface, 4.5);
    check(`${hue}-text on bg-canvas`, c.text, canvas, 4.5);
    check(`${hue}-solid (mark) on bg-surface`, c.solid, surface, 3);
    check(`${hue}-solid (mark) on ${hue}-bg`, c.solid, c.bg, 3);
    check(`${hue}-solid (mark) on ${hue}-subtle`, c.solid, c.subtle, 3);
    check(`fg-inverse (glyph) on ${hue}-solid`, tokens.alias[theme]["fg-inverse"], c.solid, 3);
    for (const tier of ["fg-primary", "fg-secondary", "fg-muted"]) {
      check(`${tier} on ${hue}-subtle`, tokens.alias[theme][tier], c.subtle, 4.5);
    }
    check(`fg-secondary on ${hue}-bg`, tokens.alias[theme]["fg-secondary"], c.bg, 4.5);
  }
  // Solid danger button: label on the fill, resting and hovered.
  check("fg-inverse on danger", tokens.alias[theme]["fg-inverse"], sem.danger.$value, 4.5);
  check("fg-inverse on danger-hover", tokens.alias[theme]["fg-inverse"], sem["danger-hover"].$value, 4.5);
  // Hover/pressed/selected overlays must not sink body text below AA on a surface.
  for (const state of ["state-hover", "state-pressed", "state-selected"]) {
    const over = composite(tokens.alias[theme][state], surface);
    check(`fg-primary on bg-surface + ${state}`, tokens.alias[theme]["fg-primary"], over, 4.5);
    check(`fg-secondary on bg-surface + ${state}`, tokens.alias[theme]["fg-secondary"], over, 4.5);
  }
}

if (fail > 0) {
  console.error(`\n${fail} pair(s) below WCAG AA.`);
  process.exit(1);
}
console.log("\nAll pairs pass WCAG AA.");
