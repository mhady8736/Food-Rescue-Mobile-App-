# Setup on a new PC (Windows)

Follow the steps in order. At the end, the app runs on an Android emulator with a local, fake Firebase. You can't break the real project this way.

You do **not** need any secret file for normal work. See [step 6](#6-secret-files).

We keep everything in `D:\dev`. You can use another folder, but then change the paths below.

## 1. Install the programs

| Program | Version we use | Notes |
|---|---|---|
| [Git](https://git-scm.com/downloads) | any recent | |
| [Flutter](https://docs.flutter.dev/get-started/install/windows) | 3.50.3 (stable) | Unzip to `D:\dev\flutter`, then add `D:\dev\flutter\bin` to your PATH. |
| [Android Studio](https://developer.android.com/studio) | any recent | It installs the Android SDK, the phone emulator and Java. |
| [Node.js](https://nodejs.org) | 24 (LTS) | For the Firebase CLI, the rules tests and the admin scripts. |

## 2. Android SDK

1. Open Android Studio and finish its first-run wizard.
2. Go to **More Actions > SDK Manager** and install:
   - SDK Platforms: **Android 16 (API 36)**
   - SDK Tools: **Android SDK Build-Tools**, **Command-line Tools**, **Platform-Tools**, **Android Emulator**
3. Go to **More Actions > Virtual Device Manager** and create a phone with a **Google Play** image. "Continue with Google" does not work without it.
4. Accept the licenses and check everything:

```powershell
flutter doctor --android-licenses
flutter doctor
```

Flutter and the Android toolchain must have a green check. If Flutter can't find the SDK, run `flutter config --android-sdk <path of your SDK>`.

## 3. Firebase CLI and Java

The Firebase emulators need Java 21 or newer. Android Studio already has one, so we only tell Windows where it is. Change the path if you installed Android Studio somewhere else:

```powershell
npm install -g firebase-tools
[Environment]::SetEnvironmentVariable('JAVA_HOME', 'D:\dev\android-studio\jbr', 'User')
[Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path', 'User') + ';D:\dev\android-studio\jbr\bin', 'User')
```

Open a **new** terminal and check:

```powershell
java -version
firebase --version
```

You don't need `firebase login` to run the emulators.

## 4. Get the project

```powershell
cd D:\dev
git clone https://github.com/mhady8736/Food-Rescue-Mobile-App-.git food-rescue-app
cd food-rescue-app
git config core.hooksPath scripts/git-hooks
flutter pub get
```

**Don't skip the `git config` line.** It turns on a check that stops you from committing a secret by mistake. Git does not turn it on by itself after a clone.

## 5. Run the app

1. Start the local Firebase and leave the terminal open:

   ```powershell
   .\scripts\start-emulators.ps1
   ```

   If Windows blocks the script, run `powershell -ExecutionPolicy Bypass -File scripts\start-emulators.ps1`.

   The first time, it downloads the emulators to `D:\dev\firebase-emulators`. No `D:` drive? Set another folder first: `$env:FIREBASE_EMULATORS_PATH = 'C:\firebase-emulators'`.

2. Start the Android emulator from Android Studio.
3. In a second terminal, run:

   ```powershell
   flutter run
   ```

4. Create an account in the app. No real email is sent: the verification link appears in the terminal of the Firebase emulators. Open it in your browser, then tap "I've confirmed my email" in the app.

Your local database starts empty. You can see it at <http://127.0.0.1:4000>. Press `Ctrl+C` in the first terminal to stop: your test data is saved in `emulator-data/` (not in git) and comes back next time.

**A local admin account.** Sign up in the app first, then:

```powershell
cd scripts/admin; npm ci; cd ../..
$env:FIREBASE_AUTH_EMULATOR_HOST = '127.0.0.1:9099'
$env:FIRESTORE_EMULATOR_HOST = '127.0.0.1:8080'
node scripts/admin/set-admin.mjs you@example.com
```

Log out of the app and log in again. Close this terminal when you finish, so these settings don't stay.

**On a real phone.** Connect it to the same Wi-Fi and use your PC's IP address. Windows may ask you to allow Java through the firewall.

```powershell
flutter run --dart-define=FIREBASE_EMULATOR_HOST=192.168.1.20
```

**Run the tests.** The commands are in the [README](../README.md#tests).

## 6. Secret files

These files are **not in GitHub and must never be**. Ask Mohamed AbdElHady (assistant team leader) for them **privately**, and only if you need them. Don't send them in a group chat.

| File | Where to put it | You need it for |
|---|---|---|
| `food-rescue-upload.jks` | `D:\dev\secrets\` | Building an APK that can be installed, or that updates the released app |
| `key.properties` | `android\` in the project | The same. It holds the passwords of the `.jks` file and its path. |
| `food-rescue-admin.json` | `D:\dev\secrets\` | Running the admin scripts on the real project. It gives **full access** to our data. |
| `cloudinary.json` | `D:\dev\secrets\` | The photo cleanup script only |

`key.properties` looks like this (use `/` in the path):

```properties
storeFile=D:/dev/secrets/food-rescue-upload.jks
storePassword=...
keyAlias=...
keyPassword=...
```

If one of these files ever leaks, tell Mohamed AbdElHady at once, so the key can be replaced.

**Not secret:** `android/app/google-services.json` and `lib/firebase_options.dart` are in git on purpose. They only say which Firebase project the app uses, and they are inside every APK anyway. The security rules protect the data.

## 7. Google sign-in in debug builds

"Continue with Google" works only for signing keys that Firebase knows, and every PC has its own debug key. Build the app once, then run this and send the **SHA-1** line to Mohamed AbdElHady, who adds it in the Firebase console (Project settings > Your apps > Android):

```powershell
keytool -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android
```

Email and password sign-in works without this.

## Common problems

| Problem | Fix |
|---|---|
| The app says there is no internet | Are the Firebase emulators running? On a real phone, did you set `FIREBASE_EMULATOR_HOST`? |
| `firebase` or `java` is not recognized | Open a new terminal. If it still fails, check step 3. |
| "Port 8080 is not open" | Another program uses the port, often an old emulator. Close it and try again. |
| The release APK does not install | `android/key.properties` is missing, so the APK is not signed. If the phone already has an app signed with another key, uninstall that one first. |
| `local.properties` not found | Run `flutter pub get`, then build with `flutter`, not directly with Gradle. |
