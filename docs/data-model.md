# Food Rescue: Firestore data model

Status: **draft for review**. No feature code uses this yet.
Source: the website's `prisma/schema.prisma` and its business rules (`src/lib/*.ts`).

## 1. Big decisions

| Topic | Decision | Why |
|---|---|---|
| IDs | User docs use the Firebase Auth `uid`. Other docs use Firestore auto IDs. | No counters to manage. The uid links Auth and Firestore. |
| Passwords, email codes, rate limits | Handled by **Firebase Auth**, so `passwordHash`, `EmailCode` and `RateLimitHit` disappear. | Auth already does sign-up, email verification and password reset. |
| Email verification | Firebase's built-in verification link replaces the website's 6-digit code. Rules check `request.auth.token.email_verified`. | It's built in and free. Same rule as the website: unverified users can log in but can't donate, reserve or rate. |
| Admins | A custom claim `admin: true` on the Auth account (set by a small admin script, or in the Emulator UI). | The rules can trust it. Users can't edit their own claims. |
| Deleting | Nothing is deleted. Statuses are used instead (`suspended`, `removed`, `cancelled`). | Same as the website (it uses `onDelete: Restrict`). We keep history and avoid broken references. |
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
| `createdAt` | timestamp | |

**Why `ratingTotal`/`ratingCount` and not `ratingAverage`?** When a review is added, the rules can check that both numbers go up by exactly the new review. An average can't be checked that way.

### `users/{uid}/private/profile`: private data (one document, id `profile`)

Only the owner (and admins) can read or write it.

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
| `imagePath` | string? | Storage path, e.g. `donations/{donationId}/photo.jpg`. |
| `imageUrl` | string? | Download URL of that photo (saved, so lists don't have to look it up). |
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

**Expiry without a server.** The website has a job that marks old donations `expired`. We don't have one, so the app treats `status == available && expiryTime <= now` as expired. Queries always add `expiryTime > now`. The donor's app may also write `expired` when it sees one (optional).

---

## 4. `reservations/{reservationId}`

| Field | Type | Notes |
|---|---|---|
| `donationId` | string | |
| `donorId` | string | **Denormalized** from the donation. The rules and the donor's list need it. |
| `receiverId` | string | |
| `donorName` | string | **Denormalized.** |
| `receiverName` | string | **Denormalized.** |
| `donation` | map | **Snapshot** of the donation when it was reserved: `foodType`, `description`, `quantity`, `unit`, `imageUrl`, `address`, `location`, `pickupStart`, `pickupEnd`. |
| `status` | string | `pending` → `confirmed` → `completed`, or `cancelled` (from pending or confirmed). |
| `cancelledBy` | string? | `donor` \| `receiver` \| `admin`. |
| `reservedAt` | timestamp | |
| `confirmedAt`, `completedAt`, `cancelledAt` | timestamp? | |
| `reviewed` | bool | `true` once the receiver has rated it. Hides the "Rate donor" button without reading `reviews`. |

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
| `phone` | string | |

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

| Field | Type | Notes |
|---|---|---|
| `userId` | string | Who receives it. |
| `fromUserId` | string? | Who caused it. The rules check that this person is part of the related reservation. `null` for admin messages. |
| `type` | string | Same as the website: `reservation_created`, `reservation_confirmed`, `reservation_completed`, `reservation_cancelled`, `review_received`, `donation_removed`, `reservation_removed`, `donation_nearby` (later, see section 9). |
| `params` | map | Values for the message, e.g. `{name, what, rating, km}`. **The text is built on the phone** from the ARB files, so each person reads it in their own language (same idea as the website's `params`). |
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

## 8. Indexes we will need

Single-field indexes are automatic. These **composite** indexes go into `firestore.indexes.json` when each feature is built:

| # | Collection | Fields | Used by |
|---|---|---|---|
| 1 | donations | `status` ↑, `expiryTime` ↑ | Browse / near you |
| 2 | donations | `status` ↑, `foodType` ↑, `expiryTime` ↑ | Browse filtered by food type |
| 3 | donations | `donorId` ↑, `createdAt` ↓ | Donor's "My donations" |
| 4 | reservations | `receiverId` ↑, `status` ↑, `reservedAt` ↓ | Receiver's active/past tabs (`status in [...]`) |
| 5 | reservations | `donorId` ↑, `status` ↑, `reservedAt` ↓ | Donor's reservations tabs |
| 6 | reviews | `revieweeId` ↑, `createdAt` ↓ | Reviews on a profile |
| 7 | notifications | `userId` ↑, `createdAt` ↓ | Notification list |
| 8 | notifications | `userId` ↑, `isRead` ↑, `createdAt` ↓ | Unread filter and badge count |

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
| `Donation.imageFile` | `imagePath` + `imageUrl` (Cloud Storage) |
| `Reservation` | `reservations/{id}` + names, `donation` snapshot, `reviewed`, `contacts` subcollection |
| `Review` (unique reservationId+reviewerId) | `reviews/{reservationId}` |
| `Notification` (`message`, `params` JSON) | `notifications/{id}` (`params` map, text built on the phone) |
| `EmailCode`, `RateLimitHit` | Not needed (Firebase Auth; App Check later) |
| `onDelete: Restrict/Cascade` | No deletes: statuses only |
