// Makes an existing account an admin (or takes the role away again).
// Design: docs/data-model.md, section 11.1 "How the first admin is created".
//
//   node scripts/admin/set-admin.mjs <email>            give admin powers
//   node scripts/admin/set-admin.mjs <email> --remove   take them away
//
// What it does, with the Admin SDK (which ignores the security rules, so only someone who
// holds the project's key can run it):
//   1. sets the custom claim { admin: true } on the Auth account  -> the rules trust ONLY this;
//   2. sets users/{uid}.role = "admin" (for display; --remove puts back the role from before).
// The person must log out and in again so their token carries the new claim.
//
// Where it runs:
//   * Emulators (development): set FIREBASE_AUTH_EMULATOR_HOST and FIRESTORE_EMULATOR_HOST
//     (127.0.0.1:9099 and 127.0.0.1:8080). No key is needed.
//   * The real project: set GOOGLE_APPLICATION_CREDENTIALS to the service-account key, which
//     lives OUTSIDE the project (D:\dev\secrets\food-rescue-admin.json). This script never
//     contains a path to a key and never looks for one.
import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';

const PROJECT_ID = 'food-rescue-cd0ad';

const [email, flag] = process.argv.slice(2);
const remove = flag === '--remove';
if (!email || !email.includes('@') || (flag && !remove)) {
  console.error('Usage: node scripts/admin/set-admin.mjs <email> [--remove]');
  process.exit(1);
}

const onEmulator = Boolean(process.env.FIREBASE_AUTH_EMULATOR_HOST);
if (onEmulator && !process.env.FIRESTORE_EMULATOR_HOST) {
  console.error('Set FIRESTORE_EMULATOR_HOST too (127.0.0.1:8080), or the role would be written to the REAL project.');
  process.exit(1);
}
if (!onEmulator && !process.env.GOOGLE_APPLICATION_CREDENTIALS) {
  console.error(
    'No key: set GOOGLE_APPLICATION_CREDENTIALS to the service-account key file (kept outside the project), e.g.\n' +
      "  $env:GOOGLE_APPLICATION_CREDENTIALS = 'D:\\dev\\secrets\\food-rescue-admin.json'\n" +
      'Or, for the emulators, set FIREBASE_AUTH_EMULATOR_HOST and FIRESTORE_EMULATOR_HOST.',
  );
  process.exit(1);
}

initializeApp(onEmulator ? { projectId: PROJECT_ID } : { credential: applicationDefault(), projectId: PROJECT_ID });
const auth = getAuth();
const db = getFirestore();

try {
  const user = await auth.getUserByEmail(email.trim().toLowerCase());
  const userRef = db.doc(`users/${user.uid}`);
  const profile = await userRef.get();
  if (!profile.exists) {
    throw new Error('This account has no profile yet: sign up in the app first (name and role), then run this again.');
  }

  // Keep any other claims; only add or drop "admin".
  const { admin: _old, ...otherClaims } = user.customClaims ?? {};
  await auth.setCustomUserClaims(user.uid, remove ? otherClaims : { ...otherClaims, admin: true });

  if (remove) {
    // Back to the role chosen at sign-up (saved when the account became an admin).
    const previous = profile.get('roleBeforeAdmin');
    await userRef.update({
      role: previous === 'donor' || previous === 'receiver' ? previous : 'receiver',
      roleBeforeAdmin: FieldValue.delete(),
    });
  } else if (profile.get('role') !== 'admin') {
    await userRef.update({ role: 'admin', roleBeforeAdmin: profile.get('role') });
  }

  console.log(
    `${remove ? 'Removed admin from' : 'Made admin:'} ${email} (uid ${user.uid})` +
      `${onEmulator ? ' [emulator]' : ''}.\nThey must log out and log in again for it to take effect.`,
  );
  process.exit(0);
} catch (error) {
  console.error(error.code === 'auth/user-not-found' ? `No account with the email ${email}.` : error.message);
  process.exit(1);
}
