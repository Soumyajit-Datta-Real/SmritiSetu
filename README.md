<<<<<<< HEAD
# Smriti Setu

Offline-first patient care and cognitive assessment for Android, iOS, Windows, macOS, and web.

Connectivity is an enhancement, not a requirement. Games, medication logging, messages, and SOS work locally. Synchronization uses delta batches when a network is available.

## Architecture

```
Flutter (UI, Riverpod, SQLite)
        ↓
Sync engine (queue + revision)
        ↓
Express API (JWT, RBAC)
        ↓
SQLite (cloud source of truth)
```

See `docs/ARCHITECTURE.md`.

## Run the API

```bash
cd server
npm install
npm start
```

API: `http://localhost:3000`

- `POST /api/auth/register` — doctor account
- `POST /api/auth/login` — doctor login
- `POST /api/auth/pair` — patient pairing code
- `POST /api/sync/push` — delta upload + download
- Remaining routes under `/api/patients`, `/api/games`, `/api/medications`, `/api/messages`, `/api/emergencies`, `/api/dashboard`

Authorization is enforced on the server. A doctor can only access their own patients.

## Run the app

```bash
cd app
flutter pub get
flutter gen-l10n
flutter run
```

Point the client at your API:

```bash
flutter run --dart-define=API_URL=http://YOUR_HOST:3000/api
```

On a physical device, `localhost` is the phone itself. Use your computer’s LAN IP.

## Roles

**Doctor / caretaker:** email or phone + password. Manage patients, assign games, medication schedules, messages, reports, emergencies.

**Patient:** one-time pairing code. Session is stored securely and restored on later launches.

## Offline behavior

Without internet the patient can open the app, view cached schedules, play games, log medication, queue messages, and create SOS events. Failed sync never discards local records.

## Games

Memory, attention, reaction, pattern, visual/spatial, language, and executive-function activities. Each attempt stores structured scores locally. Results are not diagnoses.

## Languages

English, Hindi, and Bengali via ARB localization (`app/lib/l10n`).
=======
# SmritiSetu
>>>>>>> 3bce2eb166876b626e255f506c413072e7857718
