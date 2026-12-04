# Flutter design system

December 5, 2026 (Asia/Manila). Native Flutter / Material 3; no Impeccable plugin was available or used. The user's superseding request explicitly authorizes this implementation.

## Direction

An academic field guide: forest ink on a light paper surface, editorial headings, readable articles, compact resource lists and a clear campus map. Existing DNSC map/logo and all verified catalog text remain authoritative. Avoid gradients, decorative badges, floating navigation and repetitive oversized cards.

## Foundations

| Role | Value |
| --- | --- |
| Primary / dark green | `#14543B` / `#0B3828` |
| Accent / mint | `#16865C` / `#EAF4EE` |
| Background / surface | `#F6F8F6` / `#FFFFFF` |
| Main / secondary / muted text | `#17251E` / `#53675B` / `#63736A` |
| Border / error | `#DDE5DF` / `#B3261E` |
| Spacing scale | 4, 8, 12, 16, 24, 32, 48 logical pixels |
| Common / input radius | 12 / 8 logical pixels |
| Content / article / form width | 1120 / 720 / 420 logical pixels |
| Navigation rail threshold | 900 logical pixels |

`lib/theme/app_colors.dart`, `design_tokens.dart` and `app_theme.dart` own these foundations. Screen-specific arrangements still use local spacing where appropriate. Phone page gutters are 20; wider content uses 32. Navigation/content uses a stable widget subtree to preserve tab filters across breakpoint changes.

DM Sans provides interface/body text; Source Serif 4 provides headings. Bundled variable TTFs are declared in `pubspec.yaml`; weights use the `wght` axis. Fonts load as app assets, without a runtime Google Fonts dependency. Headings use 24/28/32 and display 34/40/48; body uses 12/14/16 with generous line height. System text scaling remains enabled. Both SIL OFL files are bundled and registered with Flutter's LicenseRegistry.

Official provenance: [DM Sans](https://github.com/google/fonts/tree/main/ofl/dmsans), [Source Serif 4](https://github.com/google/fonts/tree/main/ofl/sourceserif4), [Flutter font assets](https://docs.flutter.dev/cookbook/design/fonts). File fingerprints are recorded in `verification/flutter-redesign/review.json`.

## Components and behavior

`lib/widgets/campus_ui.dart` provides brand, constrained scrolling page, page/section headings, bordered surface, search field, divided resource list, state/loading feedback, fact rows, favorite action and live-region notices. `campus_map_panel.dart` shares the original image, full aspect ratio, pan/zoom, reset and expansion. Do not overlay invented coordinates or treat the printed marker as live GPS.

Buttons and icon controls target at least 48 logical pixels; primary buttons use 52. Use explicit icon tooltips, visible labels, selected navigation states and error/success text. Selected icons use forest green on mint. Text wraps; labels/filter/action groups use Wrap. Lists may shorten descriptions while detail pages retain full source text. Forms and dialogs scroll with the keyboard; articles constrain reading width. Personal notes retain full text and confirmation before deletion. Removing favorites retains the existing cascade warning.

Home uses a map/service split when space permits; campus uses a map/results split; authentication uses a brand/form split at the rail breakpoint. Articles and private records stay constrained instead of stretching. Phone navigation uses Material 3 NavigationBar; wide layouts use NavigationRail. Splash fades for one second, completes once, and removes the wait with reduced motion; session validation remains controlled by the existing gate.

## Security and accessibility limits

Mandatory Flutter authentication, session validation, stack clearing, ownership checks, service APIs and RLS are unchanged. Next.js retains its existing behavior. Current hosted email confirmation remains required; the conditional request to remove confirmation is not an applied setting.

The responsive tests and rendered review establish layout evidence, not a complete screen-reader/WCAG certification. Native TalkBack, IME, touch, predictive-back and physical-device checks remain required. Keep future changes consistent with this system and record actual checks.
