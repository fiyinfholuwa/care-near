# CareNear mobile (Flutter)

Patient and doctor app for CareNear, built from `../CareNear PRD Telemedicine + Medical Geolocation Platform.md`.
One app, role-based login (PRD §5): patients get **Home · Discover · Consults · Appointments · Profile**, doctors get **Dashboard · Schedule · Patients · Earnings · Profile**.

## Run

```bash
flutter pub get
flutter run                                   # demo data (default)
flutter run --dart-define=DEMO_ROLE=patient   # skip login as Amaka (patient)
flutter run --dart-define=DEMO_ROLE=doctor    # skip login as Dr. Bello
flutter run --dart-define=DEMO_ROLE=patient --dart-define=DEMO_ROUTE=/emergency   # open a screen directly
flutter test                                  # acceptance tests for the user stories
```

Demo login: any Nigerian number, OTP **123456**. A number ending in `0` signs up as a new user (registration + consents).

## Switching to the real backend

Everything goes through repository interfaces in `lib/data/repositories/repositories.dart`.
`lib/di/app_dependencies.dart` is the only place that chooses an implementation:

| Mode | Implementation | How |
|---|---|---|
| Demo | `lib/data/mock/mock_repositories.dart` + `mock_data.dart` | default |
| Live API | `lib/data/remote/api_repositories.dart` via `ApiClient` | `--dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.carenear.ng` |

The HTTP layer already implements the PRD §7.3 endpoint groups under `/api/v1` (`/auth`, `/facilities`, `/doctors`, `/appointments`, `/consultations`, `/medical-records`, `/payments`, `/payouts`, `/notifications`, `/locations`). Responses are read as `{ "data": … }`; errors as `{ "error": { "message", "code" } }`. Payments and prescriptions send an `Idempotency-Key` header. If your backend differs, change only the matching `Api*Repository` method: no screen code changes.

Still to plug in when the vendors are chosen:
- **Video/audio**: implement `CallService` (`lib/core/services/call_service.dart`) with the chosen WebRTC provider (Twilio / Agora / Daily / LiveKit). The UI already reacts to `CallQuality` for the video → audio → chat fallback.
- **Realtime**: chat, the waiting room and doctor requests poll every 3 s in the API repos (`_poll`). Swap to WebSockets inside those methods.
- **Maps**: OpenStreetMap tiles (no key). Change `AppConfig.mapTileUrl` for Mapbox/Google.
- **Payments**: the server owns Paystack/Flutterwave; the app only calls `/payments` and trusts the server's verified result.

## Structure

```
lib/
  main.dart                  app entry, providers
  app/                       router (go_router + role guards), shell, SessionController
  core/
    config/app_config.dart   USE_MOCK, API_BASE_URL, business rules (commission, 60 s accept, 30 s reconnect…)
    network/api_client.dart  JSON client, auth header, timeouts, ApiException
    services/                LocationService (GPS / mock), CallService (WebRTC abstraction)
    theme/ utils/ widgets/   design system, formatters, launchers (call, directions, WhatsApp)
  data/
    models/                  domain models with fromJson
    repositories/            interfaces (the contract)
    mock/                    demo data + in-memory implementations
    remote/                  HTTP implementations
    drug_safety.dart         allergy/interaction rules (DR-S2)
  di/app_dependencies.dart   mock ↔ API switch
  features/
    auth/                    splash, onboarding, phone + OTP, registration & consents
    patient/                 home, nearby (map/list), facility, report, emergency, doctors, booking,
                             triage → payment → waiting room → consult room → summary,
                             prescriptions (QR + nearest pharmacies), appointments, records, wallet, family, profile
    doctor/                  dashboard + live requests, consult workspace, prescription builder,
                             schedule & availability, patients, earnings & payouts, profile & verification
```

## User stories covered

| Story | Where |
|---|---|
| GEO-S1 nearby, walk time, open/verified, auto-expand, manual address/pin | `patient/nearby/` |
| GEO-S2 emergency: nearest facility, call, directions, share live location | `patient/emergency/` |
| GEO-S3 report wrong info with photo | `patient/nearby/report_screen.dart` |
| PT-S1 instant consult, queue + ETA, red flags before payment | `patient/consult/` |
| PT-S2 weak network: video → audio, 30 s reconnect, then chat + credit | `consult_room_screen.dart` (tap the signal bars to simulate) |
| PT-S3 prescription → 5 nearest open pharmacies, verifiable QR | `patient/prescriptions/` |
| DR-S1 accept/decline in 60 s with triage, chart with allergies | `doctor/dashboard/`, `doctor/consult/` |
| DR-S2 blocking allergy warning, signed time-stamped prescription | `doctor/consult/prescription_builder_screen.dart` |
| DR-S3 fee / commission / net per consult, payout within 72 h | `doctor/earnings/` |
| HN-001…003 registration + OTP, nearby, booking without double-booking | `auth/`, `patient/doctors/` |

The admin user stories (AD-S1…3) belong to the web-only Super Admin dashboard and are not part of this app.
