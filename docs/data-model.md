# Food Rescue: Firestore data model

Status: **built**. The app, `firestore.rules` and the rules tests follow this design. "Step N" notes say
when something was added or changed. For a shorter explanation, read [HOW-IT-WORKS.md](HOW-IT-WORKS.md).
Source: the website's `prisma/schema.prisma` and its business rules (`src/lib/*.ts`).

## 1. Big decisions

| Topic | Decision | Why |
|---|---|---|
| IDs | User docs use the Firebase Auth `uid`. Other docs use Firestore auto IDs. | No counters to manage. The uid links Auth and Firestore. |
| Passwords, email codes, rate limits | Handled by **Firebase Auth**, so `passwordHash`, `EmailCode` and `RateLimitHit` disappear. | Auth already does sign-up, email verification and password reset. |
| Email verification | Firebase's built-in verification link replaces the website's 6-digit code. Rules check `request.auth.token.email_verified`. | It's built in and free. Same rule as the website: unverified users can log in but can't donate, reserve or rate. |
| Admins | A custom claim `admin: true` on the Auth account (set by a small admin script, or in the Emulator UI). | The rules can trust it. Users can't edit their own claims. |
| Deleting | Almost nothing is deleted. Statuses are used instead (`suspended`, `removed`, `cancelled`). Two exceptions: a donor may delete their own donation unless it is reserved (website rule, Step 5), and a recipient may delete their notifications. | Same as the website (it uses `onDelete: Restrict`). We keep history and avoid broken references. |
| Server code | **No Cloud Functions for now.** The app writes related documents together in one transaction or batch, and the security rules check every write. | Cloud Functions need the paid Blaze plan. This way we stay on the free Spark plan. See section 9 for what waits for Functions. |
| Times | Firestore `Timestamp`. `createdAt` is set with `FieldValue.serverTimestamp()`. | The phone's clock can be wrong. |
| Private data | Data that only some people may see goes in **its own document** (rules can't hide single fields). | Firestore rules allow or deny whole documents. |

Field types below are Firestore types: `string`, `number` (int or double), `bool`, `timestamp`, `geopoint`, `map`, `null`.
`?` means the field is optional (it can be missing or `null`).

---

## 2. `users/{uid}`: public profile

Anyone signed in can read it. It has **no email, phone or address**.

| Field | Type | Notes |
|---|---|---|
| `name` | string | 2–100 chars. |
| `role` | string | `donor` \| `receiver` \| `admin`. Chosen at sign-up and can't be changed later (same as the website). `admin` only together with the custom claim. |
| `status` | string | `active` \| `suspended`. Only admins can change it. |
| `ratingTotal` | number (int) | Sum of all stars received. |
| `ratingCount` | number (int) | Number of reviews received. Average = `ratingTotal / ratingCount`, worked out in the app. |
| `lastReviewId` | string? | Id of the review that last changed the rating. The rules use it to check the change (section 11.2). |
| `createdAt` | timestamp | |

**Why `ratingTotal`/`ratingCount` and not `ratingAverage`?** When a review is added, the rules can check that both numbers go up by exactly the new review. An average can't be checked that way.

### `users/{uid}/private/profile`: private data (one document, id `profile`)

Only the owner can write it; the owner and admins can read it. *(Step 7: after sign-up, changes need an active account. Admins find an account by exact email with a collection-group query on `private`, `email ==`.)*

| Field | Type | Notes |
|---|---|---|
| `email` | string | Copy of the Auth email, so admins can search by email. |
| `phone` | string? | ≤ 30 chars. Shared with the other person only through a confirmed reservation (see `contacts` below). |
| `address` | string? | ≤ 300 chars. |
| `location` | geopoint? | Default point for "food near you". |
| `geohash` | string? | Geohash of `location` (for later, see section 7). |
| `updatedAt` | timestamp | |

---

## 3. `donations/{donationId}`

| Field | Type | Notes |
|---|---|---|
| `donorId` | string | uid of the donor. |
| `donorName` | string | **Denormalized** from `users/{donorId}.name`. |
| `foodType` | string | `cooked_meals`, `bakery`, `fruits_vegetables`, `dairy`, `meat_poultry`, `canned_goods`, `dry_goods`, `beverages`, `other`. Stored in English, shown translated. |
| `description` | string | 3–1000 chars. |
| `quantity` | number | > 0 and ≤ 100000. |
| `unit` | string | `meals`, `portions`, `kg`, `pieces`, `boxes`, `bags`, `liters`. |
| `imagePublicId` | string? | The photo's id at Cloudinary (`public_id`). Always together with `imageUrl`. |
| `imageUrl` | string? | The photo's link (`secure_url`). The rules accept only `https://res.cloudinary.com/hfjoihyp/image/upload/v…/{imagePublicId}.(jpg\|jpeg\|png\|webp)`. |
| `expiryTime` | timestamp | Must be in the future when the donation is created. |
| `pickupStart` | timestamp | Must be before `pickupEnd`. |
| `pickupEnd` | timestamp | Must be ≤ `expiryTime`. |
| `address` | string | 3–300 chars. |
| `location` | geopoint | |
| `geohash` | string | Saved now so we can switch to geo queries later without changing the data. |
| `notes` | string? | ≤ 500 chars. |
| `status` | string | `available` \| `reserved` \| `completed` \| `expired` \| `removed` (admin only). |
| `activeReservationId` | string? | The pending or confirmed reservation. `null` when `available`. |
| `createdAt`, `updatedAt` | timestamp | |

**Denormalized: `donorName`.** Every donation card shows the donor's name. Without this copy, every card would need a second read of the donor's profile. Names rarely change, so if one does we just accept older donations showing the old name.

**`activeReservationId`.** Reserving is a transaction: read the donation, check it is `available`, not expired and has no active reservation, then set `status = reserved` and `activeReservationId` while creating the reservation. Two receivers can never get the same food.

**The photo (Steps 5 and 9).** Only JPG, PNG and WEBP are taken. Before upload, the phone shrinks it to at most 1600 px, turns it upright and removes all metadata (EXIF with the GPS location, camera, date), then saves it as JPEG, at most 5 MB (same limits as the website's `lib/uploads.ts`). Order of writes, so a failure never leaves a donation pointing at a missing file:
- *add:* upload the photo → create the document;
- *replace / remove:* upload the new photo → update the document;
- *delete:* delete the document.

The app never deletes a photo (that needs the Cloudinary secret). Photos left over by these steps are removed by `scripts/admin/cleanup-cloudinary.mjs` (section 13).

**Expiry without a server.** The website has a job that marks old donations `expired`. We don't have one, so the app treats `status == available && expiryTime <= now` as expired. Queries always add `expiryTime > now`. (The rules also let the donor write `expired` then, but the app doesn't need it.)

---

## 4. `reservations/{reservationId}`

| Field | Type | Notes |
|---|---|---|
| `donationId` | string | |
| `donorId` | string | **Denormalized** from the donation. The rules and the donor's list need it. |
| `receiverId` | string | |
| `donorName` | string | **Denormalized.** |
| `receiverName` | string | **Denormalized.** |
| `donation` | map | **Snapshot** of the donation when it was reserved: exactly `foodType`, `description`, `quantity`, `unit`, `imageUrl` (`null` if no photo), `address`, `location`, `pickupStart`, `pickupEnd`, `expiryTime`. *(Step 6: `expiryTime` added, so a cancel can tell whether the food goes back to `available` or `expired`.)* |
| `status` | string | `pending` → `confirmed` → `completed`, or `cancelled` (from pending or confirmed). |
| `cancelledBy` | string? | `donor` \| `receiver` \| `admin`. |
| `reservedAt` | timestamp | |
| `confirmedAt`, `completedAt`, `cancelledAt` | timestamp? | |
| `reviewed` | bool | `true` once the receiver has rated it. Hides the "Rate donor" button without reading `reviews`. |

*(Step 6)* The reservation is created with **all 13 fields present**: `cancelledBy`, `confirmedAt`, `completedAt` and `cancelledAt` start as `null`. The rules then only ever *change* fields, which keeps every transition check a simple `onlyChanges([...])`.

**Why the `donation` snapshot?** The "My reservations" list shows what, where and when for every item. The snapshot saves one read per row. It is also the correct history: it shows what was agreed, even if the donor edits the donation later. Donations can't be edited while reserved anyway (website rule).

**Who does what** (each step is one transaction or batch, and the rules check it):
- *Reserve* (receiver): create the reservation as `pending`, set the donation to `reserved`, and add a notification for the donor.
- *Confirm* (donor): reservation → `confirmed`, write the donor's contact card, and notify the receiver.
- *Complete* (donor): reservation and donation → `completed`, and notify the receiver.
- *Cancel* (either side): reservation → `cancelled`, donation back to `available` (if not expired), clear `activeReservationId`, and notify the other side.

### `reservations/{reservationId}/contacts/{uid}`: phone sharing

| Field | Type | Notes |
|---|---|---|
| `name` | string | |
| `phone` | string? | Must equal the writer's own `private/profile.phone` (or `null` if they have none). The rules check this, so nobody can show a fake number. |

Each side writes **their own** card: the receiver when reserving, the donor when confirming. The other side can read it only while the reservation is `confirmed` or `completed`. This matches the website's rule: phone numbers are shared only once the donor has confirmed. Keeping phones out of the reservation document is what makes this possible.

---

## 5. `reviews/{reservationId}`

The document id **is the reservation id**. This makes "one review per reservation" automatic: a second review would hit the same id, and the rules refuse it.

| Field | Type | Notes |
|---|---|---|
| `reservationId` | string | Same as the doc id (kept as a field for queries). |
| `donationId` | string | |
| `reviewerId` | string | The receiver. |
| `reviewerName` | string | **Denormalized.** Shown on the donor's public profile. |
| `revieweeId` | string | The donor. |
| `donationDescription` | string | **Denormalized.** The "for {what}" text on the profile. |
| `rating` | number (int) | 1–5. |
| `comment` | string? | ≤ 300 chars. |
| `createdAt` | timestamp | |

**Writing a review is one batch.** It creates the review, adds `rating` to the donor's `ratingTotal` and 1 to `ratingCount`, sets `reservations/{id}.reviewed = true`, and notifies the donor. The rules check that the reservation is `completed`, the writer is its receiver, and the donor's numbers go up by exactly this review.

---

## 6. `notifications/{notificationId}`

The document id is **`{reservationId}_{type}`** (e.g. `abc123_reservation_confirmed`), so each event can create only one notification (section 11.3). The admin notice to a donor uses `{donationId}_donation_removed`.

| Field | Type | Notes |
|---|---|---|
| `userId` | string | Who receives it. |
| `fromUserId` | string? | Who caused it. The rules check that this person is part of the related reservation. `null` for admin messages. |
| `type` | string | Same as the website: `reservation_created`, `reservation_confirmed`, `reservation_completed`, `reservation_cancelled`, `review_received`, `donation_removed`, `reservation_removed`, `donation_nearby` (later, see section 9). |
| `params` | map | Values for the message. *(Step 6)* Reservation notifications use `{name, foodType, quantity, unit}`, like the website (not one ready-made `what` string), so each language builds "6 bags of bakery & bread" in its own grammar. `review_received` adds `rating`. **The text is built on the phone** from the ARB files, so each person reads it in their own language (same idea as the website's `params`). |
| `reservationId` | string? | What to open when tapped. |
| `donationId` | string? | |
| `isRead` | bool | |
| `createdAt` | timestamp | |

The recipient can read it, mark it as read and delete it. Other people can only *create* notifications, and only in the cases above.

---

## 7. Distance search: recommendation

**Use a client-side filter.** Query the available donations, then work out distances on the phone:

```
donations
  where status == "available"
  where expiryTime > now
  orderBy expiryTime            (soonest to expire first)
  limit 300
→ on the phone: distance from the user (haversine, same as the website's lib/geo.ts),
  keep those within the chosen km, sort nearest first.
```

Why this suits a beginner team:
- **It's simple:** one normal query plus a few lines of Dart. No extra package and no index tricks.
- **It's correct:** geohash range queries return results in "boxes", so you still have to filter by real distance on the phone. That step is needed either way.
- **The numbers fit:** we work in one city (Cairo). Live donations are in the tens or hundreds. Each screen load costs about one read per available donation, which is well inside the free 50,000 reads/day.

**Upgrade path:** every donation already saves `geohash`. If we grow to thousands of live donations, we can switch to geohash queries (package `geoflutterfire_plus`) without changing any data.

---

## 8. Indexes

Single-field indexes are automatic. The **composite** indexes are in `firestore.indexes.json`:

| # | Collection | Fields | Used by |
|---|---|---|---|
| 1 | donations | `status` ↑, `expiryTime` ↑ | Browse / near you |
| 2 | donations | `status` ↑, `foodType` ↑, `expiryTime` ↑ | Not needed for now: Browse filters the food type on the phone (Step 5). Add it if we move that filter into the query. |
| 3 | donations | `donorId` ↑, `createdAt` ↓ | Donor's "My donations" |
| 4 | reservations | `receiverId` ↑, `reservedAt` ↓ | Receiver's Reservations tab. *(Step 6: no `status` in the index. One query loads the newest 200, and the phone splits them into Active and Past.)* |
| 5 | reservations | `donorId` ↑, `reservedAt` ↓ | Donor's Reservations tab (same idea) |
| 6 | reviews | `revieweeId` ↑, `createdAt` ↓ | Reviews on a profile |
| 7 | notifications | `userId` ↑, `createdAt` ↓ | Notification list |
| 9 | donations | `donorId` ↑, `status` ↑, `expiryTime` ↑ | *(Step 7)* "Available now" on a donor's public profile |
| 10 | `private` (collection group) | `email` ↑, single field | *(Step 7)* Admin search by email (a field override in `firestore.indexes.json`) |
| 8 | notifications | — | *(Step 6: not needed.)* The badge is a live query `userId == me && isRead == false` with no `orderBy`, which the automatic single-field indexes already serve. |

The impact and stats numbers use Firestore **count queries** (`count()`). One count query costs about 1 read for every 1000 documents counted.

---

## 9. What waits for Cloud Functions (needs the Blaze plan)

| Feature | Without Functions (now) | With Functions (later) |
|---|---|---|
| `donation_nearby` alerts ("new food near you") | The app shows a "Food near you" list sorted by distance. | A function sends a push notification to receivers within 10 km. |
| Push notifications (FCM) | In-app notification list only. | A function sends a push for every new notification. |
| Marking donations `expired` | The app treats old `available` donations as expired. | A scheduled function updates them. |
| Admin actions on many documents | The admin's app does them in a batch (rules check the admin claim). | A function does them on the server. |

The emulators can also run Functions on this PC for free. Only the real deployment needs Blaze.

---

## 10. From Prisma to Firestore at a glance

| Prisma | Firestore |
|---|---|
| `User` | `users/{uid}` (public) + `users/{uid}/private/profile` |
| `User.passwordHash`, `sessionVersion`, `emailVerifiedAt` | Firebase Auth (password, session tokens, `emailVerified`) |
| `User.ratingAverage` | `ratingTotal` + `ratingCount` |
| `Donation` | `donations/{id}` + `donorName`, `geohash`, `activeReservationId` |
| `Donation.lat/lng` | `location` (geopoint) + `geohash` |
| `Donation.imageFile` | `imagePublicId` + `imageUrl` (Cloudinary) |
| `Reservation` | `reservations/{id}` + names, `donation` snapshot, `reviewed`, `contacts` subcollection |
| `Review` (unique reservationId+reviewerId) | `reviews/{reservationId}` |
| `Notification` (`message`, `params` JSON) | `notifications/{id}` (`params` map, text built on the phone) |
| `EmailCode`, `RateLimitHit` | Not needed (Firebase Auth; App Check later) |
| `onDelete: Restrict/Cascade` | Statuses instead of deletes; a donor may delete their own unreserved donation (its photo is cleaned up later) |

---

## 11. Security design (enforced in `firestore.rules`)

**Rule of thumb: the app only asks, and the rules decide.** Every check below lives in `firestore.rules`. A modified app, or a direct REST call with a stolen token, gets exactly the same answer as our app. The app repeats some checks only to show friendly error messages.

The code below is a **simplified version**, to explain the idea. The real and complete rules are in `firestore.rules`. Each feature has rules unit tests that run against the emulator (`@firebase/rules-unit-testing`).

### 11.0 Shared helpers

```
function signedIn()  { return request.auth != null; }
function isAdmin()   { return signedIn() && request.auth.token.admin == true; }        // custom claim only
function verified()  { return signedIn() && request.auth.token.email_verified == true; }
function me()        { return get(/databases/$(database)/documents/users/$(request.auth.uid)).data; }
function isActive()  { return me().status == 'active'; }
function onlyChanges(keys) {
  return request.resource.data.diff(resource.data).affectedKeys().hasOnly(keys);
}
function exactKeys(keys) {
  return request.resource.data.keys().hasOnly(keys) && request.resource.data.keys().hasAll(keys);
}
```

- `isAdmin()` trusts **only the custom claim**. It never trusts `users/{uid}.role`, which is there for display only.
- `request.time` is the **server's** clock. All time checks use it, never the phone's clock.

### 11.1 Role and status

```
match /users/{uid} {
  allow read: if signedIn();

  allow create: if request.auth.uid == uid
    && exactKeys(['name', 'role', 'status', 'ratingTotal', 'ratingCount', 'createdAt'])
    && request.resource.data.role in ['donor', 'receiver']      // 'admin' can never be chosen
    && request.resource.data.status == 'active'
    && request.resource.data.ratingTotal == 0
    && request.resource.data.ratingCount == 0
    && request.resource.data.createdAt == request.time
    && validName(request.resource.data.name);

  allow update: if
       // 1. the owner: the name only
       (request.auth.uid == uid && onlyChanges(['name']) && validName(request.resource.data.name))
       // 2. an admin: the status only, and not their own
    || (isAdmin() && uid != request.auth.uid && onlyChanges(['status'])
        && request.resource.data.status in ['active', 'suspended'])
       // 3. a new review (11.2)
    || ratingUpdate(uid);

  allow delete: if false;
}
```

What this guarantees:
- `role` and `status` are not in the owner's list of fields they may change, so **a user can never change their own role or status**.
- `admin` is not allowed at sign-up, so the only way to become an admin is the Admin SDK (below), which runs outside the app.
- **Suspension works immediately.** Every write rule (donate, reserve, rate, notify) includes `isActive()`, which reads the user's document on each request. A claim, by comparison, only changes when the token refreshes (up to 1 hour). For a hard ban, the admin script can also disable the Auth account, which blocks sign-in.

**How the first admin is created** (works on the free Spark plan):
1. The person signs up normally in the app.
2. We run a one-time Node script once: `scripts/admin/set-admin.mjs <email>` (package `firebase-admin`). It:
   - sets the custom claim `{ admin: true }` with `auth.setCustomUserClaims(uid, ...)`;
   - sets `users/{uid}.role = 'admin'` (for display), and remembers the old role in `roleBeforeAdmin`;
   - `--remove` takes the claim away and puts the old role back.
   The Admin SDK bypasses the rules. That is exactly why only someone holding the project's credentials can run it.
3. Credentials: a service-account key downloaded from the Firebase console (Project settings → Service accounts → Generate new private key). It is saved as `D:\dev\secrets\food-rescue-admin.json`, **outside the project folder**, so git can't see it at all.
   - **How the script finds it:** the script never contains a path. It calls `initializeApp({ credential: applicationDefault() })`, and `firebase-admin` reads the path from the environment variable `GOOGLE_APPLICATION_CREDENTIALS`, which we set only in the terminal that runs the script:
     ```powershell
     $env:GOOGLE_APPLICATION_CREDENTIALS = 'D:\dev\secrets\food-rescue-admin.json'
     node scripts/admin/set-admin.mjs someone@example.com
     ```
   - When the variable is missing, the script stops with a clear message. It never searches the project for a key.
   - Two safety nets in case a key is copied into the project by mistake:
     - `.gitignore` ignores `secrets/` and the usual key file names;
     - the git hook `scripts/git-hooks/pre-commit` refuses any staged file that looks like a real key, whatever it is called: one that has both `"type": "service_account"` and a `"private_key"` field, or a PEM private-key block. It is enabled with `git config core.hooksPath scripts/git-hooks`.
   - The key gives full admin access. If it ever leaks, delete it in the console (Service accounts → Manage keys) and generate a new one.
4. The admin signs out and back in, so the new token carries the claim.
5. On the emulator, no key is needed:
   - either set `{"admin": true}` in Emulator UI → Authentication → edit user → Custom claims;
   - or run the same script with `FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099`.

Later admins are added with the same script. An "add admin" screen inside the app would need a Cloud Function.

### 11.2 `ratingTotal` / `ratingCount`

**Decision: a batch validated by the rules (no Cloud Function).**

The receiver's app sends **one batch**:
1. Create `reviews/{rid}` (`rid` = the reservation id).
2. Update `users/{donorId}`:
   - `ratingTotal: increment(rating)`
   - `ratingCount: increment(1)`
   - `lastReviewId: rid`
3. Update `reservations/{rid}`: `reviewed: true`.
4. Create `notifications/{rid}_review_received`.

```
// users/{uid} update, branch 3
function ratingUpdate(uid) {
  let rid      = request.resource.data.lastReviewId;
  let path     = /databases/$(database)/documents/reviews/$(rid);
  let review   = getAfter(path).data;
  return onlyChanges(['ratingTotal', 'ratingCount', 'lastReviewId'])
    && !exists(path)                                       // the review is new, created in this same batch
    && review.revieweeId == uid
    && review.reviewerId == request.auth.uid
    && request.resource.data.ratingCount == resource.data.ratingCount + 1
    && request.resource.data.ratingTotal == resource.data.ratingTotal + review.rating;
}

match /reviews/{rid} {
  allow read: if signedIn();
  allow create: if verified() && isActive() && validReview(rid);
  allow update, delete: if false;                           // reviews never change
}

function validReview(rid) {
  let r   = request.resource.data;
  let res = get(/databases/$(database)/documents/reservations/$(rid)).data;
  return res.status == 'completed'
    && res.receiverId == request.auth.uid
    && res.reviewed == false
    && r.reservationId == rid && r.donationId == res.donationId
    && r.reviewerId == request.auth.uid && r.revieweeId == res.donorId
    && r.reviewerName == me().name && r.donationDescription == res.donation.description
    && r.rating is int && r.rating >= 1 && r.rating <= 5
    && (r.get('comment', null) == null || (r.comment is string && r.comment.size() <= 300))
    && r.createdAt == request.time
    // the batch must also have updated the donor's numbers and the reservation
    && getAfter(/databases/$(database)/documents/users/$(res.donorId)).data.lastReviewId == rid
    && getAfter(/databases/$(database)/documents/reservations/$(rid)).data.reviewed == true;
}
```

The reservation also gets a rule branch for the receiver: change `reviewed` only, only from `false` to `true`, and only when the review is new in this batch (`!exists(review) && existsAfter(review)`).

Why fake values are impossible:
- The numbers can only change together with a **brand-new review** written by the same user, and only by **exactly** that review's stars. Sending +5 while the review says 1 is refused.
- A review needs a `completed` reservation where the writer is the receiver.
- There is **one review per reservation**: the review id is the reservation id, and `reviewed` must be `false` before.
- A review can't skip the counter update, because it requires `lastReviewId == rid` after the batch.
- When two receivers rate the same donor at the same moment, `increment` keeps both. Each write is checked against the document as it is when that write is applied.

The alternative, a Cloud Function that recalculates the average, has simpler rules but needs the Blaze plan (see 11.3).

### 11.2b Admin "remove donation" *(Step 7)*

One transaction from the admin's app: the donation → `removed` (only `status`, `activeReservationId: null` and `updatedAt` change); if it had an active reservation, that reservation → `cancelled` with `cancelledBy: 'admin'`; plus the notices above. The rules require the admin claim **and** an active admin account, and every part must be present in the same write.

### 11.3 Notifications

**Who writes them:** the person who does the action. They write the notification for the other person in the **same batch or transaction** as the action itself. There is no server.

**Document id = `{reservationId}_{type}`.** A create on an id that already exists is refused, so each event produces at most one notification.

| `type` | Written by | Sent to | What the rules check (the reservation before → after, in the same write) |
|---|---|---|---|
| `reservation_created` | receiver | donor | The reservation did not exist before. After, it is `pending` with `receiverId` = the sender. |
| `reservation_confirmed` | donor | receiver | The reservation goes `pending` → `confirmed`, and the sender is its donor. |
| `reservation_completed` | donor | receiver | The reservation goes `confirmed` → `completed`. |
| `reservation_cancelled` | either side | the other side | The reservation goes `pending`/`confirmed` → `cancelled`, and `cancelledBy` matches the sender. |
| `review_received` | receiver | donor | The review did not exist before and exists after. Id `{rid}_review_received`; `params` = `{name, foodType, quantity, unit, rating}` with `rating` equal to the review's stars. |
| `donation_removed` | admin | the donor | *(Step 7)* Id `{donationId}_donation_removed`. The donation goes from any status except `removed` → `removed` in the same write. `params` = `{foodType, quantity, unit}` from the donation, `fromUserId == null`, `reservationId == null`. |
| `reservation_removed` | admin | the receiver | *(Step 7)* Id `{rid}_reservation_removed`. The reservation goes `pending`/`confirmed` → `cancelled` with `cancelledBy == 'admin'` in the same write. |
| `donation_nearby` | nobody for now | | Refused until we have Cloud Functions (section 9). |

Every non-admin notification must also pass these checks:
- `fromUserId == request.auth.uid`, and `userId` is the **other** party of that reservation (never yourself, never a stranger).
- `isRead == false`, `createdAt == request.time`, and the document has only the known fields.
- The `params` must match the real documents: for reservations exactly `{name: me().name, foodType, quantity, unit}` from the reservation's `donation` snapshot; for `review_received` also `rating == review.rating`. The message text itself is built on the phone from `type`, so nobody can inject text.
- The sender must be `verified()` and `isActive()`.

The recipient can `read`, `delete`, and `update` only `isRead` (to `true`). Nobody else can read, edit or delete a notification.

Why this stops spam and fake notifications:
- You can't notify a random user. The recipient must be the other side of a real reservation that changes **in the same write**.
- You can't send the same notification twice. The id is fixed per event, and the event (such as `pending` → `confirmed`) can't happen twice.
- **What's left:** a real user who really reserves and cancels over and over creates real notifications. Ways to limit this:
  - the admin suspends the account, and `isActive()` blocks it immediately;
  - a throttle in the rules *(built in Step 6)*: the reserve transaction writes `users/{uid}/private/limits` = `{lastReserveAt: request.time}`, and a new reservation is refused unless that document is missing or `lastReserveAt <= request.time - 60s`. Only the owner can write it, only with the server time, and nobody can delete it;
  - App Check before launch, so only our real app can call Firestore;
  - later, Cloud Functions.

**Rules limit:** one batch or transaction may read at most 20 documents in its rules (10 for a single write). Our biggest write, *reserve*, needs about 6. The emulator tests will catch it if we go over.

#### Push notifications (FCM): options

FCM can't be sent safely from the app: it would need the server key inside the app, which would let anyone send a push to anyone. So push needs a **Cloud Function**, and deploying Functions needs the **Blaze** plan.

| | A. Blaze now (pay as you go, with free limits) | B. In-app notifications only for now (stay on Spark) |
|---|---|---|
| What the user gets | A real push even when the app is closed. | A notification list that updates live while the app is open, plus an unread badge. Nothing arrives while the app is closed. |
| Cost | Free inside the monthly quotas: 2M function calls, 400k GB-seconds, 200k CPU-seconds. FCM itself is free. Our usage is far below that. Deploying Functions stores build images, which may cost a few cents. | Free. |
| Needs | A **credit card** on a Google Cloud billing account. A budget alert, which **only emails you and does not stop spending**. | Nothing. |
| Work | One function `onDocumentCreated('notifications/{id}')` sends the push, plus saving each device's FCM token. | A real-time listener on `notifications where userId == me` and a badge. |

**Decision: B for now.** The data model is already ready for A. Moving to push later means:
- adding `fcmTokens` to `users/{uid}/private/profile`;
- deploying one function.

Nothing in the app's write logic changes. We can switch to Blaze later, if push is needed.

### 11.4 Reservation (available → reserved)

The receiver's app runs **one transaction**:
1. Read `donations/{did}`. The app checks it is available, only to show a friendly error.
2. Create `reservations/{rid}` (auto id) as `pending`, with the names and the `donation` snapshot.
3. Update the donation: `status: 'reserved'`, `activeReservationId: rid`, `updatedAt: serverTimestamp`.
4. Write `reservations/{rid}/contacts/{myUid}` (name and phone).
5. Create `notifications/{rid}_reservation_created` for the donor.
6. *(Step 6)* Write `users/{myUid}/private/limits` with `lastReserveAt: serverTimestamp` (the 1-minute throttle, section 11.3).

The transaction first reads the donation, the limits document and the private profile (for the phone), so the app can show a clear message ("someone else reserved it first", "expired", "wait a minute") before the rules refuse. If the rules still refuse (a race), the app reads the donation again and shows "someone else reserved it first" if it is no longer available.

```
// reservations/{rid} create
function validNewReservation(rid) {
  let r      = request.resource.data;
  let dPath  = /databases/$(database)/documents/donations/$(r.donationId);
  let d      = get(dPath).data;          // the donation BEFORE this transaction
  let dAfter = getAfter(dPath).data;     // and AFTER it
  return verified() && isActive() && me().role == 'receiver'
    && r.receiverId == request.auth.uid && r.receiverName == me().name
    && r.status == 'pending' && r.reviewed == false && r.reservedAt == request.time
    && r.donorId == d.donorId && r.donorName == d.donorName
    && r.donation == snapshotOf(d)                              // the snapshot equals the real donation
    && d.status == 'available' && d.activeReservationId == null
    && d.expiryTime > request.time                              // not expired, by the server clock
    && dAfter.status == 'reserved' && dAfter.activeReservationId == rid;
}

// donations/{did} update, the "reserve" branch
function reservingDonation(did) {
  let rid     = request.resource.data.activeReservationId;
  let resPath = /databases/$(database)/documents/reservations/$(rid);
  return onlyChanges(['status', 'activeReservationId', 'updatedAt'])
    && resource.data.status == 'available' && resource.data.activeReservationId == null
    && resource.data.expiryTime > request.time
    && request.resource.data.status == 'reserved'
    && request.resource.data.updatedAt == request.time
    && !exists(resPath)                                         // the reservation is new
    && getAfter(resPath).data.donationId == did
    && getAfter(resPath).data.receiverId == request.auth.uid
    && getAfter(resPath).data.status == 'pending';
}
```

What this guarantees:
- **Verified receivers only:** `verified()`, `isActive()` and `role == 'receiver'`. A donor can't reserve, not even their own food.
- **Consistency:** each of the two writes needs the other. The reservation is allowed only if the donation becomes `reserved` with this id, and the donation change is allowed only if this new pending reservation exists. So either both happen or neither does.
- **Only once:** the rules check against the donation **as it is when the write is applied**.
  - If two receivers try at the same moment, the first succeeds. The second sees `reserved` and is refused, and the app shows "already reserved".
  - The same receiver trying twice is refused the same way.
- **Not expired:** the check uses `request.time`, the server clock.

The other steps use the same "both documents together" pattern:

| Action | Who | Reservation | Donation | Also in the same write |
|---|---|---|---|---|
| Confirm | donor | `pending` → `confirmed`, `confirmedAt` | no change | the donor's contact card, a notification |
| Complete | donor | `confirmed` → `completed`, `completedAt` | `reserved` → `completed` | a notification |
| Cancel | receiver or donor | `pending`/`confirmed` → `cancelled`, `cancelledBy`, `cancelledAt` | `reserved` → `available`, or → `expired` if `expiryTime <= request.time`; `activeReservationId` → `null` | a notification |

Every one of these rules also checks `donation.activeReservationId == rid`, so an old reservation can't change a donation that someone else now holds.

**Contacts:** each person can write only `contacts/{their own uid}`, and only if they are a party to the reservation. The other side can read it only while the reservation is `confirmed` or `completed`.

### 11.5 Expired donations

**Who marks them `expired`?** Nobody has to. Expiry is a moment in time, not a job: `available && expiryTime <= now` simply **means** expired.

How they are hidden:
- Browse and "near you" queries always include `where expiryTime > now`.
- Each card also checks the clock, for food that expires while the screen is open.
- The donor still sees their own expired donations in "My donations", with an "Expired" badge.

What the rules protect, all checked with the server clock (`request.time`):
- **An expired donation can't be reserved** (11.4).
- When a reservation is cancelled after expiry, the donation goes to `expired`, not back to `available`.
- A donor editing a donation must keep `expiryTime > request.time`.

**Why the rules don't also hide them from reads:**
- Rules can't compare a query with the phone's "now", so a rule like that would break the normal browse query.
- Expired donations are not secret: the website shows them in history.

The real protection is that they can't be reserved.

**Optional tidy-up:** a rule lets the donor set `available` → `expired`, but only when `resource.data.expiryTime <= request.time`. The app does not use it: it shows the right status from the time anyway, so nothing breaks.

**Statistics:** the expired count = `count(status == 'expired')` + `count(status == 'available' && expiryTime <= now)`. *(Step 8: the admin counters do exactly this, with one extra count query: `available && expiryTime > now`. The rest of the `available` donations are counted as expired.)*

**Reserved food that expires:** the reservation stays as it is.
- Either side can cancel it, and the donation then becomes `expired`.
- The donor can still mark it completed if the pickup really happened.

**Later (Blaze):** a scheduled function marks them `expired` every hour.

### 11.6 The Impact page: `stats/impact` *(Step 8)*

**One public document holds every number on the Impact page.** Anyone can read it, even logged out. Opening the page costs **1 read**, however much data there is. Counting the collections instead would cost one read per document, and visitors can't read most of them.

| Field | Meaning |
|---|---|
| `completedPickups` | number of completed pickups |
| `rescued.{unit}` | `{quantity, pickups}` per unit. Units are never added together (kilos are not meals). |
| `byFoodType.{type}` | donations per food type (deleted and admin-removed ones are taken off) |
| `byDay.{dayNumber}` | completed pickups per day. `dayNumber = floor((ms + 2h) / 1 day)`: the day in Cairo standard time. The app shows the last 30. |
| `areas.{geohash5}` | donations per 5-letter geohash cell (about 5 km): the map. Never an exact address. |
| `donors`, `receivers` | active accounts with that role |
| `event` | `{kind, id, day, area}` of the last change; the rules check it (below). Always all four keys: `day` only for `complete`, `area` only for `post`, otherwise `null`. A merge keeps the keys it is not given, so a shorter event would still carry the last one's `day`. (Not `mergeFields`: with it, an increment starts again from 0.) |

**How it stays up to date without a server.** The same batch or transaction as each action also writes `stats/impact` with `merge` and `FieldValue.increment`:

| Action | `event.kind` | Change |
|---|---|---|
| Donor marks a pickup completed | `complete` | +1 pickup; + the reservation's quantity in its unit; +1 for the day |
| Donor posts a donation | `post` | +1 food type; +1 area |
| Donor changes the food type | `retype` | -1 old type, +1 new type |
| Donor deletes a donation | `delete` | -1 food type |
| Admin removes a donation | `remove` | -1 food type |
| Sign-up | `join` | +1 donors or receivers |
| Admin suspends / reactivates | `status` | -1 / +1 for that role |

**What the rules check** (`validStatsEvent()` in `firestore.rules`): each kind may change only its own fields, by exactly the right amount, and only together with the real action in the same write (with `getAfter()`): for example, `complete` needs that reservation to go from `confirmed` to `completed` in this batch, done by its donor, with its own unit and quantity. Each id can be counted only once (the action itself can only happen once). The day may be yesterday, today or tomorrow from the server's point of view, to allow for a phone clock that is a little wrong.

**The limit (said honestly):** the rules can't *force* an action to also update the counters. A modified app could complete a pickup without counting it. So the numbers can be **too low, never invented**: every +1 must match a real action. With Cloud Functions (Blaze plan) a trigger would count instead and this limit goes away.

**Repair / first fill:** `scripts/admin/rebuild-impact.mjs` recounts everything from the real collections with the Admin SDK (run once for data from before Step 8, or after changing a role with `set-admin.mjs`, which doesn't touch the counters).

---

## 12. Decisions

All approved and built, except App Check (row 12), which is still to do before a public launch.

| # | Decision | Answer |
|---|---|---|
| 1 | No Cloud Functions for now (stay on the free Spark plan). | **Yes.** Revisit once the core features work. |
| 2 | Email verification with Firebase's built-in link instead of the website's 6-digit code. | **Yes.** |
| 3 | Notifications: in-app only for now (option B in 11.3). | **Yes.** Push later with Blaze. |
| 4 | First admin through a one-time Admin SDK script. The key is kept in `D:\dev\secrets\`, never in the repo. | **Yes.** |
| 5 | Ratings through a batch validated by the rules (11.2). | **Yes.** |
| 6 | Distance search: a normal query plus distance worked out on the phone (section 7). | **Yes.** |
| 7 | Denormalized names (`donorName`, `receiverName`, `reviewerName`) can show an old name after a rename. | **Accept it.** |
| 8 | No deletes, statuses only. The one exception is notifications, which the recipient may delete. | **Yes.** *Changed in Step 5:* a donor may also delete their own donation unless it is reserved, like the website (`DELETE /api/donations/[id]`). Reservations keep their own snapshot of the donation, so history stays readable. |
| 9 | Phone numbers shared through the `contacts` subcollection, only after confirmation. | **Yes.** |
| 10 | The role is chosen at sign-up and never changes (same as the website). | **Yes.** |
| 11 | Optional reserve throttle (1 minute between reservations) in the rules. | **Yes.** Built in Step 6. |
| 12 | Rules unit tests against the emulator for every feature, and App Check before launch. | **Yes.** |

---

## 13. Photos: Cloudinary

**Decided in Step 9:** photos are on **Cloudinary** (free plan, no card), not in Firebase Storage. A new project can only create its Storage bucket on the Blaze plan, and we stay on Spark.

**Upload.** The app sends the cleaned photo to the cloud `hfjoihyp` with the **unsigned** preset `food_rescue_unsigned` (folder `food-rescue/donations`, unique name, no overwrite) and saves `secure_url` and `public_id` in the donation. The code is behind the `PhotoStorage` interface (`lib/features/donations/data/`), so changing the host later means one new class and one line in the rules.

**Debug builds** use the Firebase emulators, but Cloudinary has no emulator: their photos go to the real account too. They are in no real donation, so the cleanup script removes them.

**What is protected, and what is not**
- `firestore.rules` accept only links to our own Cloudinary account, and only together with their own public id. Nobody can make the app load an image from another server.
- The cloud name and preset are inside the app, so anyone who takes them out of the APK can upload files to our account. This is how unsigned uploads work. Limit the damage in the Cloudinary console (preset: allowed formats `jpg,png,webp` and a maximum file size) and watch the usage. The full fix is signed uploads, which need a small server.
- Photo links are public: anyone with the exact link can open the photo.
- The API secret is never in the app or in git. It is only in `D:\dev\secrets\cloudinary.json`.

**Cleanup.** `node scripts/admin/cleanup-cloudinary.mjs` lists the photos in the folder and compares them with the links in `donations` and in the reservations' saved copies. Unused photos older than 24 hours are deleted only with `--delete`; without it, the script only shows the list.

---

## 14. Map tiles: before a public launch

**TODO (production).** The maps use OpenStreetMap's own tile servers (`tile.openstreetmap.org`). The app follows their rules: it identifies itself as `com.foodrescue.food_rescue` and shows the attribution. That is fine for testing and light use, but those servers are run by volunteers, promise nothing, and may block a busy app. Before a public launch, switch to a provider made for apps, for example **MapTiler** or **Stadia Maps**. In the app, `osmTileUrl` and the attribution in `lib/shared/widgets/osm_map.dart` change. The provider's key ends up in the APK, so limit it in their dashboard.

---

## 15. Debug and release builds

| | Debug / profile | Release |
|---|---|---|
| Firebase | Local emulators | Real project `food-rescue-cd0ad` |
| Photos | Cloudinary | Cloudinary |
| Signing key | Android debug key | Upload key (`android/key.properties`, not in git) |

The switch is `kReleaseMode` in `lib/core/firebase/firebase_bootstrap.dart`, so a release build can't use the emulators by accident. To run a debug build against the real project: `flutter run --dart-define=USE_FIREBASE_EMULATORS=false`.

Deploy the rules and indexes with `firebase deploy --only firestore:rules,firestore:indexes --project food-rescue-cd0ad`.
