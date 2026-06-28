---
name: Luminous Fintech
colors:
  surface: '#0f131e'
  surface-dim: '#0f131e'
  surface-bright: '#353945'
  surface-container-lowest: '#0a0e19'
  surface-container-low: '#171b27'
  surface-container: '#1b1f2b'
  surface-container-high: '#262a36'
  surface-container-highest: '#313441'
  on-surface: '#dfe2f2'
  on-surface-variant: '#c6c8b3'
  inverse-surface: '#dfe2f2'
  inverse-on-surface: '#2c303c'
  outline: '#90927f'
  outline-variant: '#464838'
  surface-tint: '#b9d15a'
  primary: '#ffffff'
  on-primary: '#2b3400'
  primary-container: '#d5ee73'
  on-primary-container: '#5a6c00'
  inverse-primary: '#546500'
  secondary: '#c0c6db'
  on-secondary: '#2a3040'
  secondary-container: '#404658'
  on-secondary-container: '#afb5c9'
  tertiary: '#ffffff'
  on-tertiary: '#1000a9'
  tertiary-container: '#e1e0ff'
  on-tertiary-container: '#4f51dd'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#d5ee73'
  primary-fixed-dim: '#b9d15a'
  on-primary-fixed: '#181e00'
  on-primary-fixed-variant: '#3f4c00'
  secondary-fixed: '#dce2f7'
  secondary-fixed-dim: '#c0c6db'
  on-secondary-fixed: '#151b2b'
  on-secondary-fixed-variant: '#404658'
  tertiary-fixed: '#e1e0ff'
  tertiary-fixed-dim: '#c0c1ff'
  on-tertiary-fixed: '#07006c'
  on-tertiary-fixed-variant: '#2f2ebe'
  background: '#0f131e'
  on-background: '#dfe2f2'
  surface-variant: '#313441'
typography:
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '500'
    lineHeight: 28px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.02em
  display-price:
    fontFamily: Plus Jakarta Sans
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 48px
    letterSpacing: -0.03em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  container-padding: 20px
  stack-gap: 16px
  section-gap: 24px
  gutter: 12px
---

## Brand & Style

The design system embodies a premium, high-tech financial atmosphere that prioritizes clarity, wealth visualization, and modern sophistication. It targets a tech-savvy demographic that values speed and aesthetic precision.

The visual direction is a blend of **Modern Corporate** and **Glassmorphism**. It utilizes a deep, architectural dark mode as the foundation, punctuated by high-vibrancy "electric" accents that draw the eye to critical financial data. The interface feels deep and layered, using subtle transparency and blur effects to create a sense of physical space within the digital screen. The emotional response is one of confidence, security, and forward-thinking innovation.

## Colors

This design system is built on a high-contrast dark foundation. 

- **Primary (Electric Lime):** Used for high-impact cards, primary action buttons, and positive growth indicators. It represents wealth and energy.
- **Secondary (Deep Slate):** Used for container backgrounds and card surfaces to provide a subtle lift from the base background.
- **Tertiary (Digital Blue):** Used for data visualization, secondary accents, and interactive links.
- **Neutral (Midnight):** The absolute background of the application, providing the necessary depth for glassmorphism to thrive.
- **Semantic Colors:** Green (#4ADE80) for income/success and Red (#F87171) for expenses/alerts, used sparingly to maintain the premium feel.

## Typography

The typography utilizes **Plus Jakarta Sans** across all levels to maintain a friendly yet professional geometric appearance. 

For financial data, use the `display-price` style to ensure numbers are the focal point of the dashboard. Headlines use tighter letter-spacing to feel more "locked-in" and editorial. Body text maintains generous line-heights to ensure readability against dark backgrounds, while labels use slightly increased letter-spacing and medium weights to ensure they don't disappear into the dark UI.

## Layout & Spacing

The layout follows a **Fluid Grid** model with a focus on mobile-first interaction. 

- **Margins:** Standard side margins are set to 20px on mobile to maximize horizontal real estate while maintaining a clear frame.
- **Rhythm:** An 8px linear scale is used for all internal component spacing, while a 4px scale is used for very tight elements like label-to-icon pairings.
- **Cards:** Dashboard items should use a 2-column grid on larger mobile devices and tablets, reflowing to a single column for primary focus items like the "Total Balance" card.
- **Safe Areas:** Ensure a minimum bottom clearance of 80px to account for the floating navigation bar.

## Elevation & Depth

Hierarchy is established through **Tonal Layers** and **Glassmorphism**.

1.  **Level 0 (Base):** Midnight neutral background.
2.  **Level 1 (Surfaces):** Deep Slate cards with 60% opacity and a 20px backdrop blur. This creates the "glass" look, allowing background gradients or elements to peak through.
3.  **Level 2 (Active/High Impact):** Solid vibrant colors (like the primary lime) or surfaces with a subtle 1px inner stroke (#FFFFFF at 10% opacity) to simulate light catching the edge of a glass pane.
4.  **Shadows:** Use large, soft ambient shadows (Blur: 40px, Spread: -10px) with a 20% opacity of the background color to lift elements without creating "dirt" on the screen.

## Shapes

The shape language is dominated by **Rounded** geometry. 

- **Cards & Containers:** Use `rounded-xl` (1.5rem / 24px) to create a soft, friendly container for rigid financial data.
- **Buttons & Chips:** Use pill-shaped (full radius) for high-frequency interactions like "Add Expense" or "Sync" to distinguish them clearly from informational cards.
- **Inputs:** Maintain the `rounded-lg` (1rem / 16px) standard to align with the card language while feeling slightly more structured.

## Components

### Dashboard Header
The header should feature the user's avatar on the left with the greeting **"Hello Rayyan"** followed by the current date in a smaller `label-sm` style. Search and Notification icons should be contained in glass-morphic circles on the right.

### Cards
- **Primary Balance Card:** Uses the primary lime color as a solid background with dark text for maximum impact.
- **Transaction Cards:** Glass-morphic backgrounds with a leading icon container that uses a slightly darker shade of the secondary color.

### Buttons
- **Primary Floating Action:** A pill-shaped primary color button (e.g., the "+" button in the nav) to signify the most important user action.
- **Secondary Actions:** Outline or glass-morphic buttons with icon-label pairings.

### Navigation Bar
A floating dock at the bottom of the screen. The dock itself should be glass-morphic with a 40px backdrop blur. The active state is indicated by a white circular background behind the icon.

### Inputs & Progress
Progress rings (like category spending) should use high-contrast gradients against the dark surface. Input fields should use the Deep Slate background with subtle 1px borders.