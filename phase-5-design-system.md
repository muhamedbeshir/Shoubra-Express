# Shubra Express — Design System

> **Platform:** Enterprise hyperlocal grocery delivery (Customer App, Driver App, Web Dashboard, Admin Dashboard)
> **Language:** RTL-first (Arabic primary, English secondary)
> **Foundation:** Material Design 3
> **Version:** 1.0.0

---

## Table of Contents

1. [Design Tokens](#section-1-design-tokens)
2. [Component Library](#section-2-component-library)
3. [Layout Patterns](#section-3-layout-patterns)
4. [Motion Design](#section-4-motion-design)
5. [Accessibility](#section-5-accessibility)
6. [Multi-Platform Adaptations](#section-6-multi-platform-adaptations)
7. [Single Store vs Multi Vendor Component Variations](#section-7-single-store-vs-multi-vendor-component-variations)

---

## Section 1: Design Tokens

### 1.1 Color Tokens

#### Core Brand Palette

| Token | Hex | OKLch | CSS Variable | Usage |
|-------|-----|-------|-------------|-------|
| Primary | `#0F766E` | `oklch(51.1% 0.086 186)` | `--color-primary` | Primary buttons, active tab, header backgrounds, key links |
| On Primary | `#FFFFFF` | — | `--color-on-primary` | Text and icons on primary backgrounds |
| Primary Container | `#CCFBF1` | — | `--color-primary-container` | Light primary background, selected states, active chips |
| On Primary Container | `#0F766E` | — | `--color-on-primary-container` | Text on primary container |
| Secondary | `#10B981` | `oklch(69.6% 0.149 162)` | `--color-secondary` | Secondary actions, progress indicators, success badges |
| On Secondary | `#FFFFFF` | — | `--color-on-secondary` | Text on secondary backgrounds |
| Accent | `#F97316` | `oklch(70.5% 0.187 48)` | `--color-accent` | Promotions, limited-time offers, highlight badges, rating stars |
| Accent Container | `#FED7AA` | — | `--color-accent-container` | Light accent background for promo banners |
| On Accent | `#FFFFFF` | — | `--color-on-accent` | Text on accent backgrounds |

#### Surface & Background

| Token | Hex | OKLch | CSS Variable | Usage |
|-------|-----|-------|-------------|-------|
| Background | `#F8FAFC` | `oklch(98.4% 0.003 248)` | `--color-background` | Main app background |
| Surface | `#FFFFFF` | `oklch(100% 0.000 90)` | `--color-surface` | Cards, sheets, dialogs |
| Surface Variant | `#F1F5F9` | `oklch(96% 0.005 250)` | `--color-surface-variant` | Secondary surface, input backgrounds |
| On Surface | `#111827` | — | `--color-on-surface` | Text on surface |

#### Text Hierarchy

| Token | Hex | OKLch | CSS Variable | Usage |
|-------|-----|-------|-------------|-------|
| Text Primary | `#111827` | `oklch(21.0% 0.032 265)` | `--color-text-primary` | Body text, headings |
| Text Secondary | `#6B7280` | `oklch(55.1% 0.023 264)` | `--color-text-secondary` | Secondary text, placeholders, captions |
| Text Disabled | `#9CA3AF` | — | `--color-text-disabled` | Disabled text, inactive labels |

#### Semantic Signals

| Token | Hex | OKLch | CSS Variable | Usage |
|-------|-----|-------|-------------|-------|
| Success | `#22C55E` | `oklch(72.3% 0.192 150)` | `--color-success` | Confirmed, delivered, positive states |
| On Success | `#FFFFFF` | — | `--color-on-success` | Text on success backgrounds |
| Warning | `#F59E0B` | `oklch(76.9% 0.165 70)` | `--color-warning` | Pending, low stock, caution states |
| On Warning | `#FFFFFF` | — | `--color-on-warning` | Text on warning backgrounds |
| Error | `#EF4444` | `oklch(63.7% 0.208 25)` | `--color-error` | Errors, validation failures, cancellations |
| On Error | `#FFFFFF` | — | `--color-on-error` | Text on error backgrounds |

#### Border & Outline

| Token | Hex | OKLch | CSS Variable | Usage |
|-------|-----|-------|-------------|-------|
| Border | `#E5E7EB` | `oklch(92% 0.005 250)` | `--color-border` | Card borders, dividers, input outlines |
| Border Focus | `#0F766E` | — | `--color-border-focus` | Focus ring for inputs |
| Border Error | `#EF4444` | — | `--color-border-error` | Error state outline |

#### Color Hierarchy Diagram

```
Surface Layer
  --color-background       Main app background (page level)
    └── --color-surface        Cards, sheets, dialogs (layer above)
          └── --color-surface-variant  Input backgrounds, secondary surfaces

Text Hierarchy
  --color-text-primary     Headings, body copy
    └── --color-text-secondary  Captions, placeholders, secondary info
          └── --color-text-disabled  Disabled elements, inactive

Semantic Signals
  --color-success / --color-warning / --color-error
  Used for status indicators, validation, alerts

Brand Expression
  --color-primary      Primary actions, brand identity
  --color-secondary    Secondary actions, complements primary
  --color-accent       Promotions, highlights, urgency
```

#### Dark Mode Tokens (Planned)

| Token | Value | Notes |
|-------|-------|-------|
| `--color-background-dark` | `#0F172A` | Dark mode background |
| `--color-surface-dark` | `#1E293B` | Dark mode surface |
| `--color-text-primary-dark` | `#F1F5F9` | Dark mode text |
| `--color-text-secondary-dark` | `#94A3B8` | Dark mode secondary |
| `--color-border-dark` | `#334155` | Dark mode borders |

All color tokens listed above remain the same in dark mode unless otherwise specified. Primary/secondary/accent maintain hue, luminance adjusted for contrast.

---

### 1.2 Typography Scale

#### Font Stacks

```css
--font-display: 'Tajawal', 'Cairo', 'Noto Kufi Arabic', system-ui, sans-serif;
--font-body: 'Noto Sans Arabic', 'Segoe UI', system-ui, sans-serif;
--font-mono: 'JetBrains Mono', 'IBM Plex Mono', ui-monospace, monospace;
```

#### Type Scale Table

| Role | Size | Weight | Line Height | Letter Spacing | Font Family |
|------|------|--------|-------------|----------------|-------------|
| **Display Large** | 57px | 700 Bold | 64px | -0.25px | `--font-display` |
| **Display Medium** | 45px | 700 Bold | 52px | 0px | `--font-display` |
| **Display Small** | 36px | 700 Bold | 44px | 0px | `--font-display` |
| **Headline Large** | 32px | 600 SemiBold | 40px | 0px | `--font-display` |
| **Headline Medium** | 28px | 600 SemiBold | 36px | 0px | `--font-display` |
| **Headline Small** | 24px | 600 SemiBold | 32px | 0px | `--font-display` |
| **Title Large** | 22px | 500 Medium | 28px | 0px | `--font-body` |
| **Title Medium** | 16px | 500 Medium | 24px | 0.15px | `--font-body` |
| **Title Small** | 14px | 500 Medium | 20px | 0.1px | `--font-body` |
| **Body Large** | 16px | 400 Regular | 24px | 0.5px | `--font-body` |
| **Body Medium** | 14px | 400 Regular | 20px | 0.25px | `--font-body` |
| **Body Small** | 12px | 400 Regular | 16px | 0.4px | `--font-body` |
| **Label Large** | 14px | 500 Medium | 20px | 0.1px | `--font-body` |
| **Label Medium** | 12px | 500 Medium | 16px | 0.5px | `--font-body` |
| **Label Small** | 11px | 500 Medium | 16px | 0.5px | `--font-body` |

#### RTL Typography Rules

- Arabic text: `direction: rtl; text-align: start;`
- English text within Arabic content: `dir="ltr"` inline with `unicode-bidi: embed`
- Numbers: Western Arabic numerals (`0123`) default. Optional Eastern Arabic (`٠١٢٣`) toggled via user preference.
- Line heights increased by 0.1x for Arabic script (ascenders/descenders require more vertical space).
- Bold weight (`700`) reserved for display and headlines. SemiBold (`600`) for sub-headlines. Medium (`500`) for titles and labels. Regular (`400`) for body text.

---

### 1.3 Spacing Scale

Base unit: **8px**

| Token | Value | CSS Variable | Usage |
|-------|-------|-------------|-------|
| Space 2 | 2px | `--sp-2` | Hairline separators, border widths |
| Space 4 | 4px | `--sp-4` | Icon-to-text spacing, small gaps |
| Space 8 | 8px | `--sp-8` | Inner padding (compact), small element gaps |
| Space 12 | 12px | `--sp-12` | Card inner padding, element spacing |
| Space 16 | 16px | `--sp-16` | Standard padding, section spacing |
| Space 20 | 20px | `--sp-20` | Card inner padding (comfortable) |
| Space 24 | 24px | `--sp-24` | Section margins, list spacing |
| Space 32 | 32px | `--sp-32` | Large section separators |
| Space 40 | 40px | `--sp-40` | Page margins (mobile wide) |
| Space 48 | 48px | `--sp-48` | Top/bottom page padding |
| Space 64 | 64px | `--sp-64` | Hero spacing, major sections |

#### Spacing Rules

- Multiples of 4px for all margins, padding, and gaps
- Use `gap` property over margin hacks for RTL safety
- Consistent padding across similar components

---

### 1.4 Elevation & Shadow

Based on Material Design 3 elevation system.

| Level | DP | CSS Variable | Usage | Shadow |
|-------|-----|-------------|-------|--------|
| 0 | 0dp | `--elevation-0` | Flat surfaces, page background | None |
| 1 | 1dp | `--elevation-1` | Cards, subtle elevation | `0 1px 2px rgba(0,0,0,0.05)` |
| 2 | 2dp | `--elevation-2` | Raised cards, buttons | `0 2px 4px rgba(0,0,0,0.06)` |
| 3 | 4dp | `--elevation-3` | Dropdowns, menus, FAB | `0 4px 6px rgba(0,0,0,0.08)` |
| 4 | 8dp | `--elevation-4` | Dialogs, modals | `0 8px 16px rgba(0,0,0,0.10)` |
| 5 | 16dp | `--elevation-5` | Bottom sheets, nav drawer | `0 -4px 24px rgba(0,0,0,0.12)` |

```css
/* Example usage */
.elevation-1 { box-shadow: var(--elevation-1); }
.elevation-2 { box-shadow: var(--elevation-2); }
/* RTL-safe shadows: x-axis offset not mirrored (positive = right, negative = left regardless of direction) */
```

---

### 1.5 Border Radius

| Token | Value | CSS Variable | Usage |
|-------|-------|-------------|-------|
| Radius SM | 4px | `--radius-sm` | Inputs, small elements |
| Radius MD | 8px | `--radius-md` | Cards, buttons, standard components |
| Radius LG | 12px | `--radius-lg` | Dialogs, sheets |
| Radius XL | 16px | `--radius-xl` | Bottom sheets, large containers |
| Radius Full | 9999px | `--radius-full` | Chips, pills, badges |

---

### 1.6 Iconography

- **Set:** Material Symbols (Google Material 3)
- **Style:** Outlined default, Filled for active/selected states
- **License:** Apache 2.0

#### Icon Sizes

| Size | Token | Usage |
|------|-------|-------|
| 18px | `--icon-xs` | Inline with text, small indicators |
| 24px | `--icon-sm` | Default toolbar icons, list items, bottom nav |
| 32px | `--icon-md` | Section headers, empty state illustrations |
| 40px | `--icon-lg` | Emphasized states, feature icons |
| 48px+ | `--icon-xl` | Full illustrations, splash screens |

#### Icon Guidelines

- Color: `currentColor` (inherit from text token) or explicit `--color-primary` / `--color-accent`
- RTL: Directional icons (arrows, chevrons, back, forward, send, share) must be mirrored:

```css
[dir="rtl"] .icon-arrow-back {
  transform: scaleX(-1);
}
[dir="rtl"] .icon-arrow-forward {
  transform: scaleX(-1);
}
```

#### Icon Mapping Table (RTL)

| Icon | English | Arabic | Mirrored? |
|------|---------|--------|-----------|
| `arrow_back` | Back | رجوع | Yes |
| `arrow_forward` | Forward | تقدم | Yes |
| `chevron_left` | Collapse / Previous | السابق | Yes |
| `chevron_right` | Expand / Next | التالي | Yes |
| `navigate_before` | Previous page | الصفحة السابقة | Yes |
| `navigate_next` | Next page | الصفحة التالية | Yes |
| `send` | Send | إرسال | Yes |
| `reply` | Reply | رد | Yes |
| `call_made` | Outgoing | خارج | Yes |
| `call_received` | Incoming | وارد | Yes |
| `arrow_back_ios` | Back iOS style | رجوع | Yes |
| `arrow_forward_ios` | Forward iOS style | تقدم | Yes |

- Icons **not** mirrored: `search`, `home`, `person`, `shopping_cart`, `favorite`, `notifications`, `settings`, `info`, `check`, `close`, `menu`, `more_vert`, `star`, `location_on`, `phone`, `chat`

---

## Section 2: Component Library

### 2.1 Buttons

#### Contained Button (Primary)

**Purpose:** Primary action on any screen. Highest visual priority.

**Anatomy:**
```
┌──────────────────────────────┐
│   [icon]  إضافة إلى السلة     │
└──────────────────────────────┘
     ↑            ↑
  Leading icon   Label
  (optional)    (required)
```

**States:**

| State | Background | Text | Border | Shadow |
|-------|-----------|------|--------|--------|
| Default | `--color-primary` | `--color-on-primary` | None | `--elevation-1` |
| Hover | `oklch(from var(--color-primary) l c h / 0.92)` | `--color-on-primary` | None | `--elevation-2` |
| Active/Pressed | `oklch(from var(--color-primary) calc(l - 10%) c h)` | `--color-on-primary` | None | `--elevation-0` |
| Disabled | `oklch(from var(--color-primary) l c h / 0.4)` | `--color-on-primary / 0.4` | None | None |
| Loading | `--color-primary` | `--color-on-primary` | None | `--elevation-1` |

**Sizes:**

| Size | Height | Horizontal Padding | Font | Icon Size | Border Radius |
|------|--------|-------------------|------|-----------|---------------|
| Small | 32px | 12px | Label Large | 18px | `--radius-md` |
| Medium | 40px | 16px | Label Large | 20px | `--radius-md` |
| Large | 48px | 24px | Title Small | 24px | `--radius-md` |

**RTL Considerations:**
- Icon positioned on the **right** side of label in RTL, left in LTR
- Text aligns to the right in RTL
- Full-width buttons on mobile accommodate longer Arabic text

**Usage:**
- One primary button per screen/view
- "Add to Cart", "Confirm Order", "Save", "Submit", "Continue to Payment"
- Full-width on mobile for prominent CTAs

**When to use:**
- Most important action on screen
- Destructive actions (use `--color-error` background instead of primary)

**When not to use:**
- More than one primary action per view
- Secondary/tertiary importance actions
- Navigation between screens (use text or outlined buttons)

---

#### Contained Button (Success / Error variants)

Same anatomy and states as primary, with swapped background:

| Variant | Background | Usage |
|---------|-----------|-------|
| Success | `--color-success` | "Mark as Delivered", "Confirm Payment" |
| Error | `--color-error` | "Cancel Order", "Delete", "Remove" |
| Accent | `--color-accent` | "Apply Promo", "Flash Deal" |

---

#### Outlined Button

**Purpose:** Secondary action, medium emphasis.

**Anatomy:**
```
┌──────────────────────────────┐
│  [icon]  تخطي                 │
└──────────────────────────────┘
```

**States:**

| State | Background | Text | Border |
|-------|-----------|------|--------|
| Default | Transparent | `--color-text-primary` | `1px solid --color-border` |
| Hover | `--color-surface-variant` | `--color-text-primary` | `1px solid --color-border` |
| Active | `--color-surface-variant` darker | `--color-text-primary` | `1px solid --color-primary` |
| Disabled | Transparent | `--color-text-disabled` | `1px solid --color-border` opacity 0.4 |

**Sizes:** Same as contained button (Small/Medium/Large).

**Usage:**
- "Skip", "Cancel", "Save as Draft", "Learn More"
- Paired with a contained button as secondary action

**When to use:**
- When two actions are needed but one is primary
- Less important than contained, more important than text

**When not to use:**
- As standalone primary CTA
- In tight spaces where text button is sufficient

---

#### Text Button

**Purpose:** Lowest emphasis action. No container.

**Anatomy:**
```
تسوق الآن
```

**States:**

| State | Text |
|-------|------|
| Default | `--color-primary` |
| Hover | `--color-primary` over `--color-surface-variant` bg |
| Active | `--color-primary` over darker variant bg |
| Disabled | `--color-text-disabled` |

**Sizes:** Same height as buttons above but no horizontal padding minimum (padding applied only for hover state).

**Usage:**
- "See All", "Show More", "Cancel", "Edit"
- Inline links within text content
- Navigation links in headers

**When to use:**
- Least important action on screen
- When you need a clean, borderless appearance
- Multiple actions of equal low priority

**When not to use:**
- Primary CTA
- When contrast against background is insufficient

---

#### Icon Button

**Purpose:** Compact action trigger using only icon.

**Anatomy:**
```
┌──────┐
│  ♥   │
└──────┘
  40x40px
```

**States:**

| State | Background | Icon Color | Ripple |
|-------|-----------|-----------|--------|
| Default | Transparent | `--color-text-secondary` | None |
| Hover | `--color-surface-variant` | `--color-text-primary` | Yes |
| Active/Selected | Transparent | `--color-primary` | Yes (filled icon) |
| Disabled | Transparent | `--color-text-disabled` | No |
| Badge | Transparent | Icon + `--color-error` dot top-right | — |

**Size:** 40x40px fixed. Icon size 24px.

**RTL:** No mirroring needed. Touch target stays 40x40px.

**Usage:**
- Favorite/Wishlist toggle (heart icon, filled when active)
- Back navigation
- Notification bell
- Share action
- Close/dismiss

**When to use:**
- Single action that is universally understood via icon
- Toolbar actions in app bar

**When not to use:**
- Ambiguous actions that need text label
- Multiple icon buttons in a row without dividers (reduce touch target confusion)

---

#### Floating Action Button (FAB)

**Purpose:** Prominent, promoted action floating above content.

**Anatomy (Standard):**
```
  ┌──────┐
  │  🛒  │  56px diameter circle
  └──────┘
```

**Anatomy (Extended):**
```
┌──────────────────┐
│  🛒  أضف إلى السلة │
└──────────────────┘
```

**States:**

| State | Background | Icon/Label | Elevation |
|-------|-----------|-----------|-----------|
| Default | `--color-primary` | `--color-on-primary` | `--elevation-3` |
| Hover | Primary darken 10% | `--color-on-primary` | `--elevation-4` |
| Active | Primary darken 20% | `--color-on-primary` | `--elevation-2` |
| Disabled | `--color-surface-variant` | `--color-text-disabled` | 0 |

**Sizes:**

| Variant | Dimensions | Icon | Label |
|---------|-----------|------|-------|
| Standard | 56x56px circle | 24px | None |
| Mini | 40x40px circle | 24px | None |
| Extended | Height 56px, width variable | 24px | Title Small |

**RTL Considerations:**
- FAB positioned at bottom-right in LTR, bottom-left in RTL
- Extended FAB: icon on the right in RTL
- Must respect safe area insets

**Usage:**
- "Add to Cart" floating on product listing pages
- "Chat with Support" FAB
- "Start Shopping" (empty state CTA)

**When to use:**
- Single promoted action that persists across screens
- The primary action user should take on a given screen

**When not to use:**
- More than one FAB per screen
- When the action is already in the app bar or bottom nav
- Content-dense screens where FAB obscures information
- Never use FAB inside modals or bottom sheets

---

### 2.2 Inputs

#### Text Input

**Purpose:** Collect single-line text data from user.

**Anatomy:**
```
┌──────────────────────────────────┐
│  :icon  الملصق      placeholder   │
│  ───────────────────────────────  │
│  ^                              ^ │
│  Leading icon              Trailing │
│  (optional)           icon (optional)│
└──────────────────────────────────┘
```

**States:**

| State | Container | Border | Label | Text |
|-------|-----------|--------|-------|------|
| Default | `--color-surface-variant` | `1px solid --color-border` | `--color-text-secondary` | `--color-text-primary` |
| Hover | `--color-surface-variant` | `1px solid --color-text-secondary` | `--color-text-secondary` | `--color-text-primary` |
| Focus | `--color-surface-variant` | `2px solid --color-primary` | `--color-primary` | `--color-text-primary` |
| Filled | `--color-surface-variant` | `1px solid --color-border` | `--color-text-secondary` (floating) | `--color-text-primary` |
| Error | `--color-surface-variant` | `2px solid --color-error` | `--color-error` | `--color-text-primary` |
| Disabled | `--color-surface-variant` opacity 0.5 | `1px dashed --color-border` | `--color-text-disabled` | `--color-text-disabled` |
| Loading | `--color-surface-variant` | Border pulsing shimmer | — | — |

**Sizes:**

| Size | Height | Padding | Font |
|------|--------|---------|------|
| Small | 36px | 8px 12px | Body Small |
| Medium | 44px | 12px 16px | Body Medium |
| Large | 52px | 16px 16px | Body Large |

**Supporting Elements:**

| Element | Position | Description |
|---------|----------|-------------|
| Helper text | Below input, 12px | `--color-text-secondary`, provides context |
| Error message | Below input, 12px | `--color-error`, replaces helper on validation fail |
| Character count | Below input, right-aligned | `Body Small`, `--color-text-secondary` |
| Prefix | Inside input, left side | `+20`, `EGP`, `kg` |
| Suffix | Inside input, right side | Unit selector, toggle visibility |
| Leading icon | Inside input, far start | `--icon-xs`, `--color-text-secondary` |
| Trailing icon | Inside input, far end | Clear button, visibility toggle, dropdown arrow |

**RTL Considerations:**
- Text cursor starts at right edge
- Leading icon on right, trailing icon on left
- Prefix appears on right side
- Character count left-aligned (opposite of LTR)
- Arabic keyboard auto-suggested for text inputs

**Usage:**
- Login/register forms
- Delivery address input
- Search (see Search Input variant)
- Any single-line text data collection

**When to use:**
- Collecting short text, numbers, emails, phone numbers
- Form fields that need validation

**When not to use:**
- Multi-line text (use Textarea)
- Selecting from predefined options (use Dropdown)
- Numeric-only input with step values (use Stepper)

---

#### Search Input

**Purpose:** Dedicated search field with quick action affordances.

**Anatomy:**
```
┌────────────────────────────────────┐
│  🔍  ابحث عن منتج...         🎤  │
└────────────────────────────────────┘
  ↑                            ↑
Search icon           Voice search icon
(at start)             (at end, mobile)
```

**States:** Same as Text Input, plus:

| State | Additional Behavior |
|-------|---------------------|
| Focus (mobile) | Keyboard opens, Cancel button appears beside input |
| Has text | Clear button (×) appears replacing voice icon |
| Submitting | Enter triggers search, slight loading in icon |

**Visual Differences:**
- Border radius: `--radius-full` (pill shape)
- No label (placeholder text serves as hint)
- Cancel button: Text button "إلغاء" beside input on mobile after focus

**RTL:** Search icon on right, voice icon on left. Cancel button appears on left side.

**Usage:**
- Main search in app bar
- Full-screen search on mobile
- Inline search on desktop dashboard

**When to use:**
- Primary search access point
- Filtering large datasets

**When not to use:**
- As a form input for specific data
- When search is infrequent (use a search icon that expands)

---

#### OTP Input

**Purpose:** Collect verification codes sent via SMS or email.

**Anatomy:**
```
┌───┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐
│ ٥ │ │ ٠ │ │ ٣ │ │ ٢ │ │ ٩ │ │ ١ │
└───┘ └───┘ └───┘ └───┘ └───┘ └───┘
              6 digits
```

**States:**

| State | Box Style | Behavior |
|-------|-----------|----------|
| Empty | `--color-surface-variant` bg, `--color-border` border | Cursor blinking on first empty box |
| Filled | `--color-surface` bg, `--color-border` border | Digit displayed, focus auto-advances |
| Focus | `--color-surface` bg, `2px solid --color-primary` | Current box highlighted |
| Error | `--color-surface` bg, `2px solid --color-error` | Shake animation, all boxes show error |
| Disabled | Grayed out, no interaction | Cannot edit |
| Complete | All filled, auto-submit | Triggers verification API |

**Sizes:**

| Size | Box Size | Gap | Font |
|------|----------|-----|------|
| Small | 40x40px | 8px | Title Medium |
| Medium | 48x48px | 8px | Title Large |
| Large | 56x56px | 12px | Headline Small |

**RTL:**
- Boxes flow right-to-left
- Arabic digits supported (optional toggle: Eastern Arabic vs Western Arabic)
- Paste popover aligns to the right

**Usage:**
- Login verification code
- Payment confirmation
- Phone number verification

**When to use:**
- SMS/email OTP verification flows

**When not to use:**
- Password input (use masked password field)
- Any non-numeric code input

---

#### Quantity Selector

**Purpose:** Adjust item quantity in cart or product detail.

**Anatomy:**
```
      Compact:
      ┌─────┐
      │  -  │  ١  │  +  │
      └─────┘

      Large (Product Detail):
      ┌──────────────────┐
      │  -  │    ١٢    │  +  │
      └──────────────────┘
```

**States:**

| Element | State | Behavior |
|---------|-------|----------|
| Minus button | Default | Decrement by 1 |
| Minus button | Disabled | At minimum (1), grayed out, no action |
| Plus button | Default | Increment by 1 |
| Plus button | Disabled | At stock limit, show "Out of stock" tooltip |
| Value display | — | Current quantity, centered |

**Sizes:**

| Size | Height | Button Width | Value Width | Font |
|------|--------|-------------|-------------|------|
| Compact | 32px | 28px | 32px | Label Large |
| Default | 40px | 36px | 40px | Title Small |
| Large | 48px | 44px | 48px | Title Medium |

**RTL:**
- Minus button on right, Plus button on left (visually swapped from LTR)
- Value display left-to-right for numbers only

**Usage:**
- Cart item quantity adjustment
- Product detail page quantity selector

**When to use:**
- Numeric quantity adjustment with min/max bounds

**When not to use:**
- Non-numeric options
- When only two states exist (use toggle/switch)

---

### 2.3 Dropdowns & Selectors

#### Dropdown (Select)

**Purpose:** Select a single option from a predefined list.

**Anatomy:**
```
Trigger (closed):
┌──────────────────────────────┐
│  اختر الفئة          ▼       │
└──────────────────────────────┘

Menu (open):
┌──────────────────────────────┐
│  كل الفئات                   │
│──────────────────────────────│
│  ►  فواكه وخضروات            │
│  ►  ألبان                    │
│  ►  مشروبات                  │
│  ►  المخبوزات                │
│  ►  اللحوم والدواجن          │
│  ──────────────────────────  │
│       عرض 5 من 12            │
└──────────────────────────────┘
        ↑ Scrollbar when overflow
```

**States (Trigger):**

| State | Border | Background | Icon |
|-------|--------|-----------|------|
| Default | `--color-border` | `--color-surface-variant` | Chevron down |
| Hover | `--color-text-secondary` | `--color-surface-variant` | Chevron down |
| Focus | `2px solid --color-primary` | `--color-surface` | Chevron down |
| Open | `2px solid --color-primary` | `--color-surface` | Chevron up |
| Disabled | `--color-border` opacity 0.4 | `--color-surface-variant` opacity 0.5 | Chevron down disabled |
| Error | `2px solid --color-error` | `--color-surface` | Chevron down |

**States (Menu Items):**

| State | Background | Text Color |
|-------|-----------|-----------|
| Default | Transparent | `--color-text-primary` |
| Hover | `--color-surface-variant` | `--color-text-primary` |
| Selected | `--color-primary-container` | `--color-primary` |
| Disabled | Transparent | `--color-text-disabled` |
| Group header | — | `--color-text-secondary`, Label Small |

**Sizes:**

| Size | Trigger Height | Menu Max Height |
|------|---------------|-----------------|
| Small | 36px | 180px |
| Medium | 44px | 220px |
| Large | 52px | 260px |

**Searchable Dropdown:**
- For lists > 10 items (categories, products, cities)
- Search input at top of menu
- Filter-as-you-type behavior
- "No results" empty state within menu

**RTL:**
- Menu opens aligned to the right edge of trigger
- Items aligned right in RTL
- Chevron on the left side (opposite of LTR)
- Search input inside searchable dropdown respects RTL

**Usage:**
- Category filter
- City/area selection
- Sort by options
- Payment method selection

**When to use:**
- 4-20 options in a flat list
- When screen space is limited
- Single-selection only

**When not to use:**
- 3 or fewer options (use radio buttons or chips)
- Multi-select (use chips or multi-select dropdown)
- Options need additional explanation (use radio with descriptions)

---

#### Chip / Filter Chip

**Purpose:** Compact, tappable element for selection, filtering, or input.

**Anatomy:**
```
Default:
┌──────────────┐
│  فواكه        │
└──────────────┘

Selected:
┌──────────────┐
│  ✓  فواكه     │
└──────────────┘

With close (Input Chip):
┌──────────────┐
│  فواكه  ✕    │
└──────────────┘
```

**Types:**

| Type | Purpose | Behavior |
|------|---------|----------|
| Filter Chip | Multi-select filter | Toggle on/off, checkmark shown when selected |
| Choice Chip | Single-select from options | Radio-like, filled bg when selected |
| Input Chip | Represent entered data | Has close (✕) icon, removable |
| Suggestion Chip | Suggested input | Tapping adds as input chip |

**States (Filter/Choice Chip):**

| State | Background | Border | Text | Leading Icon |
|-------|-----------|--------|------|-------------|
| Default | Transparent | `1px solid --color-border` | `--color-text-secondary` | None |
| Hover | `--color-surface-variant` | `1px solid --color-border` | `--color-text-primary` | None |
| Selected | `--color-primary-container` | None | `--color-on-primary-container` | Checkmark (filled) |
| Selected Hover | Primary container darker | None | `--color-on-primary-container` | Checkmark |
| Disabled | Transparent opacity 0.4 | Border opacity 0.4 | `--color-text-disabled` | None |

**Sizes:**

| Size | Height | Horizontal Padding | Font | Icon Size |
|------|--------|-------------------|------|-----------|
| Small | 24px | 8px | Label Small | 14px |
| Medium | 32px | 12px | Label Medium | 16px |
| Large | 40px | 16px | Label Large | 18px |

**RTL:**
- Leading icon on the right
- Close icon (×) on the left
- Text aligned to the right
- In a horizontal scrollable row, scroll starts from right

**Usage:**
- Category filters on product listing
- Dietary preference filters (vegan, gluten-free, organic)
- Tag input (address labels, order tags)
- Cuisine type selection

**When to use:**
- Multiple selectable options that should be visible
- Space-efficient alternative to checkboxes
- Quick filter controls

**When not to use:**
- Single most important filter (use a primary button)
- Options with long labels (more than 3 words)
- More than 15 chips (use searchable dropdown)

---

### 2.4 Cards

#### Product Card

**Purpose:** Display product information in a scannable, tappable format.

**Anatomy:**
```
┌────────────────────┐
│  ┌──────────────┐  │
│  │              │  │  ← Image container (4:3 ratio)
│  │  -٣٠%        │  │       ↑ Discount badge (optional)
│  │              │  │
│  └──────────────┘  │
│                     │
│  طماطم               │  ← Product name (Title Small, 1-2 lines)
│  ١ كجم              │  ← Unit/weight (Body Small, secondary text)
│                     │
│  ┌───┐  ١٥ ج.م.     │  ← Price (Title Medium, bold)
│  │+  │              │       ↑ Add button (icon button, top-right in LTL)
│  └───┘              │
└────────────────────┘
```

**Badge Positions:**

| Badge Type | Position | Background | Text |
|-----------|----------|-----------|------|
| Discount % | Top-left | `--color-accent` | `--color-on-accent` |
| New | Top-right | `--color-primary` | `--color-on-primary` |
| Best Seller | Below image, full width | `--color-warning` | `--color-on-warning` |
| Organic | Top-right (alternative) | `--color-success` | `--color-on-success` |
| Low Stock | Bottom of image | `--color-error` overlay | `--color-on-error` |

**States:**

| State | Card Background | Elevation | Border | Image Scale |
|-------|----------------|-----------|--------|-------------|
| Default | `--color-surface` | `--elevation-1` | None | 1.0 |
| Hover | `--color-surface` | `--elevation-2` | None | 1.02 |
| Pressed | `--color-surface` | `--elevation-1` | None | 1.0 (instant) |
| Disabled | Opaque gray overlay | `--elevation-1` | None | 1.0 |

**Sizes:**

| Size | Card Width | Image Height | Columns |
|------|-----------|-------------|---------|
| Small | ~150px | 112px | 3 mobile |
| Medium | ~170px | 128px | 2 mobile, 3 tablet |
| Large | ~200px | 150px | 2 tablet, 3-4 desktop |

**RTL Considerations:**
- Text aligns right
- Price on right side, Add button on left side
- Discount badge top-left (visual hierarchy: top-right in LTR)
- When using with LTR product names (brand names), apply `unicode-bidi: embed`

**Usage:**
- Product listing grid
- Search results
- Category browse
- Similar products carousel

**When to use:**
- Displaying products in a grid or list
- Visual discovery shopping

**When not to use:**
- Single product highlight (use hero card)
- Products without images (show placeholder illustration)

---

#### Store Card

**Purpose:** Display store information in listings.

**Anatomy:**
```
┌──────────────────────────────────────┐
│  ┌────┐                              │
│  │ 🏪 │  السوبر ماركت               │
│  │    │  ★ ٤.٥  ·  خضروات وفواكه    │
│  └────┘  🕐 ٣٠-٤٥ دقيقة             │
│                                    │
│  ┌────────────┐     ┌────────────┐ │
│  │ توصيل مجاني │     │   عرض      │ │
│  └────────────┘     └────────────┘ │
│                                    │
│                   [  تصفح المتجر  ] │
└──────────────────────────────────────┘
  ↑ Store logo           ↑ CTA (Text button)
    48px circle
```

**States:**

| State | Background | Elevation |
|-------|-----------|-----------|
| Default | `--color-surface` | `--elevation-1` |
| Pressed | `--color-surface` | `--elevation-2` |
| Offline | Image desaturated, "Closed" badge | `--elevation-1` |

**Store Information:**

| Field | Placement | Format |
|-------|-----------|--------|
| Store name | Top, title | Title Small |
| Rating | Below name | Star icon + number (e.g., ★ 4.5) |
| Category tags | Next to rating | Body Small, secondary |
| Delivery time | Below categories | Timer icon + estimate |
| Distance | Corner badge | Body Small |
| Promo badges | Below info, horizontal | Chip(s) with --color-accent-container |

**Usage:**
- Store listing screen (multi-vendor mode)
- Search results (stores tab)
- Nearby stores carousel on home screen

**When to use:**
- Listing multiple stores for browsing
- Showing store comparison

**When not to use:**
- Single store mode (hide entirely)

---

#### Order Card

**Purpose:** Display order summary in order history or active orders list.

**Anatomy:**
```
┌─────────────────────────────────────────┐
│  السوبر ماركت            ٢١ مايو ٢٠٢٦  │
│  #ORD-12345                             │
│  ─────────────────────────────────────  │
│  طماطم × ٢     طحينة × ١     خبز × ١   │
│  ...وعنصران آخران                       │
│  ─────────────────────────────────────  │
│  المجموع:  ١٨٥ ج.م.                     │
│                                         │
│  ┌──────────────┐                       │
│  │   قيد التوصيل  │                     │
│  └──────────────┘                       │
│              🕐 متوقع ١٠:٣٠ م            │
└─────────────────────────────────────────┘
```

**Status Badge Colors:**

| Status | Background | Text | Icon |
|--------|-----------|------|------|
| Pending | `--color-warning` / `#FEF3C7` | `#92400E` | Clock |
| Confirmed | `--color-primary-container` | `--color-primary` | Check circle |
| Preparing | `--color-primary` | `--color-on-primary` | Cooking / Package |
| Out for Delivery | `--color-accent` | `--color-on-accent` | Motorcycle |
| Delivered | `--color-success` | `--color-on-success` | Checkmark |
| Cancelled | `--color-error` | `--color-on-error` | X circle |

**States:**

| State | Behavior |
|-------|----------|
| Default | Collapsed summary view |
| Expanded | Shows all items, subtotal per store, delivery fee, total |
| Pressed | Navigate to order detail |

**RTL:** Status badge on the right, date on the left. Expandable section slides correctly.

**Usage:**
- Active orders screen
- Order history list
- Dashboard order management

**When to use:**
- Displaying multiple orders in a list
- Quick status overview

**When not to use:**
- Single order detail page (use Order Detail screen)

---

#### Driver Card

**Purpose:** Display driver information during live order tracking.

**Anatomy:**
```
┌──────────────────────────────────────┐
│  ┌────┐                              │
│  │ 👤 │  أحمد محمد                   │
│  │    │  ★ ٤.٨  ·  تويوتا هايس      │
│  └────┘  لوحة: أ ب ج ١٢٣٤           │
│           🕐 ٥ دقائق                  │
│                                    │
│     ┌──────┐    ┌──────┐           │
│     │  📞  │    │  💬  │           │
│     └──────┘    └──────┘           │
│      Call        Chat              │
└──────────────────────────────────────┘
```

**States:** Default only (static info card).

**Usage:** Tracking screen, driver information panel.

**When to use:**
- Active delivery tracking
- Driver arrived notification

---

### 2.5 Badges

**Purpose:** Overlaid indicator showing count, status, or notification.

**Anatomy:**
```
  ┌────┐
  │ 🔔 │
  └─┬──┘     ← Icon or element
  ┌─┴─┐
  │ ٣ │     ← Badge overlay
  └───┘
```

**Variants:**

| Variant | Size | Border Radius | Content | Usage |
|---------|------|---------------|---------|-------|
| Dot | 6x6px or 8x8px | Full | None (just color) | Unread indicator |
| Count | 16x16px min, expands with text | Full | Number (1-99+) | Notification count, cart count |
| Label | Auto height, padded | Full | Text | Promo label, status badge |

**Colors:**

| Purpose | Background | Text |
|---------|-----------|------|
| Unread count / Cart count | `--color-error` | `--color-on-error` |
| Promotional | `--color-accent` | `--color-on-accent` |
| Informational | `--color-primary` | `--color-on-primary` |
| Success | `--color-success` | `--color-on-success` |
| Warning | `--color-warning` | `--color-on-warning` |

**Count Display Rules:**

| Actual Count | Display |
|-------------|---------|
| 0 | Hidden (unless always-show variant) |
| 1-9 | Exact number |
| 10-99 | Exact number |
| 100+ | `99+` |

**Positioning:**
- Icons: Top-right corner (LTR), top-left corner (RTL)
- Cards: Top-left corner for discounts, top-right for new
- Tab bars: Top-center of icon
- Offset: 20% of icon size from each edge

**Usage:**
- Cart icon count
- Notification unread count
- Discount badges on product cards
- Status indicators on order cards
- Online/offline status dot on avatars

**When to use:**
- Numeric counts that need attention
- Status indication
- Promotional labeling

**When not to use:**
- Static information (use label/chip)
- Non-urgent information

---

### 2.6 Navigation Components

#### Bottom Navigation Bar (Customer App)

**Purpose:** Primary navigation between main sections in customer mobile app.

**Anatomy:**
```
┌──────────────────────────────────────────────┐
│                                              │
│  ┌─────────┐  ┌─────────┐  ┌───┐  ┌──────┐  │
│  │         │  │         │  │ │ │  │      │  │
│  │   🏠   │  │  🔍    │  │ 🛒│  │  ♥   │  │
│  │         │  │         │  │ │ │  │      │  │
│  └────┬────┘  └────┬────┘  └─┬─┘  └──┬───┘  │
│       │            │         │       │       │
│    الرئيسية     البحث     الطلبات   المفضلة  │
│                                              │
│  ┌────────────────────────────────────┐      │
│  │                                    │      │
│  │              👤                    │      │
│  │           الملف الشخصي             │      │
│  └────────────────────────────────────┘      │
│                                              │
└──────────────────────────────────────────────┘
          ↑ Safe area bottom padding
```

**Tabs:**

| # | Label (Arabic) | Label (English) | Icon | Badge |
|---|----------------|-----------------|------|-------|
| 1 | الرئيسية | Home | `home` | — |
| 2 | البحث | Search | `search` | — |
| 3 | الطلبات | Orders | `receipt_long` | Pending count |
| 4 | المفضلة | Favorites | `favorite` | — |
| 5 | الملف الشخصي | Profile | `person` | — |

**States:**

| State | Icon | Label Background | Active Pill |
|-------|------|-----------------|-------------|
| Active | Filled style | `--color-primary` | `--color-primary` at 12dp width |
| Inactive | Outlined style | `--color-text-secondary` | None |
| Disabled | Outlined, dimmed | `--color-text-disabled` | None |
| Alert (Orders) | Outlined + badge | `--color-text-secondary` | None |

**Dimensions:**

| Property | Value |
|----------|-------|
| Height | 64px (including safe area bottom padding) |
| Icon size | 24px |
| Label font | Label Small (11px) |
| Active pill width | 12dp, height 32dp rounded |
| Tab spacing | Evenly distributed |

**RTL:**
- Tab order reversed: Profile (5) → Favorites (4) → Orders (3) → Search (2) → Home (1)
- Icons mirrored if directional (none of these are)
- Badge on Orders tab positioned top-left

**Usage:**
- Customer mobile app navigation
- Primary app structure

**When to use:**
- 3-5 top-level navigation destinations
- Mobile app primary navigation

**When not to use:**
- More than 5 tabs (use top tabs or sidebar)
- Desktop/tablet web (use sidebar navigation)

---

#### Bottom Navigation Bar (Driver App)

**Purpose:** Primary navigation for driver mobile app.

**Anatomy:**

| # | Label (Arabic) | Label (English) | Icon | Badge |
|---|----------------|-----------------|------|-------|
| 1 | لوحة التحكم | Dashboard | `dashboard` | Online/Offline dot |
| 2 | الطلبات | Orders | `list_alt` | New request count |
| 3 | الملف الشخصي | Profile | `person` | — |

**Online/Offline Indicator:**
- Dashboard tab icon has a colored dot: Green (`--color-success`) for Online, Gray for Offline
- Tapping Dashboard shows online/offline toggle

**Dimensions:** Same as customer bottom nav.

---

#### Sidebar Navigation (Dashboard)

**Purpose:** Primary navigation for web dashboard (admin, store manager, support).

**Anatomy:**
```
┌──────────┬────────────────────────────────────┐
│          │                                    │
│  🏪     │           Content Area              │
│  شبرا    │                                    │
│          │                                    │
│ ──────── │                                    │
│          │                                    │
│  📊     │                                    │
│  لوحة    │                                    │
│          │                                    │
│  📦     │                                    │
│  الطلبات │                                    │
│          │                                    │
│  🏷️     │                                    │
│  المنتجات│                                    │
│          │                                    │
│  🚚     │                                    │
│  التوصيل │                                    │
│          │                                    │
│  👥     │                                    │
│  العملاء │                                    │
│          │                                    │
│  📈     │                                    │
│  التقارير│                                    │
│          │                                    │
│ ⚙️      │                                    │
│  الإعدادات│                                   │
│          │                                    │
│ ──────── │                                    │
│          │                                    │
│  👤     │                                    │
│  أحمد   │                                    │
│          │                                    │
└──────────┴────────────────────────────────────┘
```

**States (Navigation Items):**

| State | Background | Text | Icon | Border |
|-------|-----------|------|------|--------|
| Default | Transparent | `--color-text-secondary` | Secondary color | None |
| Hover | `--color-surface-variant` | `--color-text-primary` | Primary color | None |
| Active | `--color-primary-container` | `--color-primary` | Primary color | `2px solid --color-primary` left edge |
| Active (RTL) | Same | Same | Same | Right edge instead of left |
| Disabled | Transparent | `--color-text-disabled` | Disabled | None |

**Dimensions:**

| Property | Expanded | Collapsed (Icons only) |
|----------|----------|----------------------|
| Width | 240-280px | 72px |
| Item height | 44px | 48px |
| Icon size | 24px | 24px |
| Padding | 12px 16px | Centered |
| Section header | 32px top, Label Small | Hidden |

**Sections:**

| Section | Items |
|---------|-------|
| Main | Dashboard, Orders, Products, Delivery |
| Management | Customers, Stores, Drivers |
| Analytics | Reports, Insights |
| System | Settings, Help, Logs |
| User Profile | Avatar + name + role at bottom |

**RTL:**
- Sidebar on the right side
- Icons on the right, text to the left of icon
- Active border on the right edge
- Expand/collapse chevron on the left
- Collapsed: icons only, tooltip opens to the left

**Usage:**
- Admin web dashboard
- Store manager dashboard
- Support agent dashboard

**When to use:**
- Complex navigation with 6+ items
- Desktop-first application
- Dashboard/management interfaces

**When not to use:**
- Simple navigation (3-5 items)
- Mobile-first app (use bottom nav or top tabs)
- Content-focused reading apps

---

#### Top App Bar

**Purpose:** Top-level container for page title, actions, and navigation.

**Anatomy (Customer App):**
```
┌──────────────────────────────────────────┐
│                                          │
│  🏠  المنزل, ٣٥ شارع أحمد...    🔔  🛒  │
│       ↑ Address (tappable)               │
│                                          │
└──────────────────────────────────────────┘
```

**Anatomy (Dashboard):**
```
┌──────────────────────────────────────────┐
│  ☰                            🔔  👤  │
│                                          │
│  لوحة التحكم        🔍                   │
│                                          │
└──────────────────────────────────────────┘
  ↑ Hamburger menu  ↑ Global search  ↑ Avatar
    (mobile toggle)
```

**Variants:**

| Variant | Height | Use Case |
|---------|--------|----------|
| Center-aligned | 64px | Dashboard |
| Small | 56px | Customer app, mobile |
| Medium | 112px (56px + 56px) | Large titles with content |
| Large | 128px | Hero titles on home screen |

**Elements:**

| Element | Position | Description |
|---------|----------|-------------|
| Navigation icon | Leftmost (LTR), Rightmost (RTL) | Hamburger, back arrow, or close |
| Title | Center or left-aligned | Page title |
| Subtitle | Below title (medium/large) | Page description |
| Search field | Center (desktop) | Inline search |
| Action icons | Rightmost (LTR), Leftmost (RTL) | Notifications, profile, cart, settings |
| Overflow menu | End of actions | More options |

**RTL:**
- Navigation icon on the right
- Action icons on the left
- Title aligns to the right
- Address tappable with downward chevron on the left

**Usage:**
- All screens
- Provides consistent top-level structure

---

### 2.7 Dialogs & Bottom Sheets

#### Alert Dialog

**Purpose:** Show important information requiring user acknowledgment.

**Anatomy:**
```
         ┌──────────────────────────┐
         │                          │
         │          ⚠️              │  ← Icon (optional, semantic)
         │                          │
         │    تأكيد الحذف            │  ← Title
         │                          │
         │  هل أنت متأكد من حذف     │  ← Description
         │  هذا العنصر؟ هذا         │
         │  الإجراء لا يمكن          │
         │  التراجع عنه.             │
         │                          │
         │  ┌────────┐  ┌────────┐  │
         │  │ إلغاء  │  │  حذف   │  │
         │  └────────┘  └────────┘  │
         │   Text btn   Contained   │
         │               (error)    │
         └──────────────────────────┘
```

**States:**

| State | Scrim | Dialog | Buttons |
|-------|-------|--------|---------|
| Open | `rgba(0,0,0,0.4)` | Scale 0.95→1.0 + fade | Default state |
| Dismissing | Fade out | Scale 1.0→0.95 + fade | — |

**Dimensions:**

| Property | Mobile | Desktop |
|----------|--------|---------|
| Max width | 320px (90% screen) | 400px |
| Min width | 280px | 360px |
| Border radius | `--radius-lg` (12px) | `--radius-lg` |
| Padding | 24px | 24px |
| Button alignment | Stacked or side-by-side | Side-by-side |

**RTL:**
- Text aligns right
- Confirm button on the right, Cancel on the left (swapped from LTR)
- Icon on the right side of title

**Usage:**
- Confirmation before destructive actions
- Important information acknowledgment
- Error notifications

**When to use:**
- Blocking action that needs acknowledgment
- Critical information that must be seen

**When not to use:**
- Non-critical information (use snackbar/toast)
- Information that doesn't need action (use banner)
- Complex forms or multiple steps (use full-screen dialog or bottom sheet)

---

#### Confirmation Dialog

Same as Alert Dialog but specifically for confirming actions.

**Button Configuration:**

| Action | Button Type | Color |
|--------|-------------|-------|
| Confirm | Contained | `--color-primary` (default) or `--color-error` (destructive) |
| Cancel | Text | `--color-text-secondary` |

---

#### Bottom Sheet (Standard)

**Purpose:** Present additional options or content without leaving current context.

**Anatomy:**
```
┌──────────────────────────────┐
│       ───────────             │  ← Drag handle (32×4px, --radius-full)
│                               │
│  اختيار العنوان                │  ← Title
│                               │
│  ┌──────────────────────────┐ │
│  │ ○  المنزل                │ │
│  │    ٣٥ شارع أحمد عرابي    │ │
│  ├──────────────────────────┤ │
│  │ ○  العمل                 │ │
│  │    ١٢ شارع مصدق          │ │
│  ├──────────────────────────┤ │
│  │ ○  عنوان آخر             │ │
│  │    ▼ أضف عنواناً جديداً  │ │
│  └──────────────────────────┘ │
│                               │
│  ┌──────────────────────────┐ │
│  │        تأكيد              │ │
│  └──────────────────────────┘ │
└──────────────────────────────┘
     ↑ Drag handle at top center
```

**States:**

| State | Sheet Position | Scrim |
|-------|---------------|-------|
| Closed | Below screen (100%) | Transparent |
| Open | 50-70% of screen height | `rgba(0,0,0,0.4)` |
| Dragging | Follows finger | Dynamic |
| Expanded | 90% of screen | `rgba(0,0,0,0.4)` |

**Dimensions:**

| Property | Value |
|----------|-------|
| Top border radius | `--radius-xl` (16px) |
| Sheet width | Full screen width |
| Max height | 70% of screen (standard), 90% (expanded) |
| Drag handle | 32px wide, 4px tall, `--color-border` |

**RTL:**
- Content aligns right
- Drag handle stays centered (no mirroring)
- Sheet slides up from bottom (no directional change)
- Radio/option selection starts from right

**Usage:**
- Address selection
- Payment method selection
- Share options
- Sort/filter controls
- Quick action menus

**When to use:**
- 3-10 options to select from
- Content related to current context (not a new screen)
- Actions that don't need full-screen

**When not to use:**
- Content needs full attention / no background context (use dialog)
- More than 10 selectable items (use full-screen list)
- Critical alerts (use dialog)

---

#### Bottom Sheet (Modal)

**Purpose:** Full-screen subtask like checkout step or product detail from quick view.

**Behavior:**
- Starts at 90% screen height, scrollable to full
- Swipe down to dismiss
- Has close button (×) in header
- Title + subtitle at top
- Content scrolls independently of background

**Usage:**
- Checkout flow (address → payment → review)
- Quick product view
- Order detail from history
- Filter panel (mobile)

---

### 2.8 Feedback & Status Components

#### Snackbar / Toast

**Purpose:** Brief, non-intrusive message about an operation result.

**Anatomy:**
```
┌──────────────────────────────────────┐
│  تمت الإضافة إلى السلة     [تراجع]   │
└──────────────────────────────────────┘
         ↑ Message text         ↑ Action (optional)
```

**Types:**

| Type | Background | Text | Border (Left) | Icon |
|------|-----------|------|---------------|------|
| Default | `#323232` (dark gray) | `#FFFFFF` | None | None |
| Success | `--color-surface` | `--color-text-primary` | `3px solid --color-success` | ✅ |
| Error | `--color-surface` | `--color-text-primary` | `3px solid --color-error` | ❌ |
| Warning | `--color-surface` | `--color-text-primary` | `3px solid --color-warning` | ⚠️ |

**States:**

| State | Behavior |
|-------|----------|
| Appear | Slide up from bottom (mobile) or fade in (desktop) |
| Auto-dismiss | After 3s (short) or 5s (long) |
| Swipe dismiss | Swipe horizontally to dismiss (mobile) |
| Action tap | Execute action, dismiss snackbar |
| Multiple | Queued, shown sequentially |

**Dimensions:**

| Property | Mobile | Desktop |
|----------|--------|---------|
| Width | Full width - 32px margins | Max 480px |
| Min height | 48px | 48px |
| Border radius | `--radius-md` | `--radius-md` |
| Position | Bottom, above nav bar | Bottom-center |
| Bottom offset | 80px (above bottom nav) | 24px |

**RTL:**
- Message right-aligned
- Action button on the left
- Slide animation mirrors direction

**Usage:**
- "Added to cart" confirmation
- "Order placed" success
- Network error notification
- "Undo" action

**When to use:**
- Quick feedback that doesn't need user action (or simple optional action)
- Non-blocking status updates

**When not to use:**
- Critical errors needing resolution (use dialog or inline error)
- Persistent information (use banner)

---

#### Loading States

**Purpose:** Indicate content is being fetched or processed.

**1. Skeleton Screens**
```
┌──────────────────────────────┐
│  ┌────────────────────┐      │  ← Shimmer animation
│  │ ░░░░░░░░░░░░░░░░░░ │      │     (left-to-right gradient)
│  └────────────────────┘      │
│  ────────────────────────    │
│  ░░░░░░░░░░░░    ░░░░░░░░   │
│  ░░░░░░░░░░░░░░░░░░░░░░░░   │
│  ░░░░░░░░                    │
└──────────────────────────────┘
```

- **Animation:** Shimmer gradient sweeping left-to-right at 1.5s cycle
- **Color:** `--color-surface-variant` base, `#E2E8F0` shimmer
- **Layout:** Matches target component dimensions exactly
- **Types:**
  - Card skeleton (rectangular)
  - Text skeleton (lines of varying width)
  - Circle skeleton (avatars)
  - Table skeleton (rows of rectangles)

**2. Button Loading**
- Spinner replaces icon or appears next to label
- Button is disabled during loading
- Keeps same width (prevents layout shift)

**3. Full Page Loading**
- Centered spinner or logo animation
- Delayed 300ms before showing (prevents flash on fast loads)
- After 3s, show "Still loading..." message

**4. Pull to Refresh**
- Standard MD3 pull indicator
- Circle + progress arc at top
- Triggered by pulling content down
- Refresh callback fires on release

**Usage:**
- Initial page load
- Data refresh
- Form submission
- Image loading

---

#### Empty States

**Purpose:** Communicate that content is absent or no results were found.

**Anatomy:**
```
        ┌──────────────────┐
        │                  │
        │       🛒         │  ← Illustration (120px)
        │                  │
        │    سلة التسوق    │  ← Title (Title Large)
        │    فارغة         │
        │                  │
        │  أضف منتجاتك     │  ← Description (Body Medium, secondary)
        │  المفضلة لتبدأ   │
        │                  │
        │  ┌────────────┐  │
        │  │  ابدأ التسوق │  │  ← CTA (Contained button)
        │  └────────────┘  │
        │                  │
        └──────────────────┘
```

**Empty State Templates:**

| Screen | Illustration | Title | Description | CTA |
|--------|-------------|-------|-------------|-----|
| Empty Cart | Shopping bag | سلة التسوق فارغة | أضف منتجاتك المفضلة لتبدأ | ابدأ التسوق |
| No Orders | Delivery box | لا توجد طلبات | لم تقم بأي طلب بعد | اطلب الآن |
| No Results | Search 🔍 | لا توجد نتائج | حاول البحث بكلمة مختلفة | — |
| No Favorites | Heart ♥ | لا توجد مفضلات | لم تقم بإضافة منتجات للمفضلة بعد | تصفح المنتجات |
| No Notifications | Bell 🔔 | لا توجد إشعارات | ستظهر هنا الإشعارات الجديدة | — |
| No Addresses | Location 📍 | لا توجد عناوين | أضف عنواناً للتوصيل | إضافة عنوان |

**When to use:**
- List is empty (not loading, not error)
- Search returns zero results
- Feature has no data yet

**When not to use:**
- Content is loading (use skeleton)
- Error occurred (use error state)
- Content hidden by filter (show count of 0 with reset option)

---

#### Error States

**Purpose:** Communicate that something went wrong and suggest recovery.

**Types:**

| Type | Position | Content | Action |
|------|----------|---------|--------|
| Inline error | Below input | Red text, field highlighted | User corrects input |
| Page error | Center of page | Illustration + "Something went wrong" + "Try Again" button |
| Network error | Top banner | "You're offline" persistent message | "Retry" when back online |
| Server error | Full page | "We're having trouble" + timeout info | "Retry" button + "Contact Support" link |
| Rate limiting | Dialog or inline | "Too many requests, try again later" | Dismiss button |
| 404 | Full page | "Page not found" illustration | "Go Home" button |

**RTL:** Error messages written in Arabic, technical errors in English with Arabic explanation.

---

### 2.9 Tables & Data Display (Dashboard)

#### Data Table

**Purpose:** Display structured data with sorting, filtering, and pagination.

**Anatomy:**
```
┌─────────────────────────────────────────────────┐
│  ┌──────────┬──────────┬────────┬──────┬──────┐ │
│  │ رقم الطلب│ الزبون   │ الحالة │ المبلغ│  تاريخ││  ← Header row
│  ├──────────┼──────────┼────────┼──────┼──────┤ │     (sticky, sortable)
│  │ #12345   │ أحمد    │ ✅     │ ١٨٥  │ ٢١مايو││
│  ├──────────┼──────────┼────────┼──────┼──────┤ │
│  │ #12346   │ سارة    │ ⏳     │ ٢٣٠  │ ٢١مايو││
│  ├──────────┼──────────┼────────┼──────┼──────┤ │
│  │ #12347   │ محمد    │ ❌     │ ٧٥   │ ٢٠مايو││
│  └──────────┴──────────┴────────┴──────┴──────┘ │
│                                                   │
│  عرض ١-١٠ من ١٢٣               ▸ ◀ ١ ٢ ٣ ... ▶  │ ← Pagination
└─────────────────────────────────────────────────┘
```

**Header States:**

| State | Background | Text | Sort Icon |
|-------|-----------|------|-----------|
| Default | `--color-surface-variant` | `--color-text-secondary` | Hidden |
| Hover | `--color-surface-variant` darker | `--color-text-primary` | Visible on hover |
| Active sort | `--color-surface-variant` | `--color-primary` | Visible (asc/desc) |

**Row States:**

| State | Background | Action |
|-------|-----------|--------|
| Default | `--color-surface` (alternating: `#FAFAFA`) | — |
| Hover | `--color-surface-variant` | — |
| Selected | `--color-primary-container` | Tap to select |
| Clickable | Cursor pointer | Tap for detail navigation |

**Dimensions:**

| Property | Value |
|----------|-------|
| Cell padding | 12px 16px |
| Row height | 48px (compact), 56px (default) |
| Header height | 44px |
| Font | Body Medium (cells), Label Large (header) |
| Border | Bottom border `1px solid --color-border` |

**Pagination:**

| Element | Description |
|---------|-------------|
| Row count | "عرض ١-١٠ من ١٢٣" |
| Per page selector | 10 / 25 / 50 / 100 |
| Page navigation | Previous, page numbers, Next |

**RTL:**
- Table starts from right
- Columns reversed
- Sort icon on the left of header text
- Pagination controls reversed (Previous on right)

**Usage:**
- Order management table (dashboard)
- Product inventory table
- Customer list
- Driver earnings table
- Store performance table

**When to use:**
- 5+ records with multiple attributes
- Desktop/tablet screens
- Data that needs comparison

**When not to use:**
- Mobile screens (use card list)
- Less than 5 records (use list or cards)

---

#### Status Pills

**Purpose:** Inline colored indicator showing status at a glance.

**Anatomy:**
```
┌──────────────┐
│  ✅  مكتمل    │
└──────────────┘
```

**Status Mapping:**

| Status | Background | Text Color | Icon |
|--------|-----------|-----------|------|
| Pending | `--color-warning` / `#FEF3C7` | `#92400E` | ⏳ Clock |
| Confirmed / Active | `--color-primary-container` | `--color-primary` | ✓ Check |
| Processing / Preparing | `--color-primary-container` | `--color-primary` | 🔄 Sync |
| Out for Delivery | `--color-accent-container` | `--color-accent` | 🚚 Truck |
| Completed / Delivered | `--color-success` / `#DCFCE7` | `#166534` | ✅ Checkmark |
| Cancelled / Failed | `--color-error` / `#FEE2E2` | `#991B1B` | ❌ X |
| Refunded | `#F3E8FF` | `#6B21A8` | ↩️ Return |
| On Hold | `#FEF9C3` | `#854D0E` | ⏸️ Pause |

**Dimensions:**

| Size | Height | Horizontal Padding | Font |
|------|--------|-------------------|------|
| Small | 18px | 6px | Label Small |
| Medium | 22px | 8px | Label Small |
| Large | 28px | 12px | Label Medium |

**RTL:** Icon on the right, text aligns right.

**Usage:**
- Order status in tables
- Driver status
- Payment status
- Store open/closed status

---

### 2.10 Charts

#### Line Chart

**Purpose:** Show trends over time (revenue, orders, users).

**Anatomy:**
```
  📈
  │
  ١٢٠٠ ┤        ╱╲
       │       ╱  ╲     ╱╲
   ٨٠٠ ┤   ╱╲ ╱    ╲   ╱  ╲
       │  ╱  ╲      ╲ ╱    ╲
   ٤٠٠ ┤ ╱    ╲      ╲      ╲
       │╱      ╲      ╲      ╲
     ٠ ┼──────────────────────────
       │    │    │    │    │
       الاثنين  الثلاثاء  الأربعاء
```

**Specifications:**

| Property | Value |
|----------|-------|
| Line color | `--color-primary` (2px stroke) |
| Line smoothness | Monotone cubic interpolation |
| Area fill | `--color-primary` at 10% opacity |
| Grid lines | `--color-border` (dashed, 1px) |
| Axis labels | `Body Small`, `--color-text-secondary` |
| Tooltip | `--color-surface`, `--elevation-3`, rounded |
| Tooltip trigger | Hover (desktop), tap (mobile) |
| Animation | Draw from left, 500ms duration |
| Y-axis start | 0 (unless data justifies min >0) |

**RTL:**
- X-axis reversed (time flows right-to-left)
- Tooltip position adjusted

**Usage:**
- Revenue over time
- Order volume trends
- User growth
- Product performance

---

#### Bar Chart

**Purpose:** Compare values across categories.

**Specifications:**

| Property | Value |
|----------|-------|
| Bar color (primary) | `--color-primary` |
| Bar color (secondary) | `--color-secondary` |
| Bar color (accent) | `--color-accent` |
| Bar radius | `--radius-sm` (top corners only for vertical) |
| Bar width | 70% of category width max |
| Gap between bars | 8px |
| Value label | Above bar, `Label Small` |
| Orientation | Vertical (time series) or Horizontal (ranking) |

**RTL:**
- Horizontal bars: ranking reversed (highest on right in LTR, highest on left in RTL — generally keep ranking left-to-right for data)
- Vertical bars: order reversed

**Usage:**
- Top-selling products
- Store comparison
- Category performance
- Daily order targets

---

#### Pie/Donut Chart

**Purpose:** Show proportional breakdown of a whole.

**Specifications:**

| Property | Value |
|----------|-------|
| Center hole | 40% of radius (donut) or solid (pie) |
| Center label | Total value, `Title Medium` |
| Segment colors | `--color-primary`, `--color-secondary`, `--color-accent`, `--color-warning`, `--color-error`, plus generated tints |
| Segment stroke | `2px --color-surface` between segments |
| Legend | Below chart, icons + labels, `Body Small` |
| Active segment | Pulled out 5px on hover/tap |
| Animation | Grow from 0 to final arcs, 400ms |

**Usage:**
- Order status distribution
- Revenue by category
- Customer segment breakdown
- Delivery area distribution

---

### 2.11 Maps Components

#### Store Map

**Purpose:** Display nearby stores visually on a map.

**Anatomy:**
```
  ┌──────────────────────────┐
  │                          │
  │     🏪          🏪      │
  │                          │
  │         ● (you)          │
  │              🏪          │
  │                          │
  │  🏪                     │
  │                          │
  └──────────────────────────┘
     ↑ User    ↑ Store pins (teal)
       location
```

**Map Elements:**

| Element | Icon | Color | Behavior |
|---------|------|-------|----------|
| User location | Blue dot with pulse | `#3B82F6` | Center on location |
| Store pin | Storefront icon | `--color-primary` bg, white icon | Tap → info card |
| Pin cluster | Numbered circle | `--color-primary-container` | Tap → zoom in |
| Selected pin | Enlarged pin | `--color-secondary` bg | Shows info window |
| Info card | Small card overlay | `--color-surface` | Store name, rating, promo |

**Controls:**

| Control | Position | Function |
|---------|----------|----------|
| Expand button | Top-right (LTR), top-left (RTL) | Full-screen map |
| Current location | Bottom-right | Re-center on user |
| Zoom buttons | Bottom-right | + / - zoom |
| Search nearby | Top | Geocoded search |

---

#### Tracking Map

**Purpose:** Live order tracking with driver movement.

**Map Elements:**

| Element | Icon | Color | Behavior |
|---------|------|-------|----------|
| Driver | Motorcycle icon | `--color-primary` bg | Moves along route, updated every 5s |
| Customer | Home pin | `--color-accent` bg | Destination marker |
| Store | Store pin | `--color-primary` bg | Origin marker |
| Route | Dashed line | `--color-primary`, 3px | Driver's planned route |
| Driver ETA | Card overlay | `--color-surface` | "Driver will arrive in X min" |
| Safe zone | Radius circle around dest | `--color-success` 10% opacity | Arrival detection |

**Auto-Follow:**
- Camera centers on driver
- Zoom level adjusts to show full route
- User can pan manually, auto-follow resumes after timeout
- "Re-center" button appears when user pans away

**Controls:**

| Control | Function |
|---------|----------|
| Center on driver | Re-follow driver location |
| Zoom to route | Show full route overview |
| Driver card | Name, rating, call, chat (see Driver Card 2.4) |

---

### 2.12 Notification Components

#### In-App Notification List

**Purpose:** Display all notifications grouped by date.

**Anatomy:**
```
┌──────────────────────────────────────┐
│  اليوم                                │  ← Date group header
│                                      │
│  ┌──────────────────────────────────┐│
│  │ ● 🚚  طلبك قيد التوصيل          ││  ← Unread (blue dot)
│  │      طلبك من السوبر ماركت في     ││
│  │      الطريق إليك                 ││
│  │      ٠٢:١٥ م                     ││  ← Timestamp
│  └──────────────────────────────────┘│
│                                      │
│  ┌──────────────────────────────────┐│
│  │ ○ 🔥  تخفيضات جديدة             ││  ← Read (no dot)
│  │      خصم ٢٠٪ على الخضروات        ││
│  │      ١١:٣٠ ص                     ││
│  └──────────────────────────────────┘│
│                                      │
│  أمس                                  │  ← Date group
│  ...                                 │
│                                      │
│         [  تحديد الكل كمقروء  ]      │  ← Mark all read
└──────────────────────────────────────┘
```

**Notification Types & Icons:**

| Type | Icon | Color | Example |
|------|------|-------|---------|
| Order update | `local_shipping` | `--color-primary` | "Order out for delivery" |
| Promotion | `local_offer` | `--color-accent` | "Flash sale on produce" |
| Payment | `payments` | `--color-success` | "Payment confirmed" |
| System | `info` | `--color-text-secondary` | "App update available" |
| Warning | `warning` | `--color-warning` | "Low stock alert" |
| Error | `error` | `--color-error` | "Payment failed" |

**Item States:**

| State | Background | Read Dot |
|-------|-----------|----------|
| Unread | `--color-primary-container` at 30% opacity | Blue dot (6px) |
| Read | Transparent | None |
| Pressed | `--color-surface-variant` | — |

**Interaction:**
- Tap → Navigate to related screen
- Swipe → Dismiss (with undo option)
- Long press → Select mode (batch actions)

**RTL:** Items aligned right, read dot on left side of icon. Timestamp on left side.

**Usage:**
- Notification screen in app
- Notification dropdown in dashboard

---

#### Push Notification

**Purpose:** System push notifications sent to mobile devices.

**Templates:**

| Type | Title | Body | Data |
|------|-------|------|------|
| Order status | طلبك قيد التوصيل 🚚 | طلبك من {store_name} في الطريق إليك. سيصل خلال {minutes} دقيقة. | `{order_id, type: "order_tracking"}` |
| Order delivered | تم توصيل طلبك ✅ | تم توصيل طلبك من {store_name}. تقييم التوصيل؟ | `{order_id, type: "order_delivered"}` |
| Promotion | 🔥 {discount}% تخفيض! | خصم يصل إلى {discount}% على {category} — لفترة محدودة! | `{promo_id, type: "promotion"}` |
| New request (driver) | طلب توصيل جديد 🛵 | {items_count} منتجات، أرباح {earnings} ج.م. | `{order_id, type: "new_delivery"}` |
| Payment | تم تأكيد الدفع 💳 | تم خصم {amount} ج.م. للطلب #{order_id} | `{order_id, type: "payment"}` |
| Low stock (vendor) | مخزون منخفض ⚠️ | {product_name} — متبقي {stock_count} فقط | `{product_id, type: "low_stock"}` |

---

## Section 3: Layout Patterns

### 3.1 Customer App Layout

```
┌──────────────────────────────┐
│         Status Bar           │  ← Safe area top inset
├──────────────────────────────┤
│         App Bar              │  ← 56px
├──────────────────────────────┤
│                              │
│                              │
│        Content Area          │  ← Scrollable, --sp-16 padding
│                              │
│                              │
├──────────────────────────────┤
│     Bottom Navigation        │  ← 64px (incl. safe area)
├──────────────────────────────┤
│      Home Indicator          │  ← Safe area bottom inset
└──────────────────────────────┘
```

**Specifications:**

| Property | Value |
|----------|-------|
| Max content width | 430px (iPhone Max), centered on larger phones |
| Horizontal padding | `--sp-16` |
| Safe areas | Status bar top, home indicator bottom |
| Background | `--color-background` |
| Font | `--font-body` with Arabic text |

---

### 3.2 Driver App Layout

Same base as customer app with modifications:

| Aspect | Modification |
|--------|-------------|
| Active delivery | Full-screen map overlay with floating controls |
| Touch targets | Minimum 48px (in-car use) |
| Content | Large text, high contrast for readability while driving |
| Top bar | Simplified, shows delivery status + ETA |

---

### 3.3 Dashboard Layout

```
Desktop (> 1024px):
┌──────────┬──────────────────────────────────────┐
│          │  Top App Bar (64px)                   │
│ Sidebar  ├──────────────────────────────────────┤
│          │                                       │
│ 240-280px│  Content Area                         │
│          │  Max width 1440px, centered           │
│          │                                       │
│          │                                       │
└──────────┴──────────────────────────────────────┘

Tablet (768-1024px):
┌────┬───────────────────────────────────────────┐
│icon│  Top App Bar (56px)                        │
│ bar├───────────────────────────────────────────┤
│72px│  Content Area                              │
│    │                                            │
└────┴───────────────────────────────────────────┘

Mobile (< 768px):
┌──────────────────────────────┐
│  Top App Bar (56px)          │
├──────────────────────────────┤
│                              │
│  Content Area                │
│                              │
├──────────────────────────────┤
│  Bottom Navigation           │
└──────────────────────────────┘
```

**Breakpoints:**

| Breakpoint | Layout | Sidebar | Content Width |
|-----------|--------|---------|---------------|
| < 768px | Single column, bottom nav | Hidden (hamburger menu) | 100% |
| 768-1024px | Sidebar icons | 72px (collapsed) | Calc(100% - 72px) |
| > 1024px | Full sidebar | 240-280px (expanded) | Calc(100% - sidebar), max 1440px |

---

### 3.4 RTL Grid System

**Grid Columns:**

| Breakpoint | Columns | Margin | Gutter |
|-----------|---------|--------|--------|
| Mobile (0-599px) | 4 | 16px | 16px |
| Tablet (600-1023px) | 8 | 24px | 16px |
| Desktop (1024px+) | 12 | 32px | 16px |

**RTL Grid Rules:**

```css
/* RTL Grid — start from right */
[dir="rtl"] .grid {
  direction: rtl;
}

/* LTR Grid — start from left */
[dir="ltr"] .grid {
  direction: ltr;
}

/* Always use logical properties */
.container {
  padding-inline: var(--sp-16);
}

.item {
  margin-inline-end: var(--sp-16); /* margin-right in LTR, margin-left in RTL */
}
```

**Flexbox Guidelines:**
- Use `gap` property instead of `margin-right`/`margin-left` for spacing
- Use `align-items: flex-start` as default (RTL-safe)
- Use `justify-content: flex-start` which works naturally in both directions

---

## Section 4: Motion Design

### 4.1 Duration & Easing

| Context | Duration | Easing | Usage |
|---------|----------|--------|-------|
| Micro-interactions | 150ms | `ease-out` | Button press, ripple, toggle, checkbox |
| Transitions | 250ms | `ease-in-out` | Tab switch, screen transition, card expand |
| Emphasis | 400ms | `ease-out` | Modal appear, hero animation, element entrance |
| Loading shimmer | 1.5s cycle | `linear` | Skeleton animation |
| Notification | 300ms | `ease-out` | Snackbar, toast appear/disappear |

**Easing Curves:**

```css
--ease-emphasized-decelerate: cubic-bezier(0.05, 0.7, 0.1, 1.0);
--ease-emphasized-accelerate: cubic-bezier(0.3, 0.0, 0.8, 0.15);
--ease-standard: cubic-bezier(0.2, 0.0, 0, 1.0);
```

### 4.2 Transition Patterns

| Pattern | Duration | Easing | Description |
|---------|----------|--------|-------------|
| Tab switch | 250ms | `ease-in-out` | Fade (preferred) or slide |
| Screen push | 300ms | `ease-out` | Slide from right (LTR) / left (RTL) |
| Screen pop | 300ms | `ease-out` | Slide opposite direction |
| Modal appear | 200ms | `ease-out` | Scale 0.95 → 1.0 + fade 0→1 |
| Modal disappear | 150ms | `ease-in` | Scale 1.0 → 0.95 + fade 1→0 |
| Bottom sheet | 300ms | `ease-out` | Slide up from bottom (translateY) |
| FAB transformation | 200ms | `ease-out` | Rotate icon (e.g., + → ✕) |
| Page entrance | 400ms | `ease-out` | Staggered children slide in + fade |
| List item insert | 300ms | `ease-out` | Slide in + fade, staggered 30ms |

### 4.3 Micro-interactions

| Element | Trigger | Animation | Duration |
|---------|---------|-----------|----------|
| Button | Press | Scale 0.97 → 1.0 | 100ms |
| Card | Tap | Elevation 1dp → 2dp → 1dp | 200ms |
| Heart/ Favorite | Tap | Scale 1.0 → 1.3 → 1.0 + fill color | 300ms |
| Quantity +/- | Tap | Bounce 1.0 → 1.15 → 1.0 (value) | 200ms |
| Back gesture | Swipe | Follow finger, rubber-band at edge | Dynamic |
| Pull to refresh | Drag | Standard MD3 indicator rotation | As drag |
| Ripple | Press/tap | Material ripple expanding from touch point | 500ms |
| Checkbox | Tap | Checkmark draw animation | 200ms |
| Chip | Select | Background fill + checkmark reveal | 200ms |
| Switch | Tap | Thumb slide 28px + bg color change | 200ms |

---

## Section 5: Accessibility

### 5.1 Touch Targets

| Platform | Minimum Target | Preferred Target |
|----------|---------------|------------------|
| Mobile | 44x44px | 48x48px |
| Desktop (interactive) | 32x32px (icons) | 40x40px (buttons) |
| Dashboard | 36px row height | 44px row height |
| In-car (Driver app) | 48x48px | 56x56px |

**Spacing Between Targets:**
- Minimum 8px between adjacent touch targets
- Minimum 12px for same-row icon buttons

### 5.2 Contrast Ratios

**WCAG AA Requirements:**

| Text Type | Minimum Ratio | Notes |
|-----------|--------------|-------|
| Body text (≤ 16px) | 4.5:1 | Most text must meet this |
| Large text (≥ 18px or ≥ 14px bold) | 3:1 | Titles, headings |
| UI components | 3:1 | Icon borders, states |

**Key Contrast Checks:**

| Pair | Ratio | Pass? |
|------|-------|-------|
| Primary (#0F766E) on White (#FFFFFF) | ~4.8:1 | ✅ AA for large text, ❌ for body (use for headings/UI only) |
| Primary on Primary Container (#CCFBF1) | ~2.5:1 | ❌ Do not use for text |
| Text Primary (#111827) on White (#FFFFFF) | ~16:1 | ✅ AAA |
| Text Secondary (#6B7280) on White (#FFFFFF) | ~7.5:1 | ✅ AA |
| Accent (#F97316) on White (#FFFFFF) | ~3.5:1 | ❌ AA (use only for large text or decorative) |
| Accent on Accent Container (#FED7AA) | ~2.1:1 | ❌ decorative only |
| Error (#EF4444) on White (#FFFFFF) | ~4.6:1 | ✅ AA |

**Accessibility color overrides:**
- Body text in primary color: Use `--color-text-primary` not `--color-primary`
- Accent text: Use only for large display text (> 18px) or decorative
- Small text in accent: Not recommended; use `--color-text-primary` with accent indicator icon

### 5.3 RTL & i18n

**Global Settings:**
- HTML root: `<html dir="rtl" lang="ar">`
- CSS: All layout uses logical properties (`margin-inline-start`, `padding-inline-end`, `inset-inline-start`)

**Mixed Content:**
```html
<p>
  <!-- Arabic paragraph with English product name -->
  يمكنك شراء <span dir="ltr" lang="en">Sunshine Organic Honey</span>
  بسعر ٥٠ ج.م.
</p>
```

**Date & Time Formats:**

| Format | Arabic (Default) | English |
|--------|------------------|---------|
| Short date | ٢١/٠٥/٢٠٢٦ | 21/05/2026 |
| Long date | ٢١ مايو ٢٠٢٦ | May 21, 2026 |
| Time (12h) | ٠٢:١٥ م | 02:15 PM |
| Time (24h) | ١٤:١٥ | 14:15 |
| Day-month | ٢١ مايو | May 21 |

**Currency:**
- EGP: `٥٠ ج.م.` (amount + space + symbol, RTL order)
- Arabic currency names: جنيه مصري (EGP), دولار أمريكي (USD)

**Number Systems:**
- Default: Western Arabic (`0123456789`)
- Eastern Arabic option: `٠١٢٣٤٥٦٧٨٩`
- Toggle: Respect system setting or user preference

### 5.4 Screen Reader Support

| Element | Requirement |
|---------|-------------|
| Icons | `aria-label` in active language (Arabic: "إضافة إلى المفضلة", English: "Add to favorites") |
| Navigation | Landmarks labeled: `<nav aria-label="التنقل الرئيسي">` |
| Form inputs | Associated `<label>` elements or `aria-label` |
| Dynamic updates | `aria-live="polite"` for status messages |
| Error messages | `role="alert"` on error text |
| Modal/Dialog | `role="dialog"`, `aria-modal="true"`, focus trap |
| Bottom sheet | `role="dialog"`, `aria-modal="true"` |
| Progress/loading | `role="progressbar"`, `aria-valuenow`, `aria-valuemin`, `aria-valuemax` |
| Tab navigation | `role="tablist"`, `role="tab"`, `aria-selected`, `aria-controls` |
| Carousel | `role="region"`, `aria-roledescription="carousel"`, `aria-label` |

**Order of Elements:**
- DOM order must match visual order (especially important for RTL)
- Tab order follows visual reading order (right-to-left in RTL)
- Focus management: On navigation, focus first element of new screen

### 5.5 Reduced Motion

- Respect `prefers-reduced-motion: reduce`:
  - Disable all animations except essential (loading, progress)
  - Replace scale transitions with instant visibility
  - Disable parallax, shimmer, and auto-scrolling
  - Keep transition time to 0ms or 1ms

---

## Section 6: Multi-Platform Adaptations

| Component | Mobile App (Customer/Driver) | Web Dashboard | Notes |
|-----------|----------------------------|---------------|-------|
| **Navigation** | Bottom tab bar (5 items customer, 3 driver) | Left sidebar (expanded) + Top App Bar | Web uses sidebar for wider nav surface |
| **Top App Bar** | 56px, address + actions | 64px, page title + search + actions | Dashboard needs more header content |
| **Buttons** | Full-width primary CTAs, stacked | Inline buttons, compact, side-by-side | Mobile needs larger touch targets |
| **Cards** | 2-column grid (product), full-width (order) | List view or 3-4 column grid | Dashboard prioritizes density |
| **Product Card** | Image-heavy, add-to-cart prominent | Compact, stock info, edit button | Dashboard used for management |
| **Tables** | Card list (no table component) | Full data tables with sort/paginate/filter | Mobile adapts structured data to cards |
| **Inputs** | Full-width, bottom sheet selectors | Inline inputs, dropdown menus, side-by-side | Form factor dictates layout |
| **Dialogs** | Bottom sheet (preferred) or full-screen | Centered dialog (preferred) | Use platform-native patterns |
| **Search** | Full-screen search overlay | Inline search bar in Top App Bar | Mobile search is modal experience |
| **Filters** | Bottom sheet filter panel | Sidebar filter panel or inline chips | Desktop shows filters persistently |
| **Maps** | Native maps (Google Maps SDK, Apple Maps) | Embedded map (Mapbox, Google Maps JS) | Platform-native SDK for performance |
| **Charts** | Simplified sparklines, mini charts | Full interactive charts with tooltips | Mobile shows trends, desktop shows detail |
| **Notifications** | Push notifications + in-app list | Header dropdown + in-app list | Mobile uses push as primary channel |
| **Loading** | Skeleton screens, shimmer | Spinner + skeleton for tables | Mobile avoids raw spinners |
| **Empty States** | Full-screen with illustration | Inline empty state in content area | Mobile uses full canvas |
| **Gestures** | Swipe, pull-to-refresh, long press | Click, hover, keyboard shortcuts, drag | Desktop uses mouse/keyboard interactions |
| **Hover states** | Not applicable (no hover on touch) | Full hover states on all interactive | Critical for desktop UX |
| **Safe Areas** | Status bar, notch, home indicator | Not applicable | Mobile handles device insets |

**Touch vs Click Differences:**

| Interaction | Mobile | Desktop |
|-------------|--------|---------|
| Tap/Click | 300ms delay removed (touch-action: manipulation) | Immediate |
| Hover | Show on first tap (for dropdowns) | Full hover state available |
| Right-click | Long press (context menu) | Right-click (context menu) |
| Drag | Swipe | Click-drag |
| Scroll | Touch scroll | Wheel scroll, scrollbar drag |
| Keyboard | Device keyboard | Physical keyboard + shortcuts |

---

## Section 7: Single Store vs Multi Vendor Component Variations

| Component | Single Store Mode | Multi Vendor Mode |
|-----------|------------------|-------------------|
| **Home Screen** | Product aisles, "Shop by Category" carousel, featured products | Store grid/list, "Shop by Store", featured stores, category → store → product |
| **Navigation tabs** | Home, Search, Orders, Favorites, Profile | Home, Stores, Search, Orders, Profile (Stores replaces Favorites or added) |
| **Product Card** | Same store for all products, no store reference | Store name + logo badge on each card (---sp-2 top) |
| **Search** | Single catalog search, filter by category | Cross-store search + "Filter by store" option |
| **Cart** | Single group items, one subtotal, one store delivery fee | Grouped by store, per-store subtotals, per-store delivery fees |
| **Cart item** | Product name, quantity, price | Store name + product name, quantity, price |
| **Checkout** | One address, one delivery time, one payment, one total | Per-store or consolidated. Option: single payment + multi-store delivery schedule |
| **Order Status** | Standard flow: Pending → Confirmed → Preparing → Out for Delivery → Delivered | Per-store sub-statuses. Master order + per-store delivery tracking |
| **Order Card** | Single store name, single status | Multiple store names, expandable per-store status |
| **Store Card** | Not shown (single store context) | Primary browsing unit |
| **Store Selector** | Hidden — store is the app context | Tab in header, filter option, prominent on home |
| **Product Detail** | Store info minimal or at top | Store name, rating, distance prominently displayed |
| **Checkout Flow** | 3 steps: Address → Payment → Review | 4 steps: Address → Stores (per-store review) → Payment → Confirm |
| **Delivery Tracking** | Single driver, single route | Multiple drivers if order split; or single driver for consolidated |
| **Dashboard** | One store to manage | Store list view → individual store management drill-down |
| **Admin Reports** | Single store performance | Cross-store comparisons, per-store breakdowns, platform-wide analytics |
| **Favorites** | Single store — all products available | Cross-store favorites; store filter within favorites |
| **Promotions** | Store-wide or category-wide | Store-specific and platform-wide promotions |
| **Support Chat** | Single store support | Per-store support routing + platform support |

**Mode Detection:**
- Controlled via backend config: `platform.mode: "single_store" | "multi_vendor"`
- All components read this mode flag and adapt rendering
- CSS class: `.single-store` or `.multi-vendor` on root element for style overrides

---

## Design System Governance

### Naming Conventions

```css
/* Component classes */
.shuba-button--primary {}
.shuba-card--product {}
.shuba-input--search {}

/* Token usage — always use CSS variables */
button {
  background: var(--color-primary);
  border-radius: var(--radius-md);
  padding: var(--sp-12) var(--sp-16);
}

/* RTL-aware classes */
.shuba-button__icon--rtl {}
.shuba-nav--rtl {}
```

### File Organization

```
design-system/
├── tokens/
│   ├── colors.css
│   ├── typography.css
│   └── spacing.css
├── components/
│   ├── button.css
│   ├── card.css
│   ├── input.css
│   └── ...
├── patterns/
│   ├── rtl-grid.css
│   └── layout.css
└── utilities/
    └── animations.css
```

### Contribution Guidelines

1. All new components must be approved by design lead
2. Every component must be documented with all states
3. RTL parity must be verified before merge
4. Accessibility audit required for new patterns
5. No hardcoded values — use tokens exclusively
6. Version tokens when breaking changes occur

---

## Appendix A: CSS Variable Reference

```css
:root {
  /* Colors */
  --color-primary: #0F766E;
  --color-on-primary: #FFFFFF;
  --color-primary-container: #CCFBF1;
  --color-on-primary-container: #0F766E;
  --color-secondary: #10B981;
  --color-on-secondary: #FFFFFF;
  --color-accent: #F97316;
  --color-accent-container: #FED7AA;
  --color-on-accent: #FFFFFF;
  --color-background: #F8FAFC;
  --color-surface: #FFFFFF;
  --color-surface-variant: #F1F5F9;
  --color-on-surface: #111827;
  --color-text-primary: #111827;
  --color-text-secondary: #6B7280;
  --color-text-disabled: #9CA3AF;
  --color-border: #E5E7EB;
  --color-border-focus: #0F766E;
  --color-border-error: #EF4444;
  --color-success: #22C55E;
  --color-on-success: #FFFFFF;
  --color-warning: #F59E0B;
  --color-on-warning: #FFFFFF;
  --color-error: #EF4444;
  --color-on-error: #FFFFFF;

  /* Typography */
  --font-display: 'Tajawal', 'Cairo', 'Noto Kufi Arabic', system-ui, sans-serif;
  --font-body: 'Noto Sans Arabic', 'Segoe UI', system-ui, sans-serif;
  --font-mono: 'JetBrains Mono', 'IBM Plex Mono', ui-monospace, monospace;

  /* Spacing */
  --sp-2: 2px;
  --sp-4: 4px;
  --sp-8: 8px;
  --sp-12: 12px;
  --sp-16: 16px;
  --sp-20: 20px;
  --sp-24: 24px;
  --sp-32: 32px;
  --sp-40: 40px;
  --sp-48: 48px;
  --sp-64: 64px;

  /* Elevation */
  --elevation-0: none;
  --elevation-1: 0 1px 2px rgba(0,0,0,0.05);
  --elevation-2: 0 2px 4px rgba(0,0,0,0.06);
  --elevation-3: 0 4px 6px rgba(0,0,0,0.08);
  --elevation-4: 0 8px 16px rgba(0,0,0,0.10);
  --elevation-5: 0 -4px 24px rgba(0,0,0,0.12);

  /* Border Radius */
  --radius-sm: 4px;
  --radius-md: 8px;
  --radius-lg: 12px;
  --radius-xl: 16px;
  --radius-full: 9999px;

  /* Motion */
  --duration-micro: 150ms;
  --duration-standard: 250ms;
  --duration-emphasis: 400ms;
  --ease-emphasized-decelerate: cubic-bezier(0.05, 0.7, 0.1, 1.0);
  --ease-emphasized-accelerate: cubic-bezier(0.3, 0.0, 0.8, 0.15);
  --ease-standard: cubic-bezier(0.2, 0.0, 0, 1.0);
}

[dir="rtl"] {
  /* Directional adjustments */
}
```

---

## Appendix B: Quick Reference — When to Use What

| Need | Component | Priority |
|------|-----------|----------|
| Primary action | Contained Button | Higher |
| Secondary action | Outlined Button | Medium |
| Tertiary action | Text Button | Lower |
| Single selection | Dropdown, Choice Chip, Radio | — |
| Multi selection | Checkbox, Filter Chip | — |
| Short confirmation | Alert Dialog | — |
| Quick options | Bottom Sheet | — |
| Brief feedback | Snackbar / Toast | — |
| Error feedback | Inline Error / Dialog | — |
| Content loading | Skeleton Screen | — |
| Empty content | Empty State | — |
| Page navigation | Bottom Nav (mobile), Sidebar (desktop) | — |
| Category browsing | Chips, Carousel | — |
| Product browsing | Product Card grid | — |
| Store browsing | Store Card list | — |
| Data comparison | Data Table (desktop), Card List (mobile) | — |
| Trend display | Line Chart | — |
| Proportion display | Donut Chart | — |
| Driver tracking | Tracking Map | — |
| Store locations | Store Map | — |
| User notification | Push + In-App Notification | — |

---

## Appendix C: Review Checklist

- [ ] Every component from the brief documented (Buttons, Inputs, Dropdowns, Chips, Cards, Badges, Navigation, Dialogs, Bottom Sheets, Snackbar, Loading, Empty States, Error States, Tables, Status Pills, Charts, Maps, Notifications)
- [ ] Each component has all states (default, hover, active, disabled, focus, error, loading)
- [ ] Each component has sizes (small, medium, large) documented
- [ ] Color tokens cover all usage scenarios with hex and CSS variable references
- [ ] Typography includes Arabic fonts, correct sizes, weights, line heights
- [ ] RTL considerations documented for every component
- [ ] Accessibility meets WCAG AA standards (contrast ratios documented)
- [ ] Single Store / Multi Vendor component variations addressed
- [ ] Multi-platform adaptations documented (Mobile App vs Web Dashboard)
- [ ] Motion design specifications documented (durations, easings, micro-interactions)
- [ ] Spacing, elevation, border radius, and iconography tokens complete
- [ ] Screen reader and reduced motion guidelines included
