# Encore – Entertainment and Lifestyle Journal

**Module:** CI6330 Mobile Application Development  
**Student:** Ahamed Akmal  
**Student ID:** E184984 / K2635774  
**Domain:** 4 – Entertainment and Lifestyle  

## Overview

Encore is a personal entertainment and lifestyle journal built with Flutter. It allows users to record, organise, track, rate, and review their entertainment experiences including movies, series, music, concerts, games, books, podcasts, hobbies, and social activities.

The application implements a robust **offline-first architecture**: all data is stored locally in SQLite, CRUD operations work without an internet connection, and changes are synchronised automatically with the Node.js backend when connectivity is restored. Synchronisation uses a persistent operation queue with retry/backoff, duplicate prevention, and a server-wins conflict-resolution strategy.

## Features

- **Authentication** – Registration, login, logout with JWT bearer tokens stored in secure storage; session restored on app start (works offline).
- **Categories** – Create, view, edit, delete personal categories (soft delete protects linked experiences).
- **Experiences** – Full CRUD with search, category/status filtering, sorting, favourites, and planned dates.
- **Session Logging** – Log time spent per experience with duration, mood rating (1–5), notes, and timeline view.
- **Reviews & Ratings** – One review per user per experience, rating constrained to 1–5, upsert semantics.
- **Dashboard** – Live statistics (total, completed, planned, average rating), recent sessions, and synchronisation status with retry actions.
- **Offline-First CRUD** – All entities readable/writable offline; changes persisted locally and queued.
- **Synchronisation** – Persistent sync queue, exponential backoff retries, conflict log (server-wins), connectivity-aware auto-sync, and a live sync status banner.
- **Validation & Error Handling** – Frontend form validators plus backend request validation; user-friendly, non-sensitive error messages.
- **Theming** – Consistent dark-charcoal/green visual identity with light and dark mode support.

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| Framework | Flutter 3.50.3 / Dart 3.14.3 |
| State Management | Riverpod (NotifierProvider) |
| Navigation | GoRouter (declarative, auth-guarded) |
| HTTP Client | Dio |
| Local Database | SQLite via sqflite |
| Secure Storage | flutter_secure_storage |
| Connectivity | connectivity_plus |
| Backend | Node.js + Express |
| Server Database | SQLite via better-sqlite3 |
| Auth | JWT bearer tokens, hashed passwords |
| Architecture | Feature-first Clean Architecture (data / domain / presentation) |

## Project Structure

```text
encore/
├── lib/                            # Flutter application
│   ├── core/
│   │   ├── connectivity/           # Connectivity providers (online/offline)
│   │   ├── database/               # Local SQLite schema & helper (sqflite)
│   │   ├── network/                # Centralised Dio error mapping
│   │   ├── sync/                   # SyncManager, sync queue, API client, status providers
│   │   ├── theme/                  # Colours, typography, light/dark themes
│   │   └── widgets/                # Reusable UI components
│   ├── features/
│   │   ├── authentication/         # data / domain / presentation
│   │   ├── categories/
│   │   ├── dashboard/
│   │   ├── experiences/
│   │   ├── reviews/
│   │   └── sessions/
│   ├── routing/                    # GoRouter configuration + app shell (sync banner)
│   └── main.dart                   # Entry point
├── backend/
│   ├── server.js                   # Express bootstrap
│   ├── src/
│   │   ├── config/                 # Environment configuration
│   │   ├── controllers/            # Request handlers
│   │   ├── validators/             # Inline request validation
│   │   ├── middleware/             # JWT authentication middleware
│   │   ├── repositories/           # SQLite data access (better-sqlite3)
│   │   ├── services/               # Business logic + sync pull/push service
│   │   ├── routes/                 # Express routers
│   │   └── database/               # Connection & schema initialisation
│   └── data/encore.db              # Server SQLite database (generated at runtime)
└── pubspec.yaml
```

## Getting Started

### Prerequisites
- Flutter SDK 3.50+ and Dart 3.14+
- Node.js 18+ and npm
- Android device or emulator (API 21+)

### 1. Run the Backend

