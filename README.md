# Cordeau

**Shared monitoring for construction sites: tasks, plans, observations and field records on one line.**

## Overview

A *cordeau* is the string line a mason stretches between two stakes so that everyone builds to the same mark. The application does the same for a site: the project owner, architect, engineering office and contractors work from one shared space, and each person sees and does what their role allows.

Cordeau is made of a Flutter mobile application with a French interface, a Dart server, and a package of business rules used by both.

## Project Objectives

- Let each participant find their tasks, documents and deadlines quickly.
- Keep decisions, versions and corrections traceable.
- Keep field entry possible where there is no network.
- Enforce every permission on the server, not only in the interface.

## Features

| Area | What it does |
| --- | --- |
| Sites and participants | Create sites, invite people with a single-use code, assign one of four roles |
| Tasks | Assignee, priority, due date, status workflow, progress and validation |
| Schedule | Two-week view of site interventions |
| Documents and plans | Upload, versions, approval stamps (visas), observations pinned on plans |
| Observations | Severity, corrective actions, closure only once every action is validated |
| Field records | Site journal, photos, visits, meeting reports |
| Collaboration | Discussions on each record, activity history, in-app notifications |
| Dashboards | Personal "today" view and site summary with progress by trade |
| Offline work | Journal, photos, observations and task status updates, with conflict handling |
| Reports | PDF site report for a chosen period |

The four roles and their rights are listed in the [permission matrix](docs/matrice-des-droits.md).

## Technologies Used

| Part | Technologies |
| --- | --- |
| Mobile app | Flutter, Dart, Riverpod, go_router, Drift, flutter_secure_storage, Phosphor icons |
| Server | Dart, Shelf, shelf_router, Drift, cryptography (Argon2id), pdf |
| Databases | SQLite on the server (WAL) and on each device |
| Tests | flutter_test, test, Drift schema verification |

## UI/UX Design

- A taut cord is the visual signature: it shows progress, marks the current tab and vibrates while loading.
- A colour wheel changes the theme across every screen, in light or dark mode.
- Status and priority colours stay fixed and always come with an icon and a label.
- Large touch targets suit site use. Animations stop when the device asks for reduced motion.

## Project Architecture

```mermaid
flowchart LR
    subgraph Device
        UI[Feature screens] --> SE[Sync engine]
        SE --> LDB[(SQLite / Drift)]
    end
    SE -- HTTPS --> API[Shelf API]
    subgraph Server
        API --> SV[Services]
        SV --> DB[(SQLite / Drift)]
        SV --> FS[Stored files]
    end
    CORE[cordeau_core: roles, workflows, validation] -.-> SE
    CORE -.-> SV
```

Every shared write follows one path on the server, which checks membership, conflicts, permissions and validity in a single transaction. See [API and synchronisation](docs/api-and-sync.md) and [Database](docs/database.md).

## Installation

Requirements: Flutter 3.27 with Dart 3.6 or later, and the Android SDK to build for Android.

From the project root:

```bash
cd packages/core && dart pub get
cd ../../server && dart pub get
cd ../app && flutter pub get
```

## Getting Started

1. Optionally fill an empty server with the demonstration site, then start the server:

```bash
cd server
dart run bin/seed.dart
dart run bin/server.dart
```

The demonstration accounts are listed in `server/lib/src/demo.dart`. They are for local trials only.

2. In a second terminal, start the app on an Android emulator:

```bash
cd app
flutter run
```

The app points to `http://10.0.2.2:8080`, the emulator's address for your machine. The server address can be changed on the sign-in screen.

3. Build an Android release:

```bash
cd app
flutter build apk --release --split-per-abi
```

Release builds are signed with the debug key until you configure your own.

4. Run the tests:

```bash
cd packages/core && dart test
cd ../../server && dart test -j1
cd ../app && flutter test
```

## Project Structure

```text
cordeau/
├── app/                 Flutter application
│   ├── lib/core/        Theme, navigation and shared widgets
│   ├── lib/data/        API client, device database, sync engine
│   ├── lib/features/    One folder per feature
│   └── test/            Offline sync, screen journeys, colour contrast
├── server/              Shelf server
│   ├── bin/             server, seed, backup, restore
│   ├── drift_schemas/   Exported schema versions
│   ├── lib/src/         Database, services, HTTP API
│   └── test/            Permissions, workflows, accounts, migration
├── packages/core/       Roles, workflows, validation, sync protocol
└── docs/                User guide and technical documents
```

