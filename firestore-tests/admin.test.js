// Security rules tests for admin actions (docs/data-model.md, 11.1 and the website's lib/admin.ts).
// Admin powers come ONLY from the custom claim `admin: true` (set by scripts/admin/set-admin.mjs).
//   * suspend / activate someone else (never yourself) -> users.test.js and below
//   * remove an inappropriate donation: status "removed", its active reservation cancelled
//     by the admin, the donor (and that receiver) notified, all in one write
//   * counters (count queries over every user, donation and reservation)
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import assert from 'node:assert/strict';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  doc,
  GeoPoint,
  getCountFromServer,
  getDoc,
  query,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-food-rescue',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});

after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await seed();
});

// admin1: the admin (claim). alice: donor. bob: receiver.
// mallory: a donor whose DOCUMENT says role "admin" (no claim): she must get no powers.
const NAMES = { admin1: 'Admin', alice: 'Alice', bob: 'Bob', mallory: 'Mallory' };
const as = (uid) =>
  env.authenticatedContext(uid, {
    email: `${uid}@example.com`, email_verified: true, ...(uid === 'admin1' ? { admin: true } : {}),
  }).firestore();

const HOUR = 3600 * 1000;
const at = (hours) => Timestamp.fromMillis(Date.now() + hours * HOUR);

const D = {
  donorId: 'alice', donorName: 'Alice', foodType: 'bakery', description: 'Fresh bread from today',
  quantity: 5, unit: 'bags', expiryTime: at(6), pickupStart: at(1), pickupEnd: at(3),
  address: '12 Nile St, Zamalek', location: new GeoPoint(30.06, 31.22), geohash: 'stq4s3x1m',
};
const snapshotOf = (d) => ({
  foodType: d.foodType, description: d.description, quantity: d.quantity, unit: d.unit,
  imageUrl: null, address: d.address, location: d.location,
  pickupStart: d.pickupStart, pickupEnd: d.pickupEnd, expiryTime: d.expiryTime,
});
const PARAMS = { foodType: 'bakery', quantity: 5, unit: 'bags' };

// d1: available. d2: reserved by bob (r2, pending). d3: already removed.
async function seed() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    for (const [uid, role] of [['admin1', 'admin'], ['alice', 'donor'], ['bob', 'receiver'], ['mallory', 'admin']]) {
      await setDoc(doc(db, `users/${uid}`), {
        name: NAMES[uid], role, status: 'active', ratingTotal: 0, ratingCount: 0, createdAt: Timestamp.now(),
      });
      await setDoc(doc(db, `users/${uid}/private/profile`), { email: `${uid}@example.com`, updatedAt: Timestamp.now() });
    }
    const base = { ...D, createdAt: Timestamp.now(), updatedAt: Timestamp.now() };
    await setDoc(doc(db, 'donations/d1'), { ...base, status: 'available', activeReservationId: null });
    await setDoc(doc(db, 'donations/d2'), { ...base, status: 'reserved', activeReservationId: 'r2' });
    await setDoc(doc(db, 'donations/d3'), { ...base, status: 'removed', activeReservationId: null });
    await setDoc(doc(db, 'reservations/r2'), {
      donationId: 'd2', donorId: 'alice', receiverId: 'bob', donorName: 'Alice', receiverName: 'Bob',
      donation: snapshotOf(D), status: 'pending', cancelledBy: null, reservedAt: Timestamp.now(),
      confirmedAt: null, completedAt: null, cancelledAt: null, reviewed: false,
    });
  });
}

const notice = (type, to, { did, rid = null }) => ({
  userId: to, fromUserId: null, type, params: PARAMS, reservationId: rid, donationId: did,
  isRead: false, createdAt: serverTimestamp(),
});

/** What the admin's app sends to remove a donation (website: removeDonation). */
function remove(uid = 'admin1', { did = 'd1', rid = null, skip = [], donorNotice = {} } = {}) {
  const db = as(uid);
  const b = writeBatch(db);
  b.update(doc(db, `donations/${did}`), { status: 'removed', activeReservationId: null, updatedAt: serverTimestamp() });
  if (rid && !skip.includes('reservation')) {
    b.update(doc(db, `reservations/${rid}`), {
      status: 'cancelled', cancelledBy: 'admin', cancelledAt: serverTimestamp(),
    });
  }
  if (rid && !skip.includes('receiverNotice')) {
    b.set(doc(db, `notifications/${rid}_reservation_removed`), notice('reservation_removed', 'bob', { did, rid }));
  }
  if (!skip.includes('donorNotice')) {
    b.set(doc(db, `notifications/${did}_donation_removed`), {
      ...notice('donation_removed', 'alice', { did }), ...donorNotice,
    });
  }
  return b.commit();
}

