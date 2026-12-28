# Database

Cordeau uses SQLite on both sides, through [Drift](https://drift.simonbinder.eu).

## Server database

`<data>/cordeau.sqlite`, defined in [`server/lib/src/db/tables.dart`](../server/lib/src/db/tables.dart). Current schema version: **2**.

```mermaid
erDiagram
    users ||--o{ sessions : "signs in"
    users ||--o{ members : "takes part as"
    projects ||--o{ members : has
    projects ||--o{ invitations : has
    projects ||--o{ tasks : has
    projects ||--o{ interventions : has
    projects ||--o{ files : stores
    projects ||--o{ documents : has
    documents ||--o{ document_versions : "is revised by"
    files ||--o{ document_versions : "holds the content of"
    projects ||--o{ observations : has
    documents |o--o{ observations : "is pinned with"
    observations ||--o{ corrective_actions : "is solved by"
    projects ||--o{ journal_entries : has
    projects ||--o{ photos : has
    files ||--o{ photos : "holds the content of"
    projects ||--o{ visits : has
    projects ||--o{ meetings : has
    projects ||--o{ comments : has
    projects ||--o{ changes : logs
    users ||--o{ notifications : receives
    users ||--o{ applied_operations : sent
```

### Columns every shared record has

| Column | Purpose |
| --- | --- |
| `id` | UUID chosen by the device, so a record can be created offline |
| `project_id` | The site; deleting a site row cascades |
| `created_by`, `created_at`, `updated_at` | Authorship and UTC instants (ISO 8601 text) |
| `rev` | Number of writes on this record; the base of conflict detection |
| `seq` | Position in the site's stream of changes; the base of synchronisation |
| `deleted_at` | Set instead of removing the row, so that devices learn of the deletion |

### Tables with a special part

| Table | Part |
| --- | --- |
| `changes` | One row per write with the fields before and after. Feeds the activity history and tells which fields moved since a device last saw a record |
| `applied_operations` | Answers already given, so a repeated request is not applied twice |
| `sessions` | Hashes of the tokens only, never the tokens |
| `invitations` | Hash of the code only, with its e-mail, role and expiry |
| `files` | Name, type, size and SHA-256 of a file; the bytes are in `<data>/files` |

Integrity lives in the database as well as in the code: foreign keys, a check on task progress (0 to 100), a check that an intervention does not end before it starts, and unique constraints on participants and document versions.

### Settings of each connection

| Setting | Value | Reason |
| --- | --- | --- |
| `journal_mode` | `WAL` | Reading while somebody writes |
| `synchronous` | `FULL` | A write that was confirmed survives a power cut |
| `foreign_keys` | `ON` | Enabled at every opening |
| `busy_timeout` | 5 s | A backup and the server can share the file |

## Migrations

The server migrates when it opens the database, in a single transaction: a failure leaves the former version untouched.

| Version | Content |
| --- | --- |
| 1 | Core version: accounts, sites, participants, invitations, tasks, interventions, documents, observations, notifications, history |
| 2 | Complete version: document versions, corrective actions, journal, photos, visits, meetings, comments. Every existing document receives its version 1 |

Each version is exported to [`server/drift_schemas`](../server/drift_schemas), and `server/test/migration_test.dart` migrates a filled version 1 database and compares the result with the version 2 schema.

To change the schema:

1. Edit `tables.dart` and increase `schemaVersion`.
2. Add the step to `onUpgrade` in `database.dart`.
3. Regenerate and export:

```bash
cd server
dart run build_runner build
dart run drift_dev schema dump lib/src/db/database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/generated/
```

4. Extend `migration_test.dart`, then run it.

## Device database

One folder and one database per account, defined in [`app/lib/data/local_database.dart`](../app/lib/data/local_database.dart).

| Table | Content |
| --- | --- |
| `Records` | The person's copy of the shared records, as sent by the server, with local changes on top |
| `Outbox` | Work entered on the device and not yet accepted |
| `SiteCursors` | Last `seq` received for each site |
| `Notices` | Notifications |

Records are kept as JSON because the server already validates their shape: a new field on the server needs no device migration. Signing out deletes the database and the cached files. The database itself is not encrypted; it relies on the isolation and encryption of the phone. Tokens are kept in the Android Keystore or the iOS Keychain.

## Backups

The server makes a backup ten seconds after it starts, then every 24 hours by default:

1. `VACUUM INTO` writes a consistent copy while the server keeps working.
2. `PRAGMA integrity_check` verifies the copy before it receives its final name.
3. Stored files that are not in the backup yet are copied beside it.
4. Only the most recent copies are kept (14 by default).

```bash
cd server
dart run bin/backup.dart                                  # a backup now
dart run bin/restore.dart data/backups/<name>.sqlite      # server stopped
```

A restoration sets the current database aside with a `.replaced-…` ending; it does not erase it.

Backups are written on the same disk by default. **Copy `data/backups` to another machine regularly**: a backup on a lost disk is lost too.
