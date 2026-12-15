# Food Rescue (mobile app)

**Less waste, more meals.** Food Rescue connects people and businesses that have surplus food with people who need it. A donor posts the food, a receiver nearby reserves it and picks it up.

This is the Flutter (Android) version of our Food Rescue website. It works in **English and Arabic** (right to left).

| | | |
|:---:|:---:|:---:|
| <img src="docs/screenshots/welcome.jpg" width="240" alt="Welcome page"> | <img src="docs/screenshots/donor-home.jpg" width="240" alt="Donor home page"> | <img src="docs/screenshots/receiver-home.jpg" width="240" alt="Receiver home page"> |
| Welcome | Donor home | Receiver home |
| <img src="docs/screenshots/browse-list.jpg" width="240" alt="List of food near you"> | <img src="docs/screenshots/donation-details.jpg" width="240" alt="Donation details"> | <img src="docs/screenshots/reservations.jpg" width="240" alt="A confirmed reservation with its timeline"> |
| Food near you | Donation details | Reservation and timeline |
| <img src="docs/screenshots/impact.jpg" width="240" alt="Public impact page"> | <img src="docs/screenshots/admin.jpg" width="240" alt="Admin overview"> | <img src="docs/screenshots/receiver-home-ar.jpg" width="240" alt="Receiver home page in Arabic"> |
| Public Impact page | Admin overview | Arabic, right to left |

(The screenshots use test data.)

## Features

**Everyone**
- Sign up with email and password (with email verification) or with Google
- English and Arabic, public Impact page, in-app notifications, profile and rating

**Donor**
- Post food with a photo, quantity, pickup time and a pin on the map
- Edit or delete a donation while nobody has reserved it
- Confirm a reservation, then mark it as picked up
- Dashboard with active donations, waiting reservations and rating

**Receiver**
- Browse food as a list or on a map, nearest first, with search and filters
- Reserve in one tap; the same food can never be reserved twice
- See the donor's phone number only after the donor confirms
- Rate the donor after the pickup

**Admin**
- See the number of users, donations and reservations
- Suspend or reactivate users, find a user by email
- Remove a donation that breaks the rules (both sides are notified)

## Tech stack

| Part | What we use |
|---|---|
| App | Flutter 3.50, Dart 3.14 |
| State management | Riverpod |
| Navigation | go_router |
| Accounts | Firebase Authentication |
| Database | Cloud Firestore, protected by security rules |
| Photos | Cloudinary |
| Map | flutter_map with OpenStreetMap |
| Charts | fl_chart |
| Tests | flutter_test, Firestore rules tests and script tests on Node |

There is no server of our own: the app talks to Firebase, and the [security rules](firestore.rules) check every write.

## Folder structure

```
lib/
  core/        shared base: Firebase, router, theme, translations, errors
  features/    one folder per feature: auth, browse, donations, reservations, ...
    <feature>/
      domain/        models and pure logic
      data/          repositories (the code that talks to Firestore)
      application/   Riverpod providers
      presentation/  screens and widgets
  shared/      widgets used by many features
test/             app tests
firestore.rules   security rules      firestore-tests/  their tests
scripts/admin/    admin scripts       scripts/git-hooks/  stops secrets from being committed
docs/             guides and screenshots
```

## Run it

New PC? Follow **[docs/SETUP.md](docs/SETUP.md)** first. The commands below are for PowerShell, from the project folder.

**Debug, with the local emulators** (safe: it never touches the real accounts or database):

```powershell
.\scripts\start-emulators.ps1     # terminal 1: Auth + Firestore on this PC
flutter run                       # terminal 2: the app, on an Android emulator
```

**Release, with the real Firebase project:**

```powershell
flutter run --release
```

Debug and release builds choose the right Firebase by themselves. Photos are the one exception: Cloudinary has no emulator, so every build uploads to the real account.

## Build the APK

You need the signing files (see [SETUP.md](docs/SETUP.md#6-secret-files)).

```powershell
flutter build apk --release --split-per-abi
```

The APKs are in `build/app/outputs/flutter-apk/`. Most phones need `app-arm64-v8a-release.apk`. Before a new version, raise `version:` in `pubspec.yaml`.

## Tests

```powershell
flutter analyze
flutter test
cd firestore-tests; npm ci; npm test; cd ..        # security rules
cd scripts/admin; npm ci; npm test; cd ../..       # admin scripts
```

## Admin scripts

They run on a trusted computer with a secret key, never inside the app. Run `npm ci` in `scripts/admin` once, then set the key for this terminal:

```powershell
$env:GOOGLE_APPLICATION_CREDENTIALS = 'D:\dev\secrets\food-rescue-admin.json'
```

| Command | What it does |
|---|---|
| `node scripts/admin/set-admin.mjs <email>` | Makes an account an admin (`--remove` takes it back). The person must log out and in again. |
| `node scripts/admin/rebuild-impact.mjs` | Counts the Impact numbers again and shows them. `--write` saves them. |
| `node scripts/admin/cleanup-cloudinary.mjs` | Lists photos that no donation uses. `--delete` removes them for good. |

## Known limitations

- **No push notifications.** Notifications appear only inside the app, because push needs a paid Firebase plan.
- **Map tiles** come from the free OpenStreetMap servers. They are fine for a demo, but a public launch needs a provider such as MapTiler or Stadia Maps.
- **Photo uploads are unsigned.** Someone who takes the app apart could upload files to our Cloudinary account. The app also can't delete old photos, so an admin runs the cleanup script.
- **Firebase App Check is not enabled yet.** It should be, before a public launch.
- **Impact numbers** can be too low if someone uses a modified app, but nobody can invent activity.
- **Browse loads at most 300 donations** and works out distances on the phone. This is enough for one city.
- **Emails** are sent from a normal Gmail account, which has a daily limit.
- **iOS** has the project files, but we have not built or tested it.

## Learn more

- [docs/SETUP.md](docs/SETUP.md): prepare a new PC, step by step
- [docs/HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md): how the app works, in simple English
- [docs/data-model.md](docs/data-model.md): the full database and security design
- [assets/images/CREDITS.md](assets/images/CREDITS.md): photo credits

## Team

Mobile project.

- Mohamed Hany Taha Gaafar (team leader)
- Mohamed AbdElHady Fathy Mohamed (assistant team leader)
- Mahmoud Mohamed Mohamed Salama
- Ahmed Mohamed Saadawy Mansour
- Ahmed Mohamed Abdelwahed Hassan
