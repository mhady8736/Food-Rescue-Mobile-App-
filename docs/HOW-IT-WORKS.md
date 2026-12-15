# How the app works

A guide to study before the discussion. Each part says **what** we do, **why**, and **where** the code is. The last section has likely questions with short answers.

## 1. The big picture

```
   Flutter app  ──── accounts ─────►  Firebase Authentication
        │
        ├────── data ──────────────►  Cloud Firestore  ◄── security rules check every request
        │
        └────── photos ────────────►  Cloudinary
```

We have **no server of our own**. On the website, a server checks every request. Here the app talks directly to the database, so the checks moved into the **security rules**, which run on Google's servers.

This gives one idea that explains most of the project:

> **The app asks, the rules decide.** Checks in the app are there to show friendly messages. Checks in the rules are there for security.

Why no server? Firebase's server code (Cloud Functions) needs a paid plan, and we stay on the free one.

## 2. App structure

The code is divided by **feature** (`lib/features/`): auth, donations, reservations and so on. Inside a feature, the code is divided into up to four layers:

| Layer | Job | Example in `reservations` |
|---|---|---|
| `domain` | Models and pure logic. | `reservation.dart`: which actions can this person do now? |
| `data` | Repositories: the code that reads and writes Firestore. | `reservation_repository.dart`: the reserve transaction |
| `application` | Riverpod providers: connect the data to the screens. | `reservation_providers.dart` |
| `presentation` | Screens and widgets. | `reservations_screen.dart` |

A widget never writes to Firestore by itself. It calls a repository.

**What happens when you open "Reservations":**
1. The screen calls `ref.watch(myReservationsProvider)`.
2. The provider asks the repository for a **stream**, a live connection to the data.
3. Firestore sends the list, and sends it again whenever something changes.
4. Riverpod rebuilds the screen each time. That is why a donor sees a new reservation without refreshing.

**Why Riverpod?** Screens share data without passing it through every widget, and in tests we can replace a real provider with a fake one.

**Live or once?** Reservations, notifications and "My donations" are live. The Browse list loads once and has pull to refresh. This saves database reads, because the free plan has a daily limit.

**Where the app starts:** `main.dart` connects Firebase, then `app.dart` sets the theme, the language and the router.

## 3. Accounts and login

Three things describe a user:

| What | Where | Who can change it |
|---|---|---|
| Email, password, "email verified" | Firebase Authentication | Firebase |
| Name, role, status, rating | `users/{uid}` (public) | The owner changes only the name |
| Phone, email, address | `users/{uid}/private/profile` | The owner. Admins can read it. |

**Sign-up with email**
1. Create the account in Firebase Authentication.
2. Send the verification email.
3. Write the public profile and the private profile in one batch.

If step 3 fails (no internet), the account already exists. Pressing the button again only repeats the missing part.

**Sign-up with Google:** Google already confirmed the email, so we skip the verification. The app only asks for the role.

**The session.** `sessionProvider` (`auth/application/session.dart`) joins the account and the profile into one answer, the *stage*:

| Stage | The person sees |
|---|---|
| `loading`, `error` | Splash screen ("try again" if there is no connection) |
| `signedOut` | Welcome, login, register |
| `needsProfile` | "Complete your profile" (choose a role) |
| `suspended` | The suspended page only |
| `unverified` | "Confirm your email" |
| `ready` | The app |

**The guard.** Before every page opens, `guard()` in `core/router/app_router.dart` looks at the stage and the role. A receiver who tries to open "Add donation" goes back home. The guard only hides pages. The real protection is in the rules.

**Admins.** A normal user can't become an admin from the app. We run a script that puts a **custom claim** (`admin: true`) on the account. The claim is inside the login token, signed by Google, so nobody can fake it. The `role: admin` text in the profile is only for display.

## 4. Data model

Firestore stores **documents** (like JSON objects) in **collections**. Our main collections:

