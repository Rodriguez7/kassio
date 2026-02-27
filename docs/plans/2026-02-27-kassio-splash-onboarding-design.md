# Kassio — Splash Screen & Onboarding Design

**Date:** 2026-02-27
**Scope:** App rename (Duka → Kassio), splash screen, 3-slide onboarding, shop setup wizard

---

## Goals

1. Rename the app from "Duka" to "Kassio" (label, AppBar titles, app class name)
2. Add an animated splash screen that acts as the smart entry-point router
3. Add a 3-slide swipeable onboarding (first-install only)
4. Add a 2-step shop setup wizard (shown once, immediately after first PIN setup)

---

## User Flow

```
App launch
    ↓
SplashScreen (2.1s animated)
    ↓
    ├── No users on device  →  OnboardingScreen  →  /register/email
    └── Users exist         →  /login (UserSelectScreen)

After first-time registration:
    /register/email  →  /register/pin-setup  →  /setup/shop  →  /pos
```

The splash reads local DB while animating. Returning users never see onboarding or setup wizard again. A `SharedPreferences` flag (`onboarding_complete`) gates both.

---

## Visual Identity (splash + onboarding only)

The dark theme is scoped to the splash and onboarding screens. All other screens retain the existing light Material 3 green theme.

| Token       | Value      | Usage                        |
|-------------|------------|------------------------------|
| `bgDeep`    | `#0D0D1A`  | Full-screen dark backgrounds |
| `bgSurface` | `#1A1A2E`  | Cards, subtle panels         |
| `gold`      | `#F5A623`  | Primary accent, CTAs, logo   |
| `textPrimary`   | `#FFFFFF`  | Headlines                    |
| `textSecondary` | `#A0A0C0`  | Body copy, subtitles         |

---

## Component 1: KassioLogoMark (CustomPaint)

A code-built logo mark — no image assets required.

**Composition:**
- A gold diamond (◆) rotated 45°, ~48×48dp
- "KASSIO" in bold wide-tracked white text below it
- Optional tagline: "Votre caisse, réinventée" in small gold italic text

Built as a reusable `KassioLogoMark` widget accepting `size` and `showTagline` parameters. Used on splash and can be reused in app settings/about pages.

---

## Component 2: SplashScreen

**Route:** `/splash` — set as `initialLocation` in GoRouter, replacing `/login`.

**Behaviour:**
1. Displays full-screen `#0D0D1A`
2. Plays animation sequence:
   - Logo mark: fade + scale `0.7 → 1.0`, 600ms ease-out
   - "KASSIO" text: slide-up + fade, 400ms, delay 150ms
   - Tagline: fade, 300ms, delay 500ms
   - Hold 800ms
3. While animating, reads local DB in parallel (`getDeviceUsers()`)
4. On animation complete → route decision:
   - `users.isEmpty && !onboarding_complete` → `/onboarding`
   - else → `/login`

**No back-navigation** from splash (uses `context.go`, not `context.push`).

---

## Component 3: OnboardingScreen

**Route:** `/onboarding`

A full-screen `PageView` with 3 slides, all on `#0D0D1A` background.

### Slide content

| # | Headline | Body | Illustration |
|---|----------|------|--------------|
| 1 | Vendez en secondes | Enregistrez chaque vente rapidement, même hors ligne. | Gold receipt + checkmark (CustomPaint) |
| 2 | Stock toujours à jour | Suivez vos produits en temps réel. Alerte automatique quand le stock est bas. | Gold shelves + pulse dot (CustomPaint) |
| 3 | Reçus et rapports | Consultez votre chiffre d'affaires du jour. Imprimez des reçus Bluetooth en un tap. | Gold bar chart rising (CustomPaint) |

### Layout per slide
```
┌─────────────────────────┐
│   [Illustration — 50%]  │  ← CustomPaint gold icon, ~200×200dp
│                         │
│   Headline              │  ← 28sp bold white
│   ──────────            │  ← 3×40dp gold bar (accent underline)
│   Body text             │  ← 16sp #A0A0C0, 2-3 lines
│                         │
│   ●○○     Suivant →    │  ← dots + CTA row
└─────────────────────────┘
```

### Navigation
- **"Ignorer"** — top-right `TextButton` in gold, navigates to `/login`; also writes `onboarding_complete = true`
- **"Suivant →"** — gold pill button, advances PageView
- **"Commencer"** — replaces "Suivant" on slide 3, navigates to `/register/email`; writes `onboarding_complete = true`
- **Page dots** — 3 dots, active = gold filled, inactive = grey outline
- Horizontal swipe supported via `PageView` physics

---

## Component 4: ShopSetupScreen

**Route:** `/setup/shop`

Shown once after the first user's PIN setup completes. Gated by same `onboarding_complete` flag (or a separate `shop_setup_complete` flag — implementation decision).

### Step 1 — Shop name
```
  Bienvenue sur Kassio 👋

  Comment s'appelle votre boutique ?

  [ Chez Mama Cécile          ]

               Suivant →
```

### Step 2 — Currency
```
  Quelle est votre devise ?

  ◉ Franc congolais (CDF)
  ○ Dollar américain (USD)

               Terminer →
```

**Progress indicator:** Linear bar at top, 50% → 100% between steps.

On "Terminer": saves shop name + currency to the existing `shops` table (updates the row created during registration), sets `shop_setup_complete = true`, navigates to `/pos`.

**Back behaviour:** Step 2 can go back to Step 1. Step 1 has no back (no escape from setup on first run).

---

## Implementation Notes

- **SharedPreferences** for `onboarding_complete` and `shop_setup_complete` flags (already in pubspec as transitive dep via `flutter_secure_storage`; if not, add it — it's tiny)
- GoRouter `initialLocation` changes from `/login` to `/splash`
- `SplashScreen` uses a single `AnimationController` with multiple `CurvedAnimation`s; no external animation packages needed
- Illustrations are pure `CustomPaint` — three simple icon compositions, each ~50 lines of canvas code
- The dark palette is **not** applied to `ThemeData` globally — each dark-screen widget declares its own `Scaffold(backgroundColor: Color(0xFF0D0D1A))` and uses hardcoded dark colors. This avoids touching the existing theme.
- `KassioLogoMark` is placed in `lib/shared/widgets/kassio_logo.dart`
- New screens go in `lib/features/onboarding/ui/`

---

## Out of Scope

- Full app dark theme (future work)
- Lottie/Rive animations (kept to Flutter-native `AnimationController`)
- App icon / launcher icon change (requires native asset pipeline)
- iOS splash (LaunchScreen.storyboard) — Android-only for now