| Document | Language |
| --- | --- |
| [User guide](docs/guide-utilisateur.md) | French |
| [Permission matrix](docs/matrice-des-droits.md) | French |
| [Pilot site validation plan](docs/validation-chantier-pilote.md) | French |
| [Database and migrations](docs/database.md) | English |
| [API and synchronisation](docs/api-and-sync.md) | English |

## Configuration

The server reads environment variables:

| Variable | Default | Purpose |
| --- | --- | --- |
| `CORDEAU_DATA` | `data` | Database, files and backups |
| `CORDEAU_HOST` | `127.0.0.1` | Listening address |
| `CORDEAU_PORT` | `8080` | Listening port |
| `CORDEAU_TLS_CERT`, `CORDEAU_TLS_KEY` | none | Certificate chain and private key |
| `CORDEAU_ALLOW_PLAIN_HTTP` | `false` | Allows HTTP beyond the machine, behind a TLS proxy or on a closed test network |
| `CORDEAU_TRUST_PROXY` | `false` | Trusts the client address given by a proxy |
| `CORDEAU_OPEN_REGISTRATION` | `true` | When `false`, only invited people can create an account |
| `CORDEAU_MAX_UPLOAD_MB` | `40` | Largest accepted file |
| `CORDEAU_BACKUP_HOURS` | `24` | Time between backups |
| `CORDEAU_BACKUPS_KEPT` | `14` | Database copies kept |
| `CORDEAU_ASSETS` | `assets` | Fonts of the PDF reports |

The app accepts two build options through `--dart-define`:

| Option | Purpose |
| --- | --- |
| `CORDEAU_SERVER` | Default server address |
| `CORDEAU_ALLOW_LAN_HTTP=true` | Allows HTTP on a closed test network |

## Screenshots & Preview

These images are rendered from the real screens by the project's screen tests, with demonstration data.

| Today | Site summary | Schedule |
| :---: | :---: | :---: |
| ![Today](docs/screenshots/today.png) | ![Site summary](docs/screenshots/summary.png) | ![Schedule](docs/screenshots/schedule.png) |

| Plan | Observation | Tasks, dark theme |
| :---: | :---: | :---: |
| ![Plan](docs/screenshots/plan.png) | ![Observation](docs/screenshots/observation.png) | ![Tasks in dark theme](docs/screenshots/tasks-dark.png) |

## Video Presentation

No video presentation is available yet.

## Performance & Optimization

- Devices receive only what changed since their last synchronisation.
- Screens read the local database, so records already received open without the network.
- Photos are reduced before upload, and images are decoded near their display size.
- Files are streamed to disk, and password hashing runs outside the server's main isolate.

No load test has been carried out, so no performance figure is claimed.

## Responsive Design

Layouts adapt to phones and tablets, with content kept at a comfortable reading width. Screen tests also draw the main views on a tablet and with text at 200%.

## Security

- Permissions, workflows and validation are enforced on the server.
- Passwords use Argon2id; session tokens are stored on the server only as hashes and rotate.
- The server refuses to listen beyond the machine without TLS unless explicitly allowed.
- Files are checked by size, extension and content, and served only to authorised participants.
- Backups are automatic and verified. Copy them to another machine.
- Signing out erases the local copy of the sites.

Databases and files are not encrypted at rest by Cordeau, and no independent security audit has been carried out.

## Future Improvements

- Push notifications when the app is closed
- Password reset and two-factor authentication
- Encryption of the device database
- Verification on iOS devices: the project is configured, but has not been built there
- A pilot on a real site, following the validation plan

## Author
Dhia Eddine Saied - Full Stack Developer and UI/UX Designer

* GitHub: [@dhiasaied](https://github.com/dhiasaied)
* LinkedIn: [saied-dhia](https://www.linkedin.com/in/saied-dhia)
* TikTok: [@devdhia](https://www.tiktok.com/@devdhia)

## License
© Dhia Eddine Saied — All Rights Reserved.
