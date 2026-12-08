---
name: "Al-Ola Pharmacy — Design System"
description: "Modern, trustworthy Arabic-first healthcare & pharmacy design system pairing steel blue authority with soft ice-blue surfaces and warm coral accents."
---

## Overview

Al-Ola Pharmacy (صيدلية العلا) is a modern digital pharmacy experience built on medical trust, clarity, and approachable care. The interface is Arabic-first (`dir="rtl"`), pairing generous white breathing room and soft ice-blue illustration containers with high-contrast steel blue actions and restrained coral accents.

The design style is **Corporate / Modern Minimalism** with crisp flat surfaces, soft rounded geometry, and calm, reassuring microcopy.

## Colors

The palette centers on steel blue (`#1C6090` / `#004A75`) for medical authority and trust, supported by soft ice-blue (`#E8F2FF`) for soothing illustration cards and surfaces, and vibrant coral (`#FF7A59`) reserved for small brand highlights and warm accents.

- **Steel Blue (`brand-emerald`):** `#1C6090` — primary brand color for actions, icons, and trust.
- **Deep Steel Blue (`brand-deep`):** `#004A75` — dark primary for splash background, hover states, and depth.
- **Soft Ice Blue (`brand-mint`):** `#E8F2FF` — soft ice-blue card background for onboarding illustrations and subtle pills.
- **Brand Coral (`brand-coral`):** `#FF7A59` — warm, friendly accent used sparingly.
- **Brand Ink (`brand-ink`):** `#161C23` — crisp deep-slate ink for primary headings and body text.
- **Brand Background (`brand-bg`):** `#F8F9FE` — clean, airy off-white tinted background across light screens.
- **Light & Dark Roles:** Semantic surface, container, and `on-*` foreground roles ensure WCAG AA contrast across all interactive elements.

```yaml
colors:
  brand-emerald: "#1C6090"
  brand-deep: "#004A75"
  brand-mint: "#E8F2FF"
  brand-coral: "#FF7A59"
  brand-ink: "#161C23"
  brand-bg: "#F8F9FE"
  light:
    primary: "#1C6090"
    on-primary: "#FFFFFF"
    primary-container: "#004A75"
    on-primary-container: "#E8F2FF"
    secondary: "#A7391E"
    on-secondary: "#FFFFFF"
    secondary-container: "#FF7A59"
    on-secondary-container: "#6E1500"
    tertiary: "#7D5400"
    on-tertiary: "#FFFFFF"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    background: "#F8F9FE"
    on-background: "#161C23"
    surface: "#F8F9FE"
    surface-dim: "#D9DADE"
    surface-bright: "#F8F9FE"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#E8F2FF"
    surface-container: "#EDEEF2"
    surface-container-high: "#E7E8EC"
    on-surface: "#161C23"
    on-surface-variant: "#41474F"
    outline: "#717880"
    outline-variant: "#C1C7D0"
  dark:
    primary: "#96CCFF"
    on-primary: "#003353"
    primary-container: "#1C6090"
    on-primary-container: "#E8F2FF"
    secondary: "#FFB4A2"
    on-secondary: "#621100"
    secondary-container: "#862208"
    on-secondary-container: "#FF9B82"
    error: "#FFB4AB"
    on-error: "#690005"
    background: "#004A75"
    on-background: "#FFFFFF"
    surface: "#004A75"
    surface-container-lowest: "#001D32"
    surface-container-low: "#1C6090"
    surface-container: "#191C1F"
    surface-container-high: "#272A2E"
    on-surface: "#FFFFFF"
    on-surface-variant: "#E8F2FF"
    outline: "#8B919A"
    outline-variant: "#41474F"
```

## Typography

Arabic-first typography using **IBM Plex Sans Arabic** across both display/headline and body roles for crisp geometric clarity in both Arabic and English (`AL-OLA PHARMACY`, `English` toggle). **IBM Plex Mono** is reserved for prescription codes or numeric identifiers.

```yaml
typography:
  display-lg:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: 0px
  display-lg-mobile:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: 0px
  headline-lg:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 34px
    fontWeight: 700
    lineHeight: 42px
    letterSpacing: 0px
  headline-lg-mobile:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 26px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: 0px
  headline-md:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 22px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: 0px
  title-md:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  label-lg:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 15px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  label-sm:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0px
  mono-sm:
    fontFamily: "IBM Plex Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.2px
```

## Layout & Spacing

Mobile-first single-column layout (`390px` viewport) with `dir="rtl"` on `<html>`, `24px` horizontal page padding, and generous vertical rhythm built on a `4px` / `8px` spacing grid.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 48px
  page-margin: 24px
```

## Elevation & Depth

Flat tonal layering without heavy drop shadows. Hierarchy is achieved through clean white backgrounds (`light-surface`), soft mint illustration containers (`light-surface-container-low`), and solid deep emerald primary buttons (`light-primary`). Avoid `backdrop-blur` and decorative gradients.

## Shapes

Friendly, approachable rounded geometry: `16px` (`lg`) for primary CTA buttons, `24px` (`xl`) for onboarding illustration cards, and `9999px` (`full`) for language pills, step indicators, and caption badges.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 16px
  lg: 20px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Calm, responsive transitions for button states and onboarding step indicators.

```yaml
motion:
  state-change:
    duration: 150ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 250ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

Warm, reassuring, and medically trustworthy Arabic copy. Keep headlines concise and action-oriented, body descriptions to two short lines, and disclaimers clear and understated.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
