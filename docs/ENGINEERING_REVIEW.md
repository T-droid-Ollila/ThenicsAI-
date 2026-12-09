# ThenicsAI engineering review pack — V0.1

## What engineers should review first

- **Flutter feasibility:** `flutter pub get`, `flutter analyze`, `flutter test`, `flutter run` on a physical Android device. No Dart/Flutter compiler was available in the artifact generation environment.
- **Authentication:** supabase_flutter session restore, email verification redirect, password recovery callbacks, refresh, logout, account deletion.
- **Backend security:** bearer token verification, per-user DB queries, rate limits, secret management, SQL migration process, audit logs, webhook identity transfers, error handling, privacy.
- **Commercial integration:** Google Play subscription products, localized RevenueCat offerings, subscription lifecycle, refund grace periods and true entitlement-gated features.
- **Product claims:** nothing in the current code automatically counts reps, assesses form, generates science-validated plans, or saves raw video; keep marketing copy truthful.
- **Future device ML:** battery, camera FPS, thermal throttling, front/back camera orientation, frame-skipping, pose confidence, body-only landmark filtering, privacy by design, real-user evaluation.

## What works in this starter

- API public catalog and templates.
- API gated profile and manual session endpoints using Supabase user verification.
- A basic two-user isolation automated test and explicit manual entry.
- Mobile UI navigation, demo mode, training cards, plan selection, progress UI, profile, billing/pricing, and preview-only camera.
- RevenueCat client offerings and purchase/restore integration *when external configuration is complete*.
- Dockerfile and hosting configuration guidance.

## Known limitations

1. `Base.metadata.create_all` is fine for bootstrap but not a production migration strategy.
2. In-memory demo mode is deliberately transient; it must never be used for release builds.
3. There is no data provenance schema for exercise sources or published training evidence yet.
4. Backend subscription state uses RevenueCat v1 GET; alias/transfer events and reconciliation failures need robust handling, alerting and tests.
5. No production rate limiting, security scanning, backups, monitoring, cloud secrets rotation or support workflows yet.
6. Account deletion removes basic app records and the Supabase Auth user, but third-party data retention needs a separate review, and a public off-app deletion page is required.
7. No actual screenshots from a Flutter engine were generated; the HTML preview is a design mirror, not a runtime validation.
8. Camera preview must be validated across app lifecycle changes and Android hardware, permissions and background behavior.
9. The pricing tab deliberately refuses to charge in demo mode; the live app requires offerings, billing configuration and working premium value.
10. Before publishing, confirm trademark and copyright ownership and every third-party library/model/dataset license.

## Proposed engineering milestones

| Milestone | Deliverable | Gate |
|---|---|---|
| M1 | Compile and verify Android UI | Flutter analyzer + physical phone walkthrough |
| M2 | Supabase/Render staging environment | Email/password and user isolation tests |
| M3 | Store sandbox integration | Real Play Billing tester lifecycle |
| M4 | On-device body-only pose adapter | Human-annotated accuracy + FPS validation |
| M5 | Reviewed workout prescription rules | Fitness professional review and provenance |
| M6 | Launch operational readiness | Data safety, support, deletion, accessibility, monitoring, backups |

## Licensing note

Commercial-first code: **private / all rights reserved**. Do not attach an Apache 2.0 license to proprietary recommendation and pose technologies unintentionally. Each third-party package retains its own rights. Contributors need written ownership/contribution agreements before accepting major code changes.