```bash
cd backend
npm install
npm run dev        # starts on http://localhost:3000
```

The server creates and seeds its SQLite database automatically on first run (`backend/data/encore.db`).

### 2. Configure the API Base URL (Important)

The Flutter client connects to the backend via a base URL. Because `localhost` on a phone refers to the phone itself, physical devices must use the **development machine's LAN IP**:

1. Find your computer's IPv4 address:
   - Windows: `ipconfig`
   - macOS / Linux: `ifconfig`
2. Update the `_baseUrl` constant (default `http://10.219.11.217:3000/api/v1`) in:
   - `lib/features/authentication/data/services/auth_api_service.dart`
   - `lib/features/categories/data/services/category_api_service.dart`
   - `lib/features/experiences/data/services/experience_api_service.dart`
   - `lib/features/sessions/data/services/session_api_service.dart`
   - `lib/features/reviews/data/services/review_api_service.dart`
3. Target-specific notes:
   - **Android emulator:** use `http://10.0.2.2:3000/api/v1`
   - **Physical device:** use your LAN IP and keep the phone on the **same Wi-Fi network** as the computer.

### 3. Run the Flutter App

```bash
flutter pub get
flutter run
```

### 4. Release Build (Android)

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

> **Note:** While the backend serves plain HTTP, the release manifest requires
> `android:usesCleartextTraffic="true"` (already configured in
> `android/app/src/main/AndroidManifest.xml`). This flag should be removed once the
> backend is deployed behind HTTPS.

## REST API Overview

All endpoints are prefixed with `/api/v1`. Authenticated endpoints require `Authorization: Bearer <token>`.

| Method | Endpoint | Purpose |
| :--- | :--- | :--- |
| POST | `/auth/register` | Create account |
| POST | `/auth/login` | Login, returns JWT + user |
| GET | `/auth/me` | Current authenticated user |
| GET / POST | `/categories` | List / create categories |
| GET / PUT / DELETE | `/categories/:id` | Read / update / soft-delete category |
| GET / POST | `/experiences` | List (search, filter, sort) / create |
| GET / PUT / DELETE | `/experiences/:id` | Read / update / soft-delete experience |
| GET / POST | `/sessions` | List / create session logs |
| GET / PUT / DELETE | `/sessions/:id` | Read / update / soft-delete session |
| GET | `/experiences/:id/sessions` | Session timeline for an experience |
| GET / PUT / DELETE | `/experiences/:id/review` | Read / upsert / delete my review |
| GET | `/reviews` | List my reviews |
| GET | `/dashboard/summary` | Aggregated statistics |
| GET | `/sync/pull?since=<timestamp>` | Server changes since timestamp |
| POST | `/sync/push` | Apply batched local operations |
| GET | `/health` | Service & database health check |

## Offline-First & Synchronisation Architecture

1. **Local write:** Every create/update/delete is applied to local SQLite immediately and enqueued in the persistent `sync_queue` table.
2. **Connectivity detection:** `connectivity_plus` drives the sync banner (offline / pending / syncing / conflict / failed).
3. **Sync cycle:** On connectivity (or manual trigger), the client **pulls** server changes since `last_pull_at`, then **pushes** queued operations in dependency order (category → experience → session → review).
4. **Retries:** Failed network operations use exponential backoff (`next_attempt_at`); permanent failures are retained for manual retry from the Dashboard.
5. **Conflicts:** When server and local versions diverge, **server-wins** applies and the divergence is recorded in `conflict_log` for transparency.
6. **Duplicates:** Idempotent upserts by stable client-generated UUIDs prevent duplicate records across repeated syncs.
7. **Durability:** Queue, metadata, and conflict logs survive app restarts; user data is never lost on logout or sync failure.

## Testing & Quality

- `flutter analyze` completes with **no errors** (style infos only).
- Backend starts cleanly and all endpoints verified manually (Thunder Client / device).
- End-to-end manual test matrix executed covering: authentication, CRUD for all entities, frontend + backend validation, offline usage, queue persistence, successful sync, failed sync + retry, conflict handling, and duplicate prevention. Full results are documented in the coursework report.
