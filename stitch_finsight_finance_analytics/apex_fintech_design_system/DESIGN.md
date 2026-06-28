---
name: Apex Fintech Design System
colors:
  surface: '#12140b'
  surface-dim: '#12140b'
  surface-bright: '#383a2f'
  surface-container-lowest: '#0d0f06'
  surface-container-low: '#1a1d13'
  surface-container: '#1e2117'
  surface-container-high: '#292b20'
  surface-container-highest: '#34362b'
  on-surface: '#e3e4d3'
  on-surface-variant: '#c5c9b1'
  inverse-surface: '#e3e4d3'
  inverse-on-surface: '#2f3127'
  outline: '#8f937d'
  outline-variant: '#454936'
  surface-tint: '#b0d440'
  primary: '#ffffff'
  on-primary: '#283500'
  primary-container: '#ccf15a'
  on-primary-container: '#566d00'
  inverse-primary: '#516600'
  secondary: '#bbc3ff'
  on-secondary: '#001d93'
  secondary-container: '#0231de'
  on-secondary-container: '#b1bbff'
  tertiary: '#ffffff'
  on-tertiary: '#66002a'
  tertiary-container: '#ffd9df'
  on-tertiary-container: '#c60159'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#ccf15a'
  primary-fixed-dim: '#b0d440'
  on-primary-fixed: '#161e00'
  on-primary-fixed-variant: '#3c4d00'
  secondary-fixed: '#dee0ff'
  secondary-fixed-dim: '#bbc3ff'
  on-secondary-fixed: '#000f5d'
  on-secondary-fixed-variant: '#002ccd'
  tertiary-fixed: '#ffd9df'
  tertiary-fixed-dim: '#ffb1c1'
  on-tertiary-fixed: '#3f0018'
  on-tertiary-fixed-variant: '#8f003f'
  background: '#12140b'
  on-background: '#e3e4d3'
  surface-variant: '#34362b'
typography:
  display-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 48px
    letterSpacing: -0.02em
  display-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-lg:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.01em
  label-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.02em
  numeral-xl:
    fontFamily: Plus Jakarta Sans
    fontSize: 36px
    fontWeight: '700'
    lineHeight: 44px
    letterSpacing: -0.03em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  unit: 8px
  container-padding-mobile: 20px
  container-padding-desktop: 40px
  gutter: 16px
  card-gap: 16px
  section-margin: 32px
---

## Brand & Style

This design system is engineered for a premium, high-performance fintech experience. The brand personality is **sophisticated, analytical, and visionary**. It targets a modern audience that values data clarity and aesthetic precision.

The visual style blends **Modern Corporate** reliability with **Glassmorphism** accents. The interface relies on a deep, obsidian-like foundation to allow vibrant data visualizations to pop. Key characteristics include:
- **Depth through Layering:** Using translucent surfaces and subtle glow effects rather than traditional shadows.
- **Data-First Clarity:** Prioritizing numerical readability with high-contrast typography against dark backgrounds.
- **Fluid Interactions:** Smooth transitions between financial states, mirroring the "liquid" nature of modern capital.

## Colors

The palette is anchored by a "Midnight Navy" base to reduce eye strain and provide a canvas for professional data aesthetics.

- **Primary (Electric Lime):** Used for primary calls to action, positive growth indicators, and main balance highlights.
- **Secondary (Neon Blue):** Reserved for technical data, links, and selection states.
- **Semantic Accents:** 
    - **Success:** Vibrant Lime (Primary).
    - **Error/Negative:** Soft Magenta (#FF4081).
    - **Neutral/System:** High-contrast White (#FFFFFF) for primary text and Silver Grey (#94A3B8) for secondary information.
- **Glassmorphic Tints:** Translucent variations of the surface color are used with a 15-25% opacity and 20px background blur for navigation bars and modal overlays.

## Typography

This design system utilizes **Plus Jakarta Sans** for its friendly yet geometric precision, making it ideal for large financial figures and headers. **Inter** is used for functional labels and micro-copy to ensure maximum legibility at small sizes.

**Hierarchical Rules:**
- **Financial Figures:** Use `numeral-xl` or `display-lg` with tight letter-spacing for large account balances.
- **Data Labels:** Always use `label-sm` in all-caps or medium-weight to distinguish from narrative body text.
- **Mobile Adaptivity:** For mobile displays, `display-lg` should scale down to 32px to prevent line-wrapping on currency strings.

## Layout & Spacing

The system follows a strict **8px soft grid** to maintain mathematical harmony.

- **Grid Model:** A 12-column fluid grid is used for desktop, collapsing to a 4-column grid for mobile.
- **Rhythm:** Vertical rhythm is driven by the 8px base unit. Component heights (buttons, inputs) should always be multiples of 8 (e.g., 48px, 56px).
- **Safe Zones:** Mobile layouts must maintain a minimum 20px side margin to ensure content doesn't feel cramped against the bezel.
- **Visual Breathing Room:** Generous whitespace is applied between unrelated card groups (32px+) to prevent "data fatigue."

## Elevation & Depth

Hierarchy is established through **Tonal Elevation** and **Luminescence** rather than heavy shadows.

1.  **Level 0 (Base):** The primary background (#0F1219).
2.  **Level 1 (Cards):** Subtle lift using a slightly lighter surface (#1C212D). Borders are 1px solid with 10% white opacity.
3.  **Level 2 (Active/Floating):** Use a 15% opacity white inner-glow or a very soft, large spread shadow (0px 20px 40px rgba(0,0,0,0.4)).
4.  **Glassmorphic Layer:** Applied to the bottom navigation bar and top headers. Requires a `backdrop-filter: blur(20px)` and a thin top-border highlight (#FFFFFF at 15% opacity) to simulate the edge of a glass pane.

## Shapes

The design system uses a "High-Radius" geometry to feel modern and approachable.

- **Primary Cards:** Use 24px (rounded-xl) for large dashboard containers.
- **Secondary Elements:** Use 16px (rounded-lg) for buttons, input fields, and transaction list items.
- **Data Visuals:** Progress bars and chart lines should have fully rounded caps (pill-shaped) to maintain the soft aesthetic.
- **Interactive States:** Hover or focus states should maintain the same corner radius as the parent element.

## Components

### Buttons
- **Primary:** Filled with Electric Lime (#D9FF66), black text, 16px radius. No shadow; high contrast is enough.
- **Secondary/Ghost:** Translucent background (10% white) with a 1px border. White text.
- **Icon Buttons:** Circular or slightly rounded squares with a glassmorphic background.

### Cards & Containers
- Dashboards utilize "High-Impact" cards for total balances—these can use a primary color background or a subtle gradient.
- Transaction cards use the Surface color (#1C212D) with 1px borders.

### Data Visualization
- **Line Charts:** Use a 3px stroke width with a soft glow (drop-shadow with color of the line).
- **Donut Charts:** Use thick strokes (12px+) with rounded ends.
- **Trend Indicators:** Small chips with "up/down" arrows using semantic Green/Red, but with low-opacity background fills to keep the UI professional.

### Form Elements
- **Input Fields:** Darker than the card background, subtle 1px focus ring using the Secondary Blue.
- **Segmented Controls:** Glass-style container with a sliding physical-style pill indicating the active state.