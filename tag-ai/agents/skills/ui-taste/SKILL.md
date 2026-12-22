---
name: ui-taste
description: >-
  Apply personal UI and landing-page design taste to avoid generic LLM/SaaS
  aesthetics. Use when designing or redesigning web pages, landing pages,
  native/TV/desktop UIs, components, typography, or visual concepts, or when
  asked to avoid LLM-isms in UI design.
---

# UI taste

Design web, desktop, and TV UIs and landing pages that look intentionally crafted rather than generated from a default LLM SaaS template. Pair with the `unslop` skill for copy.

## Avoid by default

- **Generic LLM font pairings**: do not default to Inter, Space Grotesk, Plus Jakarta Sans, or Outfit unless the existing project already uses them.
- **Numbered section badges**: avoid `01 / Feature`, `02 / Workflow`, `03 / Pricing` scaffolding.
- **Decorative button arrows**: do not append `->`, `↗`, or arrow icons to ordinary buttons and links.
- **Cookie-cutter SaaS layout**: avoid the stock centered-hero + gradient-glow + 3-card feature grid + pill-badge-above-headline template.
- **Visual clutter**: skip gratuitous glassmorphism, neon purple/cyan gradients, floating decorative blobs, oversized card shadows, and tilted/rotated cards or overly bouncy animations.
- **Unasked theme toggles**: commit to a single palette (light or dark) that fits the concept unless both modes are requested.

## Prefer instead

- **Distinctive, functional typography**: pick one characterful sans/serif (for example, Golos Text or a similar clean humanist/grotesque) paired with monospace strictly where data, code, clocks, or status readouts benefit from alignment. Avoid artificial letter-spacing on body/UI sans fonts.
- **Real visual point of view**: anchor concepts in a tangible reference (hardware/CRT, editorial print, crisp utility tool, dense dashboard) rather than abstract "modern AI" styling.
- **Restraint and stability**: consistent container dimensions across tab/item switches, zero layout shift on initial load, and clear visual hierarchy through spacing and contrast rather than extra borders or chrome.
- **Explorations with genuine range**: when asked for mockup concepts, make each option structurally distinct (layout, density, palette, mood), not the same wireframe with different accent colors. Render visual mockups directly (e.g., via `html_preview`/`html_render` or screenshots) rather than pitching text-only descriptions.

## Process

- **Start from the source**: work directly from any supplied sketch, screenshot, or mockup, and list anything in it that conflicts.
- **Do a second pass**: after the first render, do one specific critique pass for clipping, overcrowding, repetition, and weak hierarchy. Fix those, then re-render. Two passes max unless asked. If the user reserved manual testing, do not launch the app; list what they should check instead.
