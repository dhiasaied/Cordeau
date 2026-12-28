# API and synchronisation

All paths start with `/v1`. Requests and answers are JSON unless stated otherwise. Except for `health` and `auth`, every request carries `Authorization: Bearer <access token>`.

## Endpoints

| Method and path | Purpose |
| --- | --- |
| `GET /health` | Tells that the server answers |
| `POST /auth/register`, `/auth/login` | Opens a session |
| `POST /auth/refresh` | Exchanges the refresh token for a new pair |
| `POST /auth/logout` | Ends the session |
| `PATCH /me`, `POST /me/password` | Profile and password |
| `POST /projects` | Opens a site |
| `GET`, `POST /projects/{id}/invitations` | Lists or creates invitations |
| `DELETE /projects/{id}/invitations/{invitation}` | Withdraws an invitation |
| `POST /invitations/accept` | Joins a site with a code |
| `POST /operations` | Writes shared records, up to 100 operations at a time |
| `POST /sync` | Returns what changed since the given cursors |
| `POST /projects/{id}/files/{file}` | Receives the bytes of a file; its name is in `X-File-Name` |
| `GET /files/{file}` | Sends a file to those who may see it |
| `GET /projects/{id}/history` | Activity history, by page |
| `GET /projects/{id}/report.pdf` | PDF report, with `from` and `to` |
| `POST /notifications/read` | Marks notifications as read |

An error has the form `{"error": {"code", "message", "fields"}}`. Messages are in French and ready to be shown.

## Writing

Every write is an operation, whether it is sent at once or after a day offline:

```json
{
  "id": "5c0e…",
  "kind": "update",
  "type": "task",
  "entityId": "81f2…",
  "projectId": "b7a4…",
  "baseRev": 3,
  "data": { "status": "enCours" }
}
```

`MutationService` settles each one in a single transaction:

1. **Already seen?** The first answer is returned again.
2. **Participant?** Somebody who is not on the site learns nothing about it.
3. **Conflict?** See below.
4. **Allowed?** The permission matrix and the workflow decide.
5. **Valid?** Fields, lengths, choices, dates, and records it points at.
6. **Consequences.** History, notifications, status of the observation of an action, version of a document.

| Outcome | Meaning |
| --- | --- |
| `applied` | Written |
| `merged` | Written beside somebody else's change to other fields |
| `conflict` | Not written: the same field was changed in the meantime |
| `rejected` | Not written: refused, with a reason |

## Synchronising

```mermaid
sequenceDiagram
    participant P as Person
    participant D as Device (Drift)
    participant S as Server (Drift)
    P->>D: enters a journal page, offline
    D->>D: Records + Outbox, in one transaction
    Note over D: the network returns
    D->>S: files of waiting photos
    D->>S: POST /operations
    S-->>D: applied, merged, conflict or rejected
    D->>S: POST /sync with the cursor of each site
    S-->>D: records with a higher seq, sites left, notifications
```

A round starts after each entry, when the network returns, when the app comes back to the front, and every 45 seconds while it is open. Nothing runs while the app is closed.

- **A cut in the middle is harmless.** Operations and files keep the identifier the device gave them, so repeating them changes nothing.
- **Losing access is applied.** When somebody leaves a site or its contracts become invisible to them, the device erases its copy.

### What works offline

Creating or correcting a journal page, a photo or an observation, and updating the status, progress or blocking reason of a task. The list is `worksOffline` in `packages/core/lib/src/sync.dart`. Other writes need the server and fail with a clear message.

### Conflicts

The server compares the revision the author was looking at with the current one, field by field, using the `changes` table.

| Situation | Result |
| --- | --- |
| Different fields changed | Both are kept |
| Same field, same value | Nothing to settle |
| Same field, different values | Conflict: nothing is overwritten, the person chooses |

Clocks play no part: a phone with a wrong date cannot win a conflict.

## Security

| Subject | Measure |
| --- | --- |
| Passwords | Argon2id (19 MiB, 2 passes), 10 characters at least, computed off the main isolate |
| Sessions | Random access token (30 minutes) and rotating refresh token (45 days); only hashes are stored. Presenting a used refresh token again ends the session |
| Brute force | Attempts limited per address and account over 15 minutes, in memory |
| Transport | The server refuses to listen beyond the machine without TLS unless explicitly told; the app accepts only `https://`, except on the same machine |
| Files | Extension and content checked, size limited, stored under generated identifiers, served as attachments to those who may see the record |
| Logs | Path and error only, never bodies or headers |

Not covered yet: password reset, two-factor authentication, encryption of the databases and files at rest, and an independent security audit.
