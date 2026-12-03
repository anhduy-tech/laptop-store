# Lapstore UI — VERDANT V3

The Lapstore storefront and staff portals follow the design system in
[`../../UI/V3/DESIGN-SYSTEM.md`](../../UI/V3/DESIGN-SYSTEM.md), with source tokens in
[`../../UI/V3/tokens.css`](../../UI/V3/tokens.css). The application implementation lives in
`src/main/resources/static/css/theme.css`; Tailwind's matching brand scale is in
`src/main/frontend/input.css`.

## Visual foundations

| Role | Token | Value |
|---|---|---|
| Page canvas | Cloud | `#f5faf7` |
| Primary surface | White | `#ffffff` |
| Main text | Ink 900 | `#17221e` |
| Secondary text | Muted | `#5a6a63` |
| Primary action / staff navigation | Deep Forest | `#063d32` |
| Links and active accents | Emerald | `#08775a` |
| Tonal surface | Soft Mint | `#bdf1d9` |
| Decorative divider | Line | `#dce7e1` |
| Control border | Line Strong | `#6e847a` |

Use one intentional gradient surface per screen: Emerald Flow for illustration and empty
states, Deep Night for hero/approval surfaces, the Forest navigation gradient for the
sidebar, or Soft Mist for tonal callouts. Keep canvas and storefront headers solid. Glass
is reserved for small chips/cards placed on a gradient surface; use the shared glass fill,
edge, and blur tokens. Never apply glass to forms, tables, toolbars, or dense data.
Cards use soft Forest-tinted elevation rather than heavy borders.
Staff workspace pages use the subtle radial/glass background treatment shared with CMS
and Partner. Staff sign-in uses a responsive split welcome panel inspired by Partner;
admin sign-in remains a separate layout.

## Components and accessibility

- Typography uses Inter with Arial/sans-serif fallbacks; Vietnamese content remains
  first-class. Use the shared 40/32/24/20px heading scale and tabular numerals for amounts.
- Buttons use Deep Forest for primary actions, Mint for secondary actions, and semantic
  red only for destructive actions. Standard controls are 40px, compact desktop controls
  are 32px, and touch targets are at least 44px.
- Inputs are white, 48px high, use a visible 3:1 control border, and show an Emerald focus
  border with a Mint halo. Labels sit above fields; helper text sits below.
- Cards use 20–24px radii; inputs use 12px; primary buttons and chips use pill radii.
- Status badges always include a dot and a text label, with accessible success, warning,
  danger, info, and neutral tints. Meaning never depends on color alone.
- The default presentation is light to match V3. The existing user-selectable dark mode
  remains available as a Forest-based companion theme.
- Reduced-motion preferences and visible keyboard focus remain supported.

## Staff data tables

- Keep one search control visible in the web bar. When a page has multiple tables, use
  the settings control to choose which table the search applies to; do not repeat a
  search title beside the input.
- Show active search and column conditions as removable filter chips. Use text inputs
  for ordinary text columns and selects only for status/tag columns.
- Keep table searches and column conditions empty on a fresh page visit; never restore
  prior search or filter values automatically. An amount condition is active only after
  entering a value or range bound.
- Keep date and amount controls aligned in a consistent responsive grid. Amount filters
  support equality, comparisons, and ranges.
- Keep action-button labels visible next to their icons; use icon-only buttons only for
  explicitly icon-labeled controls.
- Reuse server pagination when the page already provides it. Tables without server
  pagination use a 12-row client-side page and an editable page number.
- Hide redundant visible page headings on table-list views while retaining a
  screen-reader heading. Keep page titles on detail and form views.
- Place sidebar collapse, theme, and logout actions in the web bar. The collapsed
  navigation active marker must have visible separation from its icon.
