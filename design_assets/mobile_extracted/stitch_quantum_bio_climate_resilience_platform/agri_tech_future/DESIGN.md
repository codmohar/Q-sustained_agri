---
name: Agri-Tech Future
colors:
  surface: '#f7f9fb'
  surface-dim: '#d8dadc'
  surface-bright: '#f7f9fb'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f4f6'
  surface-container: '#eceef0'
  surface-container-high: '#e6e8ea'
  surface-container-highest: '#e0e3e5'
  on-surface: '#191c1e'
  on-surface-variant: '#47464f'
  inverse-surface: '#2d3133'
  inverse-on-surface: '#eff1f3'
  outline: '#787680'
  outline-variant: '#c8c5d0'
  surface-tint: '#5b598c'
  primary: '#070235'
  on-primary: '#ffffff'
  primary-container: '#1e1b4b'
  on-primary-container: '#8683ba'
  inverse-primary: '#c4c1fb'
  secondary: '#006e2f'
  on-secondary: '#ffffff'
  secondary-container: '#6bff8f'
  on-secondary-container: '#007432'
  tertiary: '#02003c'
  on-tertiary: '#ffffff'
  tertiary-container: '#09007e'
  on-tertiary-container: '#767aff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#e3dfff'
  primary-fixed-dim: '#c4c1fb'
  on-primary-fixed: '#181445'
  on-primary-fixed-variant: '#444173'
  secondary-fixed: '#6bff8f'
  secondary-fixed-dim: '#4ae176'
  on-secondary-fixed: '#002109'
  on-secondary-fixed-variant: '#005321'
  tertiary-fixed: '#e1e0ff'
  tertiary-fixed-dim: '#c0c1ff'
  on-tertiary-fixed: '#07006c'
  on-tertiary-fixed-variant: '#2f2ebe'
  background: '#f7f9fb'
  on-background: '#191c1e'
  surface-variant: '#e0e3e5'
  quantum-indigo: '#1E1B4B'
  resilience-green: '#22C55E'
  warning-amber: '#F59E0B'
  emergency-red: '#EF4444'
  data-blue: '#0EA5E9'
typography:
  headline-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '700'
    lineHeight: '1.2'
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '700'
    lineHeight: '1.2'
  headline-md:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: '1.3'
  body-lg:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '400'
    lineHeight: '1.6'
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: '1.6'
  data-display:
    fontFamily: JetBrains Mono
    fontSize: 20px
    fontWeight: '600'
    lineHeight: '1.0'
    letterSpacing: -0.05em
  data-label:
    fontFamily: JetBrains Mono
    fontSize: 12px
    fontWeight: '500'
    lineHeight: '1.0'
  label-sm:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '500'
    lineHeight: '1.0'
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  base: 4px
  gutter: 16px
  margin-mobile: 16px
  margin-desktop: 32px
  max-width: 1440px
---

## Brand & Style

The design system embodies "Agri-Tech Future"—a high-precision convergence of quantum computing and rugged agricultural utility. It is designed for farmers, agronomists, and climate scientists who operate in high-stakes environments where data must be both mathematically perfect and immediately actionable.

The aesthetic follows a **Corporate / Modern** framework with **Minimalist** efficiency. It prioritizes clarity and speed of perception under daylight conditions. The visual language balances "Quantum" (technical, deep, precise) with "Resilience" (organic, growing, protective). 

Key principles:
- **Scientific Precision:** Utilizing monospaced accents and grid-aligned data points to evoke laboratory accuracy.
- **Urgent Clarity:** Using high-contrast light mode surfaces to ensure readability in direct sunlight (field usage).
- **Human-Centric Tech:** Incorporating soft voice-interface cues and organic green tones to remain accessible and grounded.

## Colors

The palette is optimized for high-contrast visibility in daylight. 