async function readDoc(path) {
  let data;
  await env.withSecurityRulesDisabled(async (ctx) => {
    data = (await getDoc(doc(ctx.firestore(), path))).data();
  });
  return data;
}

describe('admin: remove an inappropriate donation', () => {
  test('removes an available donation and notifies the donor', async () => {
    await assertSucceeds(remove());
    assert.equal((await readDoc('donations/d1')).status, 'removed');
    assert.equal((await readDoc('notifications/d1_donation_removed')).userId, 'alice');
  });

  test('a reserved one: its reservation is cancelled by the admin and both people are told', async () => {
    await assertSucceeds(remove('admin1', { did: 'd2', rid: 'r2' }));
    const r = await readDoc('reservations/r2');
    assert.equal(r.status, 'cancelled');
    assert.equal(r.cancelledBy, 'admin');
    assert.equal((await readDoc('notifications/r2_reservation_removed')).userId, 'bob');
  });

  test('the donor must be notified', async () => {
    await assertFails(remove('admin1', { skip: ['donorNotice'] }));
  });

  test('a reserved donation can not be removed while its reservation stays active', async () => {
    await assertFails(remove('admin1', { did: 'd2', rid: 'r2', skip: ['reservation', 'receiverNotice'] }));
  });

  test('the notification must match the donation (no invented text)', async () => {
    await assertFails(remove('admin1', { donorNotice: { params: { ...PARAMS, quantity: 500 } } }));
    await assertFails(remove('admin1', { donorNotice: { userId: 'bob' } }));
  });

  test('a removed donation can not be removed again', async () => {
    await assertFails(remove('admin1', { did: 'd3' }));
  });
});

describe('non-admins calling admin actions', () => {
  test('the donor herself, a receiver, and "admin" in the document without the claim: all refused', async () => {
    for (const uid of ['alice', 'bob', 'mallory']) {
      await assertFails(remove(uid));
    }
  });

  test('nobody else can send admin notices', async () => {
    const db = as('bob');
    await assertFails(setDoc(doc(db, 'notifications/d1_donation_removed'), notice('donation_removed', 'alice', { did: 'd1' })));
  });

  test('suspending someone needs the claim', async () => {
    await assertFails(updateDoc(doc(as('mallory'), 'users/alice'), { status: 'suspended' }));
    await assertFails(updateDoc(doc(as('bob'), 'users/alice'), { status: 'suspended' }));
  });

  test('only admins can count everything (the admin counters)', async () => {
    const reservations = (db) => query(collection(db, 'reservations'), where('status', '==', 'pending'));
    await assertSucceeds(getCountFromServer(reservations(as('admin1'))));
    await assertFails(getCountFromServer(reservations(as('alice'))));
    // users and donations are public to signed-in users anyway
    await assertSucceeds(getCountFromServer(query(collection(as('admin1'), 'users'), where('role', '==', 'donor'))));
  });

  test("only admins can read other people's private profile (email)", async () => {
    await assertSucceeds(getDoc(doc(as('admin1'), 'users/bob/private/profile')));
    await assertFails(getDoc(doc(as('mallory'), 'users/bob/private/profile')));
  });
});

describe('suspend, then the suspended user is blocked', () => {
  const newDonation = () => ({
    ...D, status: 'available', activeReservationId: null, createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
  });

  test('a suspended donor can no longer post, edit or act; after re-activation they can again', async () => {
    const alice = as('alice');
    await assertSucceeds(setDoc(doc(alice, 'donations/before'), newDonation()));

    await assertSucceeds(updateDoc(doc(as('admin1'), 'users/alice'), { status: 'suspended' }));
    await assertFails(setDoc(doc(alice, 'donations/during'), newDonation()));
    await assertFails(updateDoc(doc(alice, 'donations/before'), { description: 'Changed text', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(alice, 'users/alice'), { name: 'Alicia' }));

    await assertSucceeds(updateDoc(doc(as('admin1'), 'users/alice'), { status: 'active' }));
    await assertSucceeds(setDoc(doc(alice, 'donations/after'), newDonation()));
  });

  test('a suspended receiver can no longer cancel or act on a reservation', async () => {
    await assertSucceeds(updateDoc(doc(as('admin1'), 'users/bob'), { status: 'suspended' }));
    const db = as('bob');
    const b = writeBatch(db);
    b.update(doc(db, 'reservations/r2'), { status: 'cancelled', cancelledBy: 'receiver', cancelledAt: serverTimestamp() });
    b.update(doc(db, 'donations/d2'), { status: 'available', activeReservationId: null, updatedAt: serverTimestamp() });
    await assertFails(b.commit());
  });
});
