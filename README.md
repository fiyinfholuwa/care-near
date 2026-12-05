# CareNear

Telemedicine + medical geolocation platform for Lagos (see `CareNear PRD Telemedicine + Medical Geolocation Platform.md`).

| Folder | What | Stack | Run |
|---|---|---|---|
| `landing/` | Marketing landing page with app download | Next.js, Tailwind, Framer Motion | `cd landing && npm install && npm run dev` |
| `mobile/` | Patient + doctor app (all MVP user stories) | Flutter / Dart | `cd mobile && flutter run` |

Both run on demo data out of the box and switch to the real API with one setting:

- Landing: set `NEXT_PUBLIC_API_BASE_URL` (waitlist posts to `/api/v1/waitlist`).
- Mobile: `flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.carenear.ng`.

See each folder's README for details.
