# ThenicsAI: Full-stack architecture and product rationale

## Experience principles

- **Mobile first:** generous touch targets, strong legibility, dark athletic theme, lime accent, crisp cards, clear actions.
- **Honesty:** show manual logs rather than fabricated form scores or repetition counts until the ML pipeline is validated.
- **Trust and privacy:** on-device camera preview; no video upload in MVP; future pose engine should strip face landmarks and avoid transmitting raw frames.
- **Progressive value:** exercise discovery and activity logs first; future evidence-grounded adaptive workouts and live motion intelligence.
- **Commercial separation:** proprietary recommendation, training and future pose inference code kept in private repositories; public SDKs or docs can be selectively released later.

## Runtime diagram

```mermaid
flowchart TB
  App[Flutter Android Application] -->|Supabase Auth sessions| Auth[Supabase Auth]
  App -->|HTTPS Bearer token| API[FastAPI Docker service / Render]
  API -->|Verify token using Supabase Auth| Auth
  API --> DB[(PostgreSQL / Supabase)]
  App -->|RevenueCat Flutter SDK| RC[RevenueCat + Google Play Billing]
  RC -->|signed-by-configured-secret webhook auth| API
  API -->|server API: subscription verification| RC
  Camera[Android camera: local preview] --> App
  FuturePose[Future on-device pose plugin / body-only landmarks] -.-> App
  API -->|catalog, plans, sessions, billing status| App
```

> The webhook is authenticated by a shared Authorization header, *not* cryptographic signing of request body. Restrict secret management and add webhook replay/idempotency and failure monitoring. RevenueCat's REST API is used to reconcile rather than trusting client-provided subscription flags.

## Flutter UI composition

- `main.dart`: Supabase startup, app root, auth/landing routing.
- `core/config.dart`: public build defines / demo switch.
- `core/controller.dart`: app-wide state and user actions; clear boundary for future state management such as Riverpod.
- `core/api.dart`: bearer-authenticated HTTP to FastAPI.
- `models/data.dart`: simple JSON models and explicit demo catalog.
- `core/theme.dart`, `widgets/common.dart`: design tokens and reusable UI.
- `screens/auth.dart`, `screens/recover.dart`: login, registration, email/password recovery.
- `screens/shell.dart`, `home.dart`, `explore.dart`, `plans.dart`, `coach.dart`, `progress.dart`, `pricing.dart`, `profile.dart`: the end-user experience.

## Database tables

| Table | Primary key | Data | Ownership |
|---|---|---|---|
| profiles | `user_id` | display name, goal, level, equipment | verified Supabase user |
| exercises | `id` | sample exercise metadata | public/read-only catalog |
| plans | `id` | user id, template id, status | verified Supabase user |
| workout_sessions | `id` | exercise id, manual reps, duration, date | verified Supabase user |
| subscriptions | `user_id` | active entitlement, expiration, reconciliation timestamp | reconciled only server side |
| billing_events | `event_id` | webhook deduplication | internal server process |

Supabase Auth stores user credentials independently. FastAPI, using Postgres credentials kept server-side, enforces per-user filtering; **clients do not access app tables directly**. For future direct Supabase DB access, add RLS policies first.

## API contract

| Method | Endpoint | Purpose | Auth |
|---|---|---|---|
| GET | `/health` | service health | public |
| GET | `/v1/exercises` | exercise catalog | public |
| GET | `/v1/templates` | illustrative plans | public |
| GET, PUT | `/v1/profile` | read/update own profile | Supabase bearer |
| GET, POST | `/v1/plans` | select and list own templates | Supabase bearer |
| GET, POST | `/v1/sessions` | manual activity log | Supabase bearer |
| GET | `/v1/billing/status` | current server-confirmed entitlement | Supabase bearer |
| POST | `/v1/billing/refresh` | query RevenueCat server API | Supabase bearer |
| POST | `/v1/webhooks/revenuecat` | billing reconciliation callback | webhook secret |
| DELETE | `/v1/account` | delete own app/account data | Supabase bearer |

## Future camera & pose integration boundary

```text
CameraX / Flutter camera texture
    ↓ frames (on device, no video uploads)
Kotlin MediaPipe Pose Landmarker (LIVE_STREAM, no face landmark outputs)
    ↓ normalized shoulder/elbow/wrist/hip/knee/ankle landmarks + confidence
Landmark tracking & movement state machine
    ↓ validated movement events, rep counts, camera framing cues
Flutter MethodChannel or FFI adapter
    ↓ UI overlay, local speech engine, session summary
Optional FastAPI sync: METADATA ONLY (not raw frames), opt-in
```

A *real* 33-landmark MediaPipe pose model may process faces internally even if only 12 body landmarks are retained. If strict no-face processing is needed, validate a masked-input or dedicated body-only model. The current preview code processes no faces and no pose data.

## Product subscription flow

1. A signed-in user taps a real localized product displayed from RevenueCat offerings.
2. RevenueCat wraps Google Play Billing; a real purchase completes through Google's store.
3. The app asks backend `/v1/billing/refresh`; backend fetches verified entitlements from RevenueCat server API using its secret key.
4. The webhook asynchronously triggers reconciliation and deduplication.
5. Premium backend APIs should check server-confirmed entitlement on every sensitive request (currently **no premium-only endpoints** exist).
6. Subscription cancellation and refunds are managed through Google Play; future server logic must handle all status transitions, transfers and aliases.

## Recommended next engineering increments

- Replace in-memory demo store with widget tests and stable state management.
- Add native MediaPipe Android plugin and visual overlay with performance benchmarks on real phones.
- Integrate human-verified frame/segment labels, model eval, and production pose release pipeline separately.
- Add reviewed training evidence registry and constraint-based planner. Do not prompt an LLM to invent training prescriptions.
- Add developer analytics, crash reporting, auth rate limits, Postgres migrations, threat modeling and deletion workflows.
