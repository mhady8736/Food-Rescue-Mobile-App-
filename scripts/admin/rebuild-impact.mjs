// Rebuilds the public Impact counters (stats/impact) from the real data.
// Design: docs/data-model.md, section 11.6 "The Impact page: stats/impact".
//
//   node scripts/admin/rebuild-impact.mjs            show what it would write
//   node scripts/admin/rebuild-impact.mjs --write    write it
//
// The app keeps stats/impact up to date by itself, in the same batch as each action. Run
// this once for data that existed before the Impact page (or to repair the counters, e.g.
// after changing someone's role with set-admin.mjs). It counts exactly like the app:
//   * completedPickups / rescued[unit] / byDay: completed reservations (the reservation's
//     own quantity and unit; the day of completedAt in Cairo standard time, UTC+2);
//   * byFoodType: every donation that was not deleted or removed by an admin;
//   * areas: donations per 5-letter geohash cell (about 5 km), never an exact address;
//   * donors / receivers: active (not suspended) accounts with that role.
// It reads every document once, so it is for an admin's computer, never for the app.
//
// Where it runs: like set-admin.mjs (emulators via FIREBASE_AUTH_EMULATOR_HOST and
// FIRESTORE_EMULATOR_HOST; the real project via GOOGLE_APPLICATION_CREDENTIALS, a key kept
// outside the project).
import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

const PROJECT_ID = 'food-rescue-cd0ad';
const DAY = 86400000;
const CAIRO = 2 * 3600000;
const UNITS = ['meals', 'portions', 'kg', 'pieces', 'boxes', 'bags', 'liters'];

const args = process.argv.slice(2);
const write = args.includes('--write');
if (args.some((a) => a !== '--write')) {
  console.error('Usage: node scripts/admin/rebuild-impact.mjs [--write]');
  process.exit(1);
}

const onEmulator = Boolean(process.env.FIRESTORE_EMULATOR_HOST);
if (!onEmulator && !process.env.GOOGLE_APPLICATION_CREDENTIALS) {
  console.error(
    'No key: set GOOGLE_APPLICATION_CREDENTIALS to the service-account key file (kept outside the project),\n' +
      'or set FIRESTORE_EMULATOR_HOST (127.0.0.1:8080) for the emulators.',
  );
  process.exit(1);
}
initializeApp(onEmulator ? { projectId: PROJECT_ID } : { credential: applicationDefault(), projectId: PROJECT_ID });
const db = getFirestore();

const round2 = (n) => Math.round(n * 100) / 100;
const add = (map, key, n = 1) => (map[key] = (map[key] ?? 0) + n);

try {
  const stats = { completedPickups: 0, rescued: {}, byFoodType: {}, byDay: {}, areas: {}, donors: 0, receivers: 0 };

  const reservations = await db.collection('reservations').where('status', '==', 'completed').get();
  for (const doc of reservations.docs) {
    const r = doc.data();
    const { unit, quantity } = r.donation ?? {};
    if (!UNITS.includes(unit) || typeof quantity !== 'number') continue;
    stats.completedPickups++;
    const u = (stats.rescued[unit] ??= { quantity: 0, pickups: 0 });
    u.quantity = round2(u.quantity + quantity);
    u.pickups++;
    const at = r.completedAt?.toMillis?.() ?? r.updatedAt?.toMillis?.();
    if (at) add(stats.byDay, String(Math.floor((at + CAIRO) / DAY)));
  }

  const donations = await db.collection('donations').get();
  for (const doc of donations.docs) {
    const d = doc.data();
    if (d.status === 'removed' || typeof d.foodType !== 'string') continue;
    add(stats.byFoodType, d.foodType);
    if (typeof d.geohash === 'string' && d.geohash.length >= 5) add(stats.areas, d.geohash.slice(0, 5));
  }

  const users = await db.collection('users').get();
  for (const doc of users.docs) {
    const u = doc.data();
    if (u.status === 'suspended') continue;
    if (u.role === 'donor') stats.donors++;
    if (u.role === 'receiver') stats.receivers++;
  }

  console.log(JSON.stringify(stats, null, 2));
  if (write) {
    // A full replace (not merge): old keys that are no longer true disappear.
    await db.doc('stats/impact').set({ ...stats, event: { kind: 'rebuild', id: new Date().toISOString(), day: null, area: null } });
    console.log(`Wrote stats/impact${onEmulator ? ' [emulator]' : ''}.`);
  } else {
    console.log('Nothing written. Run again with --write to save it.');
  }
  process.exit(0);
} catch (error) {
  console.error(error.message);
  process.exit(1);
}
