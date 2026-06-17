# Firestore schema

GeoReminder uses a flat, query-friendly collection layout. Reminders and locations are top-level collections scoped by a `userId` field rather than nested subcollections — this keeps composite indexing simple and reads cheap on the free tier.

## Collections

### `users/{uid}`

One document per authenticated user. The document id **is** the Firebase Auth UID.

| Field         | Type        | Notes                                  |
| ------------- | ----------- | -------------------------------------- |
| `email`       | string      | From the auth provider                 |
| `displayName` | string?     | Editable by the user                   |
| `photoUrl`    | string?     | From Google sign-in or profile update  |
| `createdAt`   | timestamp   | Account creation time                  |

### `reminders/{reminderId}`

One document per reminder. `reminderId` is a client-generated UUID v4.

| Field                 | Type        | Notes                                          |
| --------------------- | ----------- | ---------------------------------------------- |
| `userId`              | string      | Owner UID (used in every query + rule)         |
| `title`               | string      | 1–100 chars (enforced by rules)                |
| `description`         | string      | May be empty                                   |
| `category`            | string      | One of the 8 category ids                      |
| `locationName`        | string      | Display name of the place                      |
| `locationAddress`     | string?     | Full address from Nominatim                    |
| `latitude`            | number      | Decimal degrees                                |
| `longitude`           | number      | Decimal degrees                                |
| `radiusMeters`        | number      | 50–5000 (enforced by rules)                    |
| `notificationMessage` | string      | Optional custom message                        |
| `enabled`             | bool        | Geofence active                                |
| `completed`           | bool        | Task done                                      |
| `archived`            | bool        | Hidden from active lists                       |
| `createdAt`           | timestamp   |                                                |
| `updatedAt`           | timestamp   | Used for ordering                              |
| `lastTriggeredAt`     | timestamp?  | Last geofence fire                             |

### `locations/{locationId}` (optional cloud copy of saved places)

| Field        | Type      | Notes                          |
| ------------ | --------- | ------------------------------ |
| `userId`     | string    | Owner UID                      |
| `name`       | string    | Place display name             |
| `address`    | string?   | Full address                   |
| `latitude`   | number    |                                |
| `longitude`  | number    |                                |
| `savedAt`    | timestamp | For recency ordering           |

> Recent locations are primarily cached locally in Hive for offline use. The `locations` collection exists for cross-device sync if you choose to enable it.

## Relationships

```
users/{uid}  1 ──── *  reminders   (reminders.userId == uid)
users/{uid}  1 ──── *  locations   (locations.userId == uid)
```

There are no document references; the `userId` scalar is the foreign key. This avoids extra reads and keeps security rules to a single ownership check.

## Indexes

Defined in `firestore.indexes.json`:

1. `reminders`: `userId ASC, updatedAt DESC` — the default reminder list query.
2. `reminders`: `userId ASC, completed ASC, updatedAt DESC` — completed/active partitioning.
3. `reminders`: `userId ASC, category ASC, updatedAt DESC` — category-filtered lists.

Deploy with:

```bash
firebase deploy --only firestore:indexes
```

## Security rules

See `firestore.rules`. Summary:

- A user can only read/write documents where `userId == request.auth.uid`.
- `users/{uid}` is readable/writable only by that user; deletes are disabled.
- Reminder creates validate `title` length and `radiusMeters` bounds server-side, mirroring the client `Validators`.
- All access requires authentication; anonymous reads are denied.

## Cost notes (free tier)

- The app subscribes to a single ordered query per user (`watchReminders`), so a logged-in session typically holds one active listener.
- Writes happen only on explicit create/edit/toggle/delete actions.
- Local Hive cache serves reads while offline, reducing Firestore read volume.
