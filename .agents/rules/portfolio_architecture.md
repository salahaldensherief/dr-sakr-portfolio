---
trigger: always_on
---

# Dental Portfolio & Admin CMS — Project Engineering Rules

## Scope & Architecture
- **Frontend:** Flutter Web (retained as primary framework).
- **Backend:** Supabase Postgres (versioned migrations + RLS), Supabase Auth, Supabase Storage (`portfolio-private` + `portfolio-public`).
- **Hosting:** Vercel (`build/web`, SPA rewrites, pinned Flutter toolchain via `scripts/vercel_build.sh`).
- **Feature-based structure:** Keep presentation, domain models/contracts, and data repositories cleanly separated. Do not place Supabase or persistence logic inside UI widgets.
- **State management:** Single consistent approach using `flutter_bloc` (`Cubit` + single immutable `Equatable` state with `RequestStatus` enum and `copyWith`) and `go_router` singleton routing with route-level `redirect` guards.

## Content Integrity & Bilingual RTL
- Never invent degrees, specialist titles, case counts, success rates, outcomes, materials, clinic hours, or testimonials.
- Every visible string (labels, errors, tooltips, captions, empty states) must be localized in both English (`en`) and Arabic (`ar`).
- Use directional layout properties (`EdgeInsetsDirectional`, `AlignmentDirectional`, `TextAlign.start`) so Arabic RTL and English LTR both render cleanly.

## Security & Publication Model
- Anonymous public traffic may only read approved published tables (`published_cases`, `published_case_stages`, `published_case_media`) and public profile/settings.
- Draft fields, unpublished stages, internal notes, source PDF page references, inquiries, and private media must never leak to public queries or public buckets.
- Publication permissions (`permission_confirmed`, `pii_cleared`) must be enforced in backend database constraints/RPCs, not only in dashboard UI checkboxes.
- Never place `service_role` keys or privileged secrets in Flutter/browser code.
- Never silently fall back to demo/mock data when a production Supabase request fails; display an explicit error and retry action.

## UI, Accessibility & Responsive Design
- Use centralized design tokens (`AppColors`, `AppSpacing`, `AppRadii`, `AppTypography`) and shared components (`AppButton`, `AppConfirmDialog`, `ResponsiveLayout`).
- Support widths from `320px` to `2560px` with bounded `maxContentWidth` on large screens, touch targets >= 48x48dp, visible focus states, reduced-motion awareness, and non-scroll-trapping image comparison sliders.
