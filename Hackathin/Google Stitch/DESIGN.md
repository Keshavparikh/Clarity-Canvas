---
name: The Clarity Canvas
colors:
  surface: '#fbf9f9'
  surface-dim: '#dcd9da'
  surface-bright: '#fbf9f9'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f6f3f3'
  surface-container: '#f0edee'
  surface-container-high: '#eae7e8'
  surface-container-highest: '#e4e2e2'
  on-surface: '#1b1b1c'
  on-surface-variant: '#44474b'
  inverse-surface: '#303031'
  inverse-on-surface: '#f3f0f0'
  outline: '#74777b'
  outline-variant: '#c4c6cb'
  surface-tint: '#556069'
  primary: '#172129'
  on-primary: '#ffffff'
  primary-container: '#2c363f'
  on-primary-container: '#949faa'
  inverse-primary: '#bdc8d3'
  secondary: '#5b5f63'
  on-secondary: '#ffffff'
  secondary-container: '#e0e3e8'
  on-secondary-container: '#616569'
  tertiary: '#2a1d0f'
  on-tertiary: '#ffffff'
  tertiary-container: '#413223'
  on-tertiary-container: '#af9a86'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#d9e4ef'
  primary-fixed-dim: '#bdc8d3'
  on-primary-fixed: '#131d25'
  on-primary-fixed-variant: '#3e4851'
  secondary-fixed: '#e0e3e8'
  secondary-fixed-dim: '#c4c7cb'
  on-secondary-fixed: '#181c20'
  on-secondary-fixed-variant: '#43474b'
  tertiary-fixed: '#f7dec8'
  tertiary-fixed-dim: '#dac2ad'
  on-tertiary-fixed: '#26190c'
  on-tertiary-fixed-variant: '#544434'
  background: '#fbf9f9'
  on-background: '#1b1b1c'
  surface-variant: '#e4e2e2'
typography:
  h1:
    fontFamily: Newsreader
    fontSize: 32px
    fontWeight: '500'
    lineHeight: '1.3'
    letterSpacing: -0.01em
  body-main:
    fontFamily: Lora
    fontSize: 20px
    fontWeight: '400'
    lineHeight: '1.6'
  jargon-text:
    fontFamily: Space Mono
    fontSize: 18px
    fontWeight: '400'
    lineHeight: '1.5'
  caption:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '400'
    lineHeight: '1.4'
    letterSpacing: 0.02em
  marginalia:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '400'
    lineHeight: '1.5'
spacing:
  page-margin-left: 120px
  page-margin-right: 320px
  page-margin-top: 80px
  section-gap: 64px
  paragraph-gap: 32px
  inline-gap: 12px
---

## Brand & Style

This design system is built upon the principles of **Minimalism** and **Editorial Design**, specifically tailored for high-cognition deep work. It prioritizes the "quiet" workspace, evoking a sense of intellectual calm and academic rigor. 

The aesthetic draws inspiration from modern literary journals and high-end print typography. By removing common digital affordances like shadows and gradients, the system shifts the user's focus entirely to content and structure. The emotional response is one of clarity, intentionality, and focus, treating the screen not as a flickering interface, but as a stable, physical canvas for thought.

## Colors

The palette is rooted in organic, earthy tones that reduce eye strain during long working sessions. The **Background** uses a warm cream to mimic high-quality paper stock, providing a softer contrast than pure white. 

**Primary** is reserved for high-contrast elements: structural borders and primary headings. The **Surface** white is used sparingly for active workspaces or cards to lift them subtly from the page background. The **Accent** sage green is a functional color, used exclusively for technical jargon, AI-generated insights, and annotations, distinguishing machine-assisted content from human thought without breaking the serene aesthetic.

## Typography

Typography is the primary vehicle for hierarchy in this design system. We utilize a sophisticated mix of serif, sans-serif, and monospaced faces to categorize information types. 

- **Serifs (Newsreader & Lora):** Used for the core narrative and intellectual output. They provide the "literary" feel.
- **Sans-Serif (Inter):** Used for functional UI labels, metadata, and marginalia. This separates the "tools" from the "content."
- **Monospace (Space Mono):** Specifically for technical terms and AI-annotated text.

Maintain generous line-heights (1.5x - 1.6x) for the body text to ensure maximum readability and a premium, spacious feel.

## Layout & Spacing

The layout philosophy follows a **Marginalia Grid**. This is a fixed-width approach that mimics a classic manuscript. 

The central content column is flanked by a massive 320px right margin. This "gutter" is the dedicated home for annotations, AI insights, and references, preventing the main text from becoming cluttered. Horizontal breathing room is enforced by a minimum 120px left margin. Spacing between sections should be aggressive and generous, utilizing vertical white space rather than lines to denote transitions.

## Elevation & Depth

This design system intentionally rejects depth through Z-index shadows. Hierarchy is instead achieved through **structural outlines and tonal shifts**.

- **Zero Shadows:** No element should cast a shadow.
- **1px Borders:** Use the Primary color (#2C363F) for active or structural borders and the Muted color (#D1D1CC) for secondary or inactive containers.
- **Tonal Layering:** Active areas or focused inputs may transition from the Background cream to the Surface white to indicate state.
- **Rule Lines:** Thin horizontal rules (1px) are used to separate major logical blocks, maintaining the print-like aesthetic.

## Shapes

The design system uses a **Sharp (0px)** shape language. Every container, button, and input field must have 90-degree corners. This reinforces the architectural and "canvas" nature of the workspace, aligning with the grid-based, print-inspired aesthetic. Rounded corners are strictly prohibited as they introduce a "software-like" softness that contradicts the intellectual rigor of the brand.

## Components

### Buttons
Buttons are rectangular with a 1px border. Primary buttons use a Primary color fill with Surface text. Secondary buttons use a Primary border with Primary text and a transparent background.

### Input Fields
Inputs are underlined or fully boxed with a 1px Primary border. They use the Surface white for the background to indicate interactivity. Focus states are shown by increasing the border weight to 2px, never by adding a glow or shadow.

### Marginalia Chips
Small, Inter-font labels that sit in the 320px right margin. They should align vertically with the paragraph they reference. If they contain AI-generated text, they use the Accent (Sage Green) for text and border.

### Cards
Cards are simple 1px Muted-colored boxes. They do not have shadows. Use them sparingly to group related metadata or toolsets within the sidebars.

### Checkboxes & Radios
Custom-styled as stark squares (checkboxes) and diamonds (radios) to maintain the sharp geometric theme. Use the Primary color for the "checked" state.