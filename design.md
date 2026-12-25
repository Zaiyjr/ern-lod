# GoGoDriving Design System

Version 4.0 · Passenger app · iOS native · Liquid Glass + Red Theme · English-first

The authoritative UI source of truth for the **GoGoDriving** passenger app. [BRAND_DIRECTION.md](BRAND_DIRECTION.md) carries the strategy; this document carries the implementation system.

## Brand foundation

**GoGoDriving** helps people move through Laos with confidence. On iOS it should feel native: calm, dependable, and immediately understandable — easy to read in bright daylight and direct when a rider is in a hurry.

The brand idea is **native confidence**: we follow iOS Human Interface Guidelines exactly, so trust comes from platform-familiar behavior. Personality comes from copy, tone, and one restrained accent — not custom chrome.

### Principles

1. **The ride is the hero.** The map, destination, ETA, and fare are more prominent than decoration.
2. **One decisive action per state.** The next useful action is always visible in the bottom thumb zone.
3. **Native, not branded chrome.** Use standard iOS components; customize behavior, not appearance.
4. **Grouped lists over repeated cards.** Structure comes from inset-grouped sections and spacing.
5. **Trust is visible.** Driver identity, live status, fare, and safety actions are clear at every important moment.

## Color

Semantic system colors with a **Vibrant iOS Red** brand accent and **Pure iOS Neutral** surfaces. Reference them through defined tokens (`AppColors` / `AppColors.of(context)`); never use raw color literals inside feature widgets. All tokens resolve automatically for light and dark mode via `ThemeMode.system`.

| Token | Light | Dark | Usage |
|---|---|---|---|
| `brand` / `accent` (`tint`) | `#FF3B30` | `#FF453A` | Primary CTA, active tab, links, progress, route polyline, destination pin |
| `accentSoft` | `#FF5247` | `#FF6961` | Hover / soft highlight variant of brand red |
| `accentTint` | `#FFF1F0` | `rgba(255,69,58,0.16)` | Subtle tinted surface for active chips/selections |
| `tint` (overlay) | `rgba(255,59,48,0.10)` | `rgba(255,69,58,0.16)` | Subtle wash / pressed tint |
| `danger` | `#C81E1E` | `#FF6961` | Cancel ride, destructive actions, errors (paired with `dangerTint` + icon) |
| `dangerTint` | `#FEF2F2` | `rgba(255,105,97,0.16)` | Soft background for destructive / error surfaces |
| `success` | `#34C759` | `#30D158` | Confirmed, driver assigned, completed, pickup/rider GPS marker |
| `warning` / `attention` | `#FF9500` | `#FF9F0A` | Matching, fare highlight, time-sensitive status |
| `base` (`groupedBackground`) | `#F2F2F7` | `#000000` | History, Account full-page canvas |
| `surface` / `sheet` (`background`) | `#FFFFFF` | `#1C1C1E` | Map-adjacent pages, sheets, grouped list cards |
| `cardSubtle` (`fillSurface`) | `#E5E5EA` | `#2C2C2E` | Secondary buttons, chips, input fills, icon tiles |
| `textPrimary` | `#000000` | `#FFFFFF` | Titles, body |
| `textSecondary` | `#6C6C70` | `#AEAEB2` | Metadata, captions |
| `textMuted` (`textTertiary`) | `#AEAEB2` | `#636366` | Placeholders, footnotes |
| `line` (`separator`) | `rgba(0,0,0,0.08)` | `rgba(255,255,255,0.12)` | Hairlines (0.5pt), inactive outlines |
| `lineStrong` | `rgba(0,0,0,0.15)` | `rgba(255,255,255,0.22)` | Stronger dividers, focused/outlined controls |

### Usage rules

- **Brand Red vs Danger:** Brand Red (`#FF3B30` / `#FF453A`) is reserved for **filled** Primary CTAs, active tabs, and positive forward actions. Destructive/error states (`danger`: `#C81E1E` / `#FF6961`) must be visually separated using a darker red (light mode) or softer red (dark mode), paired with `dangerTint` background or plain destructive text + an icon — never a filled Brand Red button.
- Green and orange carry meaning — they are never decorative.
- Status is never color alone: pair with an icon or text label.
- Dark mode is first-class (`ThemeMode.system`). Prefer `AppColors.of(context)` in new and updated widgets so both modes stay sharp.
- **Map colors (OSM):** Route polyline uses Brand Red (`#FF3B30`), pickup / rider GPS marker uses Success Green (`#34C759`), and dropoff/destination pin uses Brand Red (`#FF3B30`). Nearby driver markers use high-contrast `textPrimary` so they do not clash with the destination pin.

## Typography

SF Pro via the system (Flutter `CupertinoTheme` default text styles). No custom font. Lao localization later pairs **Noto Sans Lao** at the same weight hierarchy.

Dynamic Type is mandatory. All text uses iOS text styles so it scales; the major flows must not clip at accessibility sizes.

| Role | iOS text style | Size / weight | Usage |
|---|---|---|---|
| Large title | `largeTitle` | 34 / bold | Top of History, Account |
| Title | `title3` / `title` | 20–17 / semibold | Screen titles, section headers |
| Body | `body` | 17 / regular | List rows, descriptions, primary CTA |
| Callout | `callout` | 16 / regular | Secondary row text |
| Footnote | `footnote` | 13 / regular | Metadata, timestamps |
| Caption | `caption1` | 12 / regular | Hints, legal, tab labels |

- Tabular (monospaced digit) variants for fares, distances, and countdowns.
- Sentence case everywhere; no all-caps labels.
- Max four text roles per screen.

## Spacing and layout

Base unit: **8pt**, with 4pt for icon/text pairing. Standards: `4, 8, 12, 16, 20, 24, 32`.

| Token | Value | Usage |
|---|---|---|
| `spaceXs` | 4 | Icon ↔ text inside a row |
| `spaceSm` | 8 | Between adjacent items |
| `spaceMd` | 16 | Screen margins, grouped-list insets |
| `spaceLg` | 20 | Row internal padding |
| `spaceXl` | 24 | Section separation |
| `space2xl` | 32 | Between major content groups |

- Screen margins: 16pt. Inset-grouped cards inherit the standard inset.
- Grouped sections separated by 24pt with an informative footer where helpful.
- Minimum hit target: **44×44pt**, 8pt apart; primary CTA is 50pt tall.
- Fixed headers, tab bar, and fixed CTAs always respect safe areas and the home indicator.
- Content bottom inset when bottom navigation or a fixed CTA is visible so nothing scrolls beneath it.

## Shape, materials & iOS Glassmorphism

**GoGoDriving** uses a **Balanced iOS Liquid Glass** visual language across the entire app, implemented through shared primitives in [app_glass.dart](lib/core/theme/app_glass.dart) (`GlassTier`, `GlassSurface`, `GlassAmbientBackdrop`).

### Balanced Liquid Glass rules

- **Glass surfaces:** Use `GlassSurface` for bottom sheets, tab bar, navigation bars, cards, grouped form inputs, and floating map chips/controls.
- **Solid Primary CTAs:** Keep primary action buttons **solid Brand Red** (`#FF3B30` light / `#FF453A` dark) with subtle red-tinted elevation so the single primary action always pops clearly above glass chrome.
- **Non-map ambient depth:** Screens without a map (Auth, History, Account) render a subtle `GlassAmbientBackdrop` (soft Brand Red radial glow over `base`) so glass panels display visible depth in both Light and Dark mode.

### Glass tiers (`GlassTier`)

| Tier | Blur (`sigma`) | Light surface alpha | Dark surface alpha | Light border alpha | Dark border alpha | Usage |
|---|---:|---:|---:|---:|---:|---|
| `GlassTier.thin` | 14 | `0.55` | `0.45` | `0.45` | `0.14` | Floating map pills, status chips, map icon controls |
| `GlassTier.regular` | 22 | `0.72` | `0.62` | `0.55` | `0.16` | Cards, grouped inputs, list sections, secondary buttons |
| `GlassTier.thick` | 28 | `0.86` | `0.78` | `0.60` | `0.18` | Bottom sheets, frosted tab bar, navigation bar, modals |

### Shape tokens

| Element | Radius | Material |
|---|---:|---|
| List card / grouped section | 12–16pt | `GlassTier.regular` |
| Sheet / modal | 24–28pt | `GlassTier.thick` |
| Button | 12pt | Solid Brand Red (primary) or `GlassTier.regular` (secondary) |
| Input | 12pt | `GlassTier.regular` |
| Chip / pill | 24pt (pill) or 8pt | `GlassTier.thin` |

### Accessibility & performance guardrails

- Always verify **≥ 4.5:1 text contrast** over glass surfaces in both Light and Dark mode.
- **Never nest two `BackdropFilter` layers** directly inside each other; place inner rows/chips as plain tinted fills inside an outer `GlassSurface`.
- Always use `GlassSurface` from [app_glass.dart](lib/core/theme/app_glass.dart) instead of writing ad-hoc `BackdropFilter` code inside feature widgets.
- Honor Reduce Transparency / Reduce Motion where supported by falling back to higher-opacity surfaces and skipping ambient pulses.
- Prefer specular white glass hairlines (`width: 0.8–1.0`) over heavy black drop shadows.

## Iconography

- **Single unified icon library:** `lucide_icons_flutter` (`LucideIcons`) across 100% of the app (1.75–2px crisp geometric outline strokes). Never mix `Icons.*` (Material) and `CupertinoIcons.*` inside screens.
- **Monochrome hierarchy (Uber / Bolt anti-slop rule):**
  - Default list & control icons: `20pt` inside rows, `22pt` in bars/controls, colored directly in `textPrimary` or `textSecondary` — **never** wrap row icons in pastel colored background boxes.
  - Brand Red (`brand` / `accent`) is reserved strictly for the **Active Tab** (paired with a compact active indicator), the primary destination/search cue, and map destination pins.
  - Destructive Red (`danger`) is reserved strictly for `Sign out` and `Delete account`.
- Icon-only controls need an accessible label and a 44pt target.
- Never use emoji as navigation, account, or system icons.

## Components

### Prominent filled button (primary CTA)

- Height: 50pt; full width within screen margins; radius 12pt; `tint` background; white bold body text.
- Exactly one per state; disabled state is 30% opacity of the same style.
- Pressed: standard iOS highlight (opacity dim), never layout shift.

### Filled gray button (secondary)

- Height: 44–50pt; `fillSurface` background; `tint` text; radius 12pt.

### Destructive button

- Same metrics as secondary; `danger` text on `fillSurface`, or plain red text row inside an action sheet.

### Search field (destination)

- iOS search-field look on `background` inside the Home sheet: `fillSurface` pill, magnifier icon, placeholder "Where would you like to go?".
- Never an empty search experience: recents and saved places render below immediately.

### Bottom sheet (detents)

- Grabber handle, radius 10pt, two detents: peek (~35% height) and full.
- Ride selection and destination search live here, over the map.
- Peek must always show the primary CTA ahead of the full sheet.

### Grouped list

- Inset-grouped sections: `cardSurface` cards, radius 10pt, 0.5pt `separator` hairlines inset to text.
- Rows: 44pt (compact) to 60pt (double-line), 20pt horizontal padding.
- Section footnotes use `textTertiary` footnote style.

### List row

- Title (body) + supporting line (footnote); trailing value or chevron in `textTertiary`.
- Divider between rows instead of surrounding every row in its own card.

### Fare and status

- Fare: tabular digits, title weight, `textPrimary`; suffix `₭` (Lao kip).
- ETA during tracking: largest emphasis on screen — 34pt large title weight after the driver card.
- Status = text label + icon shape; color is supportive, never the sole signal.

### Navigation bar

- Large title collapsing on scroll; built-in Cupertino nav bar; no custom headers.
- Trailing icon buttons only (notifications, info).

### Tab bar

Exactly three destinations, frosted material background, safe-area aware:

| Tab | Purpose | Map allowed |
|---|---|---|
| Home | Start or track a ride | Yes |
| History | Review completed rides | No |
| Account | Profile and preferences | No |

- 49pt bar + safe-area inset; 44pt hit target per tab.
- Selected: `tint` icon + label; unselected: gray. Label always visible.

### Alerts and action sheets

- Destructive flows (cancel ride) use an action sheet with red destructive text and a cancel action.
- Errors use a one-provider alert: explanation + one recovery action.

### Context and swipe actions

- History rows: long-press context menu (View details, Repeat trip); trailing swipe reveals Repeat trip.

## Screen blueprints

### Home (map-first)

```
          large map + live position + route

      ┌─── sheet grabber (peek detent) ───┐
      │ [ 🔍 Where would you like to go? ]│
      │ [ Home 🏠 ] [ Work  ] [ Recent ]  │
      └──────────────────────────────────-┘

 [ Home ]        [ History ]        [ Account ]   ← frosted tab bar
```

- Map owns the screen; the destination sheet is the dominant control.
- When a ride is active, the sheet area becomes the tracking state instead.

### Ride selection (sheet over map)

1. Pickup and destination rows (editable, tap to revise).
2. Ride options as inset-grouped rows: vehicle type, capacity, arrival range, fare (tabular).
3. Full-width "Confirm ride" CTA in the sheet's thumb-zone position.

### Driver tracking (map + compact chip)

- Peak moment: ETA in large title weight on a frosted compact chip.
- Below it: driver identity (avatar, name, car, plate, rating) and Call/Message actions as one grouped list row.
- CTA: "Cancel ride" via action sheet, never an ambient red button.

### History (no map, no sheet)

```
 History (large title)
 [This month: 6 rides · ₭ 342,000]      ← capsule summary
 ─ Rounded grouped card ─
 Yesterday 18:42 · Wat Ong Teu → Airport
 Sawadee Van · Completed · ₭ 95,000      >
 ─ end card ─
```

- Inset-grouped chronological rows, newest first.
- Empty state: reassurance + "Start a ride" CTA to Home.

### Account (no map, no sheet)

```
 Account (large title)
 [avatar · May Vong · may@example.com]   → profile
 ─ Payment (Cash default) ─
 ─ Saved places · Settings · Help ─
 ─ Sign out (red row) ─
```

- Single profile row leads to editing; grouped preference rows below.

## Motion

Ship platform behavior, not choreography:

| Trigger | Behavior |
|---|---|
| Releasing a sheet | System undocking spring (Cupertino default) |
| Push / pop screens | Standard iOS push transition |
| Press feedback | 100–150ms highlight |
| Chip segment / sheet detent | ~250ms ease-in-out |
| Driver status pulse | Gentle 900ms opacity pulse, only while matching/searching |

- Motion explains a state change; it does not decorate.
- Honor Reduce Motion: jump to end states, disable pulses.
- Never animate layout width/height for routine changes; fade or transition via the system.

## Content voice

- Short, direct, reassuring: "Finding your driver", "Pickup in 3 min".
- Buttons describe the result: "Confirm ride", "Add payment method".
- Errors state cause and recovery: "We couldn't confirm your pickup. Choose a point on the map."
- English-first copy lives in string resources, ready for Lao localization.

## Accessibility checklist

- All text scales with Dynamic Type; major flows must not clip at accessibility sizes.
- 4.5:1 contrast against their surfaces; text over blur material tested in both modes.
- Every control has a visible focused/pressed state and 44pt hit area.
- Icon-only controls have labels; decorative icons hidden from assistive tech.
- Fixed CTAs and the tab bar never hide scrollable content.
- Map-only interactions (pins, moving markers) have list/table equivalents (search results, driver details card).
- Status conveyed by label + icon; color alone never differentiates.
