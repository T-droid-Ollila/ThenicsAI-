# THENICSAI — Android-First Flutter Product Starter (V0.1)

**Private commercial prototype / engineering review.** The codebase includes an Android-first Flutter client, a FastAPI backend, Supabase Auth integration, PostgreSQL persistence, RevenueCat/Google Play Billing integration points, an offline interactive UI preview, and deployment instructions.

> This is an **engineering starter**, not a store-ready app. A working Android build was **not compiled here** because the Flutter/Android toolchain is unavailable in this environment. The Python backend has passing automated smoke tests. The camera screen is intentionally **preview-only**: no video capture/upload, pose inference, repetition counting, or AI coaching is claimed. Training templates are illustrative, not medically or scientifically validated.

## Open these first

1. `preview/index.html` — open in a desktop/mobile browser to review a clickable **visual concept**; this is *not* Flutter or a production app.
2. `mobile/lib/` — the real Flutter UI and app integrations.
3. `backend/app/` — FastAPI endpoints, auth verification, database models and server-side billing.
4. `docs/ARCHITECTURE.md` — system/data flow and decisions.
5. `docs/ANDROID_AND_PLAY.md` — launch and Google Play checklist.
6. `docs/ENGINEERING_REVIEW.md` — feature readiness and known gaps.

## Features implemented in source

| Area | What is included | State |
|---|---|---|
| Login, signup, email confirmation | Supabase Flutter Auth; password recovery screen and callback | Requires Supabase config + device test |
| Account/profile | View/update fitness goal and experience | API + SQL tables |
| Exercise discovery | Search/filter catalog, detail sheet | Live API + demo fallback |
| Workout plans | Curated **illustrative templates**; user can select a template | Live API + demo fallback |
| Progress | Session counts, reps and local history chart | Data persisted via API |
| Camera | Real phone camera preview; no recording | Preview code, hardware test required |
| ML pose engine | Not included — future native plugin (body only) | NOT implemented |
| Pricing | Starter vs Pro, store-sourced localized offerings | Requires Google Play + RevenueCat |
| Billing | Purchase, restore, server-side entitlement reconciliation and webhook | Integration source, store setup required |
| Hosting | FastAPI Dockerfile; deployment walkthrough | Ready to configure, not hosted |
| Database | SQLite for backend local dev; PostgreSQL/Supabase for production | SQLAlchemy tables |
| Account deletion | In-app entry and backend account/data delete | Requires Supabase service role and external web deletion page |
| Privacy/terms | UI entry points with configurable URLs | Publish real documents before store submission |

## Run the UI first — Windows / Android

Install Flutter stable, Android Studio and Android SDK Platform 36. On Windows PowerShell:

```powershell
cd mobile
.\bootstrap_android.ps1
flutter doctor -v
flutter devices
flutter run --dart-define=DEMO_MODE=true
```

`bootstrap_android.ps1` invokes `flutter create` to generate standard Android/Gradle scaffolding and adds the camera/internet permissions and Supabase auth-link intent filter. The ZIP intentionally does not bundle generated Android SDK, Gradle cache, or secret signing keys.

An Android emulator can run the general interface. To test the camera, use a physical Android device with USB debugging enabled. In demo mode no API, credentials or payment setup is needed. Demo data are in memory only and **reset when the app restarts**.

## Backend — local

```powershell
cd backend
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements-dev.txt
Copy-Item .env.example .env
# Edit the .env file to set your credentials
uvicorn app.main:app --reload --env-file .env
# In another terminal, visit http://127.0.0.1:8000/docs
pytest -q
```

Use SQLite locally to exercise the API. Real authenticated API actions require Supabase Auth credentials, even in local backend mode. All `/v1/profile`, `/v1/plans`, `/v1/sessions` and `/v1/billing` routes require a valid access token verified against Supabase's Auth service. Public exercise and template lists are usable without login.

## Connect real login, API and billing

1. Create a Supabase project. Enable email-password Auth and email confirmation. Add `thenicsai://auth-callback` to allowed redirect URLs. Copy project URL and **client publishable/anon key**.
2. Set `DATABASE_URL` on FastAPI to your Supabase Postgres connection string, using SQLAlchemy's `postgresql+psycopg://` driver. Never ship this string in Flutter.
3. Deploy the backend to a HTTPS Docker host (Render recommended for the first deployment). Set **server-only** secrets there.
4. In Google Play Console, create a subscription entitlement. Configure matching Android app and Google Play products in RevenueCat. Create an entitlement with ID `thenics_pro` and make a current offering.
5. Set your RevenueCat **public Android SDK key** in Flutter. Set the **secret RevenueCat REST API key** and webhook token **only on the backend**. Point the webhook to `https://<backend>/v1/webhooks/revenuecat` with an exact `Authorization: Bearer <token>` header.
6. Save `mobile/config.example.json` as `mobile/config/local.json` and replace the placeholders. Launch the app:

```powershell
cd mobile
flutter run --dart-define-from-file=config/local.json
```

Android emulator: the special address `10.0.2.2` reaches a backend running on your Windows host. On a physical phone, use a reachable HTTPS backend URL or an appropriate local development tunnel. Avoid HTTP in production.

### Where user data lives

- Authentication (emails, password hashes, tokens) — **Supabase Auth**, not the `profiles` table.
- Profile preferences, selected plans, sessions, confirmed entitlements — **PostgreSQL** managed through FastAPI.
- Billing transactions, product offerings, receipts — **Google Play / RevenueCat**; the app doesn't store card data.
- Live camera frames — **on the Android device only** in this starter; not recorded or sent to the API.

## Important commercial & safety limitations

- The intended ML core uses **body landmarks only**; no face features. This starter does not run a pose model at all.
- Do not launch paid premium plans until users actually receive the advertised features. All demonstration training templates need professional validation, evidence citations and appropriate risk controls before being prescribed.
- Google Play billing integration must be tested using licensed test accounts on a Play-distributed internal test build; billing can't be fully tested from a sideloaded demo.
- `REVENUECAT_WEBHOOK_TOKEN` and entitlements must be configured; special RevenueCat transfer/alias cases need further handling and integration tests.
- Migrate `Base.metadata.create_all` to controlled schema migrations before production. Add rate limiting, monitoring, backups, proper deletion retention and a public off-app account deletion request page.
- This project is kept **proprietary**; do not publicly post the code or model weights without reviewing contributor IP assignments and third-party licenses.

See the detailed guides in `docs/` and source comments throughout the Flutter and Python code.

## Continuous integration

`.github/workflows/checks.yaml` runs Python API tests and Flutter analysis/tests on pull requests. It does not handle production signing or deployment.