| Path | What it holds |
|---|---|
| `users/{uid}` | Public profile |
| `users/{uid}/private/profile` | Phone, email, address |
| `donations/{id}` | The food: type, quantity, times, place, photo, status |
| `reservations/{id}` | Who reserved what, and its status |
| `reservations/{id}/contacts/{uid}` | Name and phone of each side |
| `reviews/{reservationId}` | Stars and comment |
| `notifications/{id}` | In-app notifications |
| `stats/impact` | The public numbers, in one document |

Four decisions worth knowing:

- **Private data has its own document.** The rules can allow or deny a whole document, but they can't hide one field. So the phone number can't be in the public profile.
- **We copy some data on purpose.** A donation keeps the donor's name, so a list of 50 donations does not need 50 more reads. The cost: after a rename, old donations show the old name.
- **A reservation keeps a snapshot of the food.** It shows what was agreed, even if the donation is deleted later.
- **The review id is the reservation id.** The same pickup can't be rated twice, because the second review would have the same id.

**The statuses**

```
Donation:     available ──► reserved ──► completed
                  ▲             │
                  └── cancel ───┘        (an admin can make it: removed)

Reservation:  pending ──► confirmed ──► completed
                  └───────────┴───────► cancelled
```

**Expired** food is found from the time, not by a job. If `expiryTime` has passed, the app shows "expired" and the rules refuse a reservation.

**Distance.** The app loads the available donations (300 at most) and works out the distance on the phone. One city has few enough donations for this to be simple and fast.

## 5. Security rules

`firestore.rules` is the most important file for security. Anything that no rule allows is **denied**.

**Why not trust our own app?** Someone can modify the app or send requests without it. The rules see every request, wherever it comes from.

Each write is checked for:
1. **Who:** logged in, email verified, not suspended, the right role.
2. **What:** only the known fields, with correct types and lengths.
3. **When:** with the server's clock (`request.time`), because a phone clock can be wrong.
4. **What else changes:** related documents must change together (next section).

Examples:
- You can change your name, but not your role, status or rating.
- A suspension works at once, because the rules read the user's status on every important write.
- A photo link must point to our own Cloudinary account.

**How two documents are checked together.** The rules have two functions:
- `get()` reads a document as it is **before** the write.
- `getAfter()` reads it as it will be **after** the write.

So the rule for a new reservation can say: "before, the donation was available; after, it is reserved by this reservation". If one half is missing, the whole write is refused.

`firestore-tests/` has 198 tests that try allowed and forbidden writes against a local Firestore.

## 6. The reservation transaction

**The problem:** two receivers press "Reserve" on the same food at the same second. Only one may get it.

**The solution:** a Firestore **transaction**. It reads, checks and writes as one step: everything is saved, or nothing. The code is `reserve()` in `reservation_repository.dart`.

It reads the donation, the time of my last reservation and my phone. If the food is still available, it writes:

1. The reservation, as `pending`
2. The donation, as `reserved`
3. My contact card (name and phone)
4. The notification for the donor
5. The time of this reservation (the limit is one reservation per minute, against abuse)

**With two people at once:** the first one succeeds. Firestore sees that the donation changed and repeats the second transaction. Now it reads "reserved", stops, and the app says that someone else was faster. The rules check the same thing again, so a modified app can't get around it.

**After that:**

| Step | Who | What changes |
|---|---|---|
| Confirm | Donor | Reservation becomes `confirmed`. Both sides can now see each other's phone. |
| Picked up | Donor | Reservation and donation become `completed`. The Impact numbers go up. |
| Cancel | Either side | Reservation becomes `cancelled`. The food is available again, or expired if its time has passed. |

**The phone number:** each side writes its own card, and the rules check that it is the real phone from that person's profile. The other side can read it only after the donor confirms.

**Reviews** work the same way, with one **batch**: the review, the donor's new rating, the "rated" mark and a notification. We store the total of the stars and the number of reviews, not the average. The rules can then check that the total went up by exactly the new stars.

> **Batch or transaction?** Both save everything or nothing. A transaction also *reads* first and repeats if the data changed. We use it when the decision depends on the current data.

## 7. Photos on Cloudinary

**Why not Firebase Storage?** For new projects it needs the paid plan. Cloudinary has a free one.