- **Primary (Quantum Indigo):** Used for structural elements, heavy typography, and deep technical data visualizations. It provides the "anchor" for the platform's authority.
- **Secondary (Resilience Green):** Represents agricultural health. Used for "Safe" statuses, successful syncs, and positive growth trends.
- **Accents (Warning/Emergency):** Reserved strictly for risk. Amber indicates a deviation from the norm (climate alerts), while Red signifies immediate action required (crop failure/severe weather).
- **Neutral:** A crisp, blue-tinted white base (`#F8FAFC`) reduces glare while maintaining a clean, technical laboratory feel.

## Typography

The system utilizes two distinct font families to separate "Narrative" from "Data."

- **Inter (Headings/Body):** Chosen for its exceptional legibility and neutral, professional tone. Used for instructions, chatbot responses, and general navigation.
- **JetBrains Mono (Data/Labels):** Used for sensor readings, quantum scores, and time-stamps. The monospaced nature ensures that fluctuating numbers do not cause layout shifts, maintaining a sense of technical stability.

On mobile, headlines are scaled down to maximize screen real estate for map-based visualizations. All labels for sensor data should be set in uppercase JetBrains Mono to emphasize their role as metadata.

## Layout & Spacing

This design system uses a **Fluid Grid** with a strict 4px baseline shift to ensure all elements align to a technical rhythm.

- **Desktop:** 12-column grid with 32px margins. Components like "Farm Health" and "Regional Risks" span multiple columns to allow for dense data visualization.
- **Mobile:** 4-column grid with 16px margins. Layouts reflow into a single vertical stack, prioritizing the "Climate Status" and "Risk Meter" at the top of the scroll.
- **Dashboard Logic:** Content is modular. Information is grouped into "Data Pods" (cards) that can be reordered based on user priority (e.g., placing the AI Chatbot front-and-center during an emergency).

## Elevation & Depth

To maintain a "Data-First" utility, depth is used sparingly to indicate priority rather than decorative flourish.

- **Tonal Layers:** The primary surface is the background neutral. Secondary surfaces (cards) use a pure white background with a very subtle, low-contrast 1px outline (`#E2E8F0`).
- **Functional Shadows:** Only "active" elements like the Emergency Alert or the AI Chatbot overlay use shadows. These are **Ambient Shadows**: soft, deep Indigo-tinted blurs that lift the component significantly above the map data.
- **Spatial Overlays:** Map markers and real-time sensor overlays use semi-transparent white backgrounds with a subtle backdrop blur to ensure legibility without completely obscuring the geographic data beneath.

## Shapes

The shape language is **Soft (0.25rem)**, reflecting a professional, industrial-tool aesthetic. 

- **Primary Components:** Buttons and input fields use a 4px corner radius to maintain a crisp, precise feel.
- **Status Indicators:** The Risk Meter and gauge components utilize perfectly circular forms or pill-shaped bars to distinguish "Status" indicators from "Action" containers.
- **Data Cards:** Use a consistent 8px (`rounded-lg`) corner to provide a subtle distinction from the more rigid input elements.

## Components

### High-Contrast Data Cards
Cards must have a pure white background with a 1px `indigo-100` border. Headers within cards should use `data-label` typography. Numerical values within cards must be displayed in `data-display` style to emphasize their quantum precision.

### Risk Meter Gauges
Gauges are semi-circular or linear with a continuous gradient scale (Green → Amber → Red). The current status indicator is a sharp Indigo needle or a high-contrast white stroke. These must be large enough to be readable from an arm's length (field use).

### Voice-Centric UI
The emergency system UI features a pulsing "Aura" effect. When the voice system is active, the primary indigo color expands and contracts in a soft glow. Critical alerts trigger a full-screen "Flash" of Emergency Red at a slow frequency (1hz) accompanied by haptic vibration tokens.

### Buttons & Inputs
Buttons are solid `quantum-indigo` for primary actions and outlined for secondary actions. Input fields use `JetBrains Mono` for typed text to maintain consistency with data entry.

### AI Chatbot
The chatbot sits in a persistent floating action container. It uses a `tertiary-indigo` tint for its background to distinguish AI-generated advice from raw sensor data.