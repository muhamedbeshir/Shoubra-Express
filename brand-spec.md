# Shubra Express — Brand Specification

Enterprise-grade hyperlocal grocery delivery platform for Shubra El Kheima, Cairo, Egypt. RTL-first (Arabic) with English secondary.

---

## Color Tokens

### Core Tokens

```css
:root {
  --bg:        oklch(98.4% 0.003 248);  /* #F8FAFC */
  --surface:   oklch(100.0% 0.000 90);  /* #FFFFFF */
  --fg:        oklch(21.0% 0.032 265);  /* #111827 */
  --muted:     oklch(55.1% 0.023 264);  /* #6B7280 */
  --border:    oklch(92% 0.005 250);    /* light border */
  --accent:    oklch(70.5% 0.187 48);   /* #F97316 orange */
  --primary:   oklch(51.1% 0.086 186);  /* #0F766E teal */
  --secondary: oklch(69.6% 0.149 162);  /* #10B981 emerald */
}
```

### Semantic Tokens

```css
:root {
  --success: oklch(72.3% 0.192 150);  /* #22C55E */
  --warning: oklch(76.9% 0.165 70);   /* #F59E0B */
  --error:   oklch(63.7% 0.208 25);   /* #EF4444 */
}
```

---

## Font Stacks (Arabic / RTL + English)

```css
--font-display: 'Tajawal', 'Cairo', 'Noto Kufi Arabic', system-ui, sans-serif;
--font-body:    'Noto Sans Arabic', 'Segoe UI', system-ui, sans-serif;
--font-mono:    'JetBrains Mono', 'IBM Plex Mono', ui-monospace, monospace;
```

---

## Material Design 3 Posture

- **Shadows** — 3 elevation levels: card (2dp), modal (8dp), bottom sheet (16dp)
- **Corners** — 8px cards, 12px dialogs, 16px bottom sheets, 24px pills/chips
- **Cards** — clean borders, subtle elevation, no left-border accent
- **Accent** (#F97316) — max 2x per screen, used sparingly
- **Primary** (#0F766E) — nav, CTAs, header chrome
- **Secondary** (#10B981) — success states, progress indicators, checkmarks
- **Layout** — RTL-first: margins, padding, alignment start from `right`
- **Motion** — 200–300ms ease-out transitions on interactions

---

## Layout Rules

1. **Mobile-first** — customer & driver app at 375px base, extend to 430px
2. **Dashboards** — responsive 1024px – 1920px with sidebar navigation
3. **RTL mirroring** — all layouts work in `dir="rtl"` (margins, padding, flex directions reversed)
4. **Grid** — 4-column mobile, 8-column tablet, 12-column desktop
5. **Spacing** — 8px base unit: 4/8/12/16/20/24/32/40/48/64

---

## Content Rules

- **Arabic** primary, **English** secondary — never mix in same sentence
- **Numbers** — Eastern Arabic (٠١٢٣) or Western (0123) based on user locale
- **Currency** — EGP (ج.م.) with proper Arabic placement
- **Times** — 12h format with ص / م suffixes
- **Addresses** — Egyptian format: district, street, building, floor, apartment