1. The donor picks a photo.
2. The phone turns it upright, makes it at most 1600 px, and **removes the hidden data**. Photos often contain the GPS position of the place, which could be someone's home.
3. The app uploads it to Cloudinary and gets back a link and an id.
4. The app saves both in the donation.

The order matters: the upload comes first, so a donation never points to a photo that does not exist.

**Unsigned upload.** The app contains only the cloud name and the name of an upload *preset*. Both are public by design. The API **secret** is never in the app, because anyone can open an APK and read what is inside.

**The result:** the app can't delete photos, because deleting needs the secret. An admin runs `cleanup-cloudinary.mjs`, which finds photos that nothing uses and that are older than 24 hours. It only shows a list unless you add `--delete`.

The rest of the app knows only the `PhotoStorage` interface. To change the service, we write one new class, change one provider and update the link check in the rules.

## 8. Notifications

They are **in-app only**: a list and a red badge that update live while the app is open.

**Who writes them?** The person who acts, in the **same write** as the action. When a donor confirms, the donor's app writes the notification for the receiver.

**Why can't someone send fake ones?** The rules check that:
- the event really happens in this same write;
- the notification goes to the other side of that reservation;
- the id is `{reservationId}_{type}`, so each event notifies only once;
- the values (name, food, quantity) are equal to the real data.

**The text is not stored.** We store the type and the values, and the phone builds the sentence. So the same notification is in Arabic for one person and in English for another.

**Why no push?** Sending a push needs a secret server key, so it needs a server (a paid plan). The data is ready for it: one Cloud Function could send a push for each new notification.

## 9. Impact numbers

The Impact page is public, even without an account.

**The problem:** counting all donations each time someone opens the page would cost a lot of reads, and visitors are not allowed to read most of that data.

**The solution:** one document, `stats/impact`, holds all the numbers. The page costs **one read**. Each action adds to it in the same write: a completed pickup adds 1 pickup, its quantity, and 1 for today.

**Why can't someone invent numbers?** Every change must name its event, for example "reservation X was completed". The rules check that this event really happens in the same write and that the numbers move by exactly the right amount.

**The honest limit:** the rules can't force a modified app to count. So the numbers can be too low, but they can't be invented. `rebuild-impact.mjs` counts everything again from the real data.

We never add kilos to meals: each unit has its own total. The map shows areas of about 5 km, never an exact address.

## 10. Languages, builds and tests

- **Languages.** All texts are in two files, `app_en.arb` and `app_ar.arb`. Flutter creates the code from them. In Arabic the whole layout turns right to left.
- **Two worlds.** A debug build uses Firebase emulators on the PC. A release build uses the real project. The switch is in `firebase_bootstrap.dart`.
- **Errors.** `friendlyError()` turns every technical error into a clear sentence in the user's language.
- **Tests.** 109 app tests (logic and screens), 198 security rules tests, and 2 tests for the photo cleanup script.

## 11. Likely questions

**What happens if two people reserve at the same moment?**
One wins. The transaction of the other repeats, sees "reserved" and stops. The rules check it too. (Section 6)

**Your Firebase keys are on GitHub. Isn't that dangerous?**
No. `google-services.json` and `firebase_options.dart` only say which project to use, and they are inside every APK anyway. The security rules protect the data. The real secrets (admin key, signing key, Cloudinary secret) are not in git.

**Can someone modify the app and make themselves an admin?**
No. The rules trust only the claim in the login token, and only our script with the secret key can set it. (Section 3)

**Why Firestore and not SQL like the website?**
We have no server in this project. Firestore can be used directly from the app, is live, works with security rules and has a free plan. The cost is that we copy some data, because Firestore has no joins.

**How do you protect the phone number?**
It is in a private document, and the other side can read a copy only after the donor confirms. (Section 6)

**What would you improve with a server or a budget?**
Push notifications, signed photo uploads, Impact numbers counted by the server, App Check, and a paid map provider.

**How do you know the security works?**
198 automatic tests try forbidden writes, such as changing your own rating or reserving expired food, and check that they are refused.

Want all the details? Read [data-model.md](data-model.md).
