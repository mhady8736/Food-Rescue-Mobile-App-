// Security rules tests for reservations, their contact cards, and notifications.
// Same flow as the website (lib/reservations.ts), written by the app in one write per step:
//   reserve (receiver) -> pending, confirm (donor), complete (donor), cancel (either side).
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
  deleteDoc,
  doc,
  GeoPoint,
  getDoc,
  getDocs,
  query,
  runTransaction,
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
  await seedPeople();
  await seedDonation();
});

// ---------- people ----------
// alice: donor. bob, carl: receivers. dora: another donor (a stranger to the reservation).
// uma: receiver without a confirmed email. sam: suspended receiver.
const PHONES = { alice: '+20 100 000 0001', bob: '+20 100 000 0002' };
const NAMES = { alice: 'Alice', bob: 'Bob', carl: 'Carl', dora: 'Dora', uma: 'Uma', sam: 'Sam' };

const as = (uid, verified = true) =>
  env.authenticatedContext(uid, { email: `${uid}@example.com`, email_verified: verified }).firestore();

async function seedPeople() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const people = [
      ['alice', 'donor'], ['bob', 'receiver'], ['carl', 'receiver'], ['dora', 'donor'],
      ['uma', 'receiver'], ['sam', 'receiver', 'suspended'],
    ];
    for (const [uid, role, status = 'active'] of people) {
      await setDoc(doc(db, `users/${uid}`), {
        name: NAMES[uid], role, status, ratingTotal: 0, ratingCount: 0, createdAt: Timestamp.now(),
      });
      // carl has no phone on his profile.
      await setDoc(doc(db, `users/${uid}/private/profile`), {
        email: `${uid}@example.com`,
        ...(PHONES[uid] ? { phone: PHONES[uid] } : {}),
        updatedAt: Timestamp.now(),
      });
    }
  });
}

// ---------- the donation ----------
const HOUR = 3600 * 1000;
const at = (hours) => Timestamp.fromMillis(Date.now() + hours * HOUR);

let D; // the donation as stored, so the tests can build the exact snapshot

async function seedDonation(over = {}, id = 'd1') {
  D = {
    donorId: 'alice', donorName: 'Alice', foodType: 'bakery', description: 'Fresh bread from today',
    quantity: 5, unit: 'bags', expiryTime: at(6), pickupStart: at(1), pickupEnd: at(3),
    address: '12 Nile St, Zamalek', location: new GeoPoint(30.06, 31.22), geohash: 'stq4s3x1m',
    status: 'available', activeReservationId: null, createdAt: Timestamp.now(), updatedAt: Timestamp.now(),
    ...over,
  };
  await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), `donations/${id}`), D));
}

const snapshotOf = (d) => ({
  foodType: d.foodType, description: d.description, quantity: d.quantity, unit: d.unit,
  imageUrl: d.imageUrl ?? null, address: d.address, location: d.location,
  pickupStart: d.pickupStart, pickupEnd: d.pickupEnd, expiryTime: d.expiryTime,
});

const params = (name) => ({ name, foodType: 'bakery', quantity: 5, unit: 'bags' });

const note = (rid, type, from, to, over = {}) => ({
  userId: to, fromUserId: from, type, params: params(NAMES[from]), reservationId: rid,
  donationId: 'd1', isRead: false, createdAt: serverTimestamp(), ...over,
});

// ---------- the writes the app does ----------

/** Reserve: reservation + donation + my contact card + notification + throttle, in one batch. */
function reserve(uid, { rid = 'r1', did = 'd1', skip = [], reservation = {}, notification = {}, verified = true } = {}) {
  const db = as(uid, verified);
  const b = writeBatch(db);
  if (!skip.includes('reservation')) {
    b.set(doc(db, `reservations/${rid}`), {
      donationId: did, donorId: 'alice', receiverId: uid, donorName: 'Alice', receiverName: NAMES[uid],
      donation: snapshotOf(D), status: 'pending', cancelledBy: null, reservedAt: serverTimestamp(),
      confirmedAt: null, completedAt: null, cancelledAt: null, reviewed: false, ...reservation,
    });
  }
  if (!skip.includes('donation')) {
    b.update(doc(db, `donations/${did}`), {
      status: 'reserved', activeReservationId: rid, updatedAt: serverTimestamp(),
    });
  }
  if (!skip.includes('contact')) {
    b.set(doc(db, `reservations/${rid}/contacts/${uid}`), { name: NAMES[uid], phone: PHONES[uid] ?? null });
  }
  if (!skip.includes('notification')) {
    b.set(doc(db, `notifications/${rid}_reservation_created`), {
      ...note(rid, 'reservation_created', uid, 'alice'), donationId: did, ...notification,
    });
  }
  if (!skip.includes('limits')) {
    b.set(doc(db, `users/${uid}/private/limits`), { lastReserveAt: serverTimestamp() });
  }
  return b.commit();
}

/** Puts a reservation in a given state without the rules (donation reserved by it). */
async function seedReservation(status, { receiver = 'bob', rid = 'r1', donation = {} } = {}) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `reservations/${rid}`), {
      donationId: 'd1', donorId: 'alice', receiverId: receiver, donorName: 'Alice',
      receiverName: NAMES[receiver], donation: snapshotOf(D), status, cancelledBy: null,
      reservedAt: Timestamp.now(), confirmedAt: status === 'pending' ? null : Timestamp.now(),
      completedAt: null, cancelledAt: null, reviewed: false,
    });
    await setDoc(doc(db, `reservations/${rid}/contacts/${receiver}`), {
      name: NAMES[receiver], phone: PHONES[receiver] ?? null,
    });
    await updateDoc(doc(db, 'donations/d1'), {
      status: 'reserved', activeReservationId: rid, ...donation,
    });
  });
}

function confirm(uid = 'alice', { rid = 'r1', skip = [], other = 'bob' } = {}) {
  const db = as(uid);
  const b = writeBatch(db);
  b.update(doc(db, `reservations/${rid}`), { status: 'confirmed', confirmedAt: serverTimestamp() });
  if (!skip.includes('contact')) {
    b.set(doc(db, `reservations/${rid}/contacts/${uid}`), { name: NAMES[uid], phone: PHONES[uid] ?? null });
  }
  if (!skip.includes('notification')) {
    b.set(doc(db, `notifications/${rid}_reservation_confirmed`), note(rid, 'reservation_confirmed', uid, other));
  }
  return b.commit();
}

function complete(uid = 'alice', { rid = 'r1', skip = [] } = {}) {
  const db = as(uid);
  const b = writeBatch(db);
  b.update(doc(db, `reservations/${rid}`), { status: 'completed', completedAt: serverTimestamp() });
  if (!skip.includes('donation')) {
    b.update(doc(db, 'donations/d1'), {
      status: 'completed', activeReservationId: null, updatedAt: serverTimestamp(),
    });
  }
  if (!skip.includes('notification')) {
    b.set(doc(db, `notifications/${rid}_reservation_completed`), note(rid, 'reservation_completed', uid, 'bob'));
  }
  return b.commit();
}

function cancel(uid, { rid = 'r1', by, donationStatus = 'available', to, skip = [] } = {}) {
  const db = as(uid);
  const side = by ?? (uid === 'alice' ? 'donor' : 'receiver');
  const b = writeBatch(db);
  b.update(doc(db, `reservations/${rid}`), {
    status: 'cancelled', cancelledBy: side, cancelledAt: serverTimestamp(),
  });
  if (!skip.includes('donation')) {
    b.update(doc(db, 'donations/d1'), {
      status: donationStatus, activeReservationId: null, updatedAt: serverTimestamp(),
    });
  }
  if (!skip.includes('notification')) {
    const other = to ?? (uid === 'alice' ? 'bob' : 'alice');
    b.set(doc(db, `notifications/${rid}_reservation_cancelled`), note(rid, 'reservation_cancelled', uid, other));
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

// ---------- reserve ----------
describe('reservations: reserve', () => {
  test('a verified receiver reserves: reservation, donation, contact, notification and throttle together', async () => {
    await assertSucceeds(reserve('bob'));
    const d = await readDoc('donations/d1');
    assert.equal(d.status, 'reserved');
    assert.equal(d.activeReservationId, 'r1');
    assert.equal((await readDoc('notifications/r1_reservation_created')).userId, 'alice');
  });

  test('a receiver without a phone reserves too (phone null)', async () => {
    await assertSucceeds(reserve('carl'));
  });

  test('double booking: a second receiver is refused', async () => {
    await assertSucceeds(reserve('bob'));
    await assertFails(reserve('carl', { rid: 'r2' }));
  });

  test('two receivers at the same moment: exactly one wins', async () => {
    const attempt = (uid, rid) => {
      const db = as(uid);
      return runTransaction(db, async (tx) => {
      const snap = await tx.get(doc(db, 'donations/d1'));
      if (snap.data().status !== 'available') throw new Error('taken');
      tx.set(doc(db, `reservations/${rid}`), {
        donationId: 'd1', donorId: 'alice', receiverId: uid, donorName: 'Alice', receiverName: NAMES[uid],
        donation: snapshotOf(D), status: 'pending', cancelledBy: null, reservedAt: serverTimestamp(),
        confirmedAt: null, completedAt: null, cancelledAt: null, reviewed: false,
      });
      tx.update(doc(db, 'donations/d1'), { status: 'reserved', activeReservationId: rid, updatedAt: serverTimestamp() });
      tx.set(doc(db, `users/${uid}/private/limits`), { lastReserveAt: serverTimestamp() });
      });
    };
    const results = await Promise.allSettled([attempt('bob', 'rb'), attempt('carl', 'rc')]);
    assert.equal(results.filter((r) => r.status === 'fulfilled').length, 1);
    const d = await readDoc('donations/d1');
    assert.ok(['rb', 'rc'].includes(d.activeReservationId));
  });

  test('the same receiver cannot reserve it twice', async () => {
    await assertSucceeds(reserve('bob'));
    await assertFails(reserve('bob', { rid: 'r2' }));
  });

  test('wrong role: a donor cannot reserve', async () => {
    await assertFails(reserve('dora'));
  });

  test('a receiver without a confirmed email cannot', async () => {
    await assertFails(reserve('uma', { verified: false }));
  });

  test('a suspended receiver cannot', async () => {
    await assertFails(reserve('sam'));
  });

  test('an expired donation cannot be reserved (server clock)', async () => {
    await seedDonation({ expiryTime: at(-1), pickupStart: at(-3), pickupEnd: at(-2) });
    await assertFails(reserve('bob'));
  });

  test('the snapshot must match the real donation', async () => {
    await assertFails(reserve('bob', { reservation: { donation: { ...snapshotOf(D), quantity: 500 } } }));
  });

  test('cannot reserve in someone else\'s name, or start as confirmed', async () => {
    await assertFails(reserve('bob', { reservation: { receiverId: 'carl' } }));
    await assertFails(reserve('bob', { reservation: { status: 'confirmed' } }));
  });

  test('the reservation and the donation cannot change alone', async () => {
    await assertFails(reserve('bob', { skip: ['donation'] }));
    await assertFails(reserve('bob', { skip: ['reservation', 'contact', 'notification'] }));
  });

  test('throttle: a second reservation within a minute is refused', async () => {
    await assertSucceeds(reserve('bob'));
    await seedDonation({}, 'd2');
    await assertFails(reserve('bob', { rid: 'r2', did: 'd2' }));
  });

  test('throttle: after a minute it works again', async () => {
    await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'users/bob/private/limits'), {
      lastReserveAt: Timestamp.fromMillis(Date.now() - 2 * 60 * 1000),
    }));
    await assertSucceeds(reserve('bob'));
  });

  test('throttle: skipping the throttle write is refused', async () => {
    await assertFails(reserve('bob', { skip: ['limits'] }));
  });

  test('throttle: nobody can move their time back or delete it', async () => {
    await assertSucceeds(reserve('bob'));
    const db = as('bob');
    await assertFails(setDoc(doc(db, 'users/bob/private/limits'), { lastReserveAt: Timestamp.fromMillis(0) }));
    await assertFails(deleteDoc(doc(db, 'users/bob/private/limits')));
  });
});

describe('reservations: who can read them', () => {
  test('the receiver and the donor can; a stranger cannot', async () => {
    await seedReservation('pending');
    await assertSucceeds(getDoc(doc(as('bob'), 'reservations/r1')));
    await assertSucceeds(getDoc(doc(as('alice'), 'reservations/r1')));
    await assertFails(getDoc(doc(as('dora'), 'reservations/r1')));
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'reservations/r1')));
  });

  test('each side lists its own reservations', async () => {
    await seedReservation('pending');
    await assertSucceeds(getDocs(query(collection(as('bob'), 'reservations'), where('receiverId', '==', 'bob'))));
    await assertSucceeds(getDocs(query(collection(as('alice'), 'reservations'), where('donorId', '==', 'alice'))));
    await assertFails(getDocs(collection(as('bob'), 'reservations')));
  });
});

// ---------- confirm / complete / cancel ----------
describe('reservations: the steps', () => {
  test('the donor confirms (pending -> confirmed)', async () => {
    await seedReservation('pending');
    await assertSucceeds(confirm());
  });

  test('wrong role: the receiver cannot confirm', async () => {
    await seedReservation('pending');
    await assertFails(confirm('bob', { other: 'alice' }));
  });

  test('another donor cannot confirm it', async () => {
    await seedReservation('pending');
    await assertFails(confirm('dora'));
  });

  test('wrong transition: confirming twice, or completing a pending one, is refused', async () => {
    await seedReservation('confirmed');
    await assertFails(confirm('alice', { skip: ['notification', 'contact'] }));
    await seedReservation('pending');
    await assertFails(complete());
  });

  test('the donor marks it picked up: reservation and donation completed', async () => {
    await seedReservation('confirmed');
    await assertSucceeds(complete());
    assert.equal((await readDoc('donations/d1')).status, 'completed');
  });

  test('completing without completing the donation is refused', async () => {
    await seedReservation('confirmed');
    await assertFails(complete('alice', { skip: ['donation'] }));
  });

  test('the receiver cannot mark it picked up', async () => {
    await seedReservation('confirmed');
    await assertFails(complete('bob'));
  });

  test('the receiver cancels a pending one: the donation is available again', async () => {
    await seedReservation('pending');
    await assertSucceeds(cancel('bob'));
    const d = await readDoc('donations/d1');
    assert.equal(d.status, 'available');
    assert.equal(d.activeReservationId, null);
  });

  test('the donor cancels a confirmed one', async () => {
    await seedReservation('confirmed');
    await assertSucceeds(cancel('alice'));
  });

  test('cancelledBy must be the real side', async () => {
    await seedReservation('pending');
    await assertFails(cancel('bob', { by: 'donor' }));
  });

  test('a stranger cannot cancel', async () => {
    await seedReservation('pending');
    await assertFails(cancel('dora', { by: 'donor', to: 'bob' }));
  });

  test('wrong transition: a completed or cancelled reservation cannot be cancelled', async () => {
    await seedReservation('completed', { donation: { status: 'completed', activeReservationId: null } });
    await assertFails(cancel('bob'));
    await seedReservation('cancelled', { donation: { status: 'available', activeReservationId: null } });
    await assertFails(cancel('bob', { skip: ['donation'] }));
  });

  test('cancelling after expiry puts the donation in "expired", not "available"', async () => {
    await seedDonation({ expiryTime: at(-1), pickupStart: at(-3), pickupEnd: at(-2) });
    await seedReservation('confirmed');
    await assertFails(cancel('bob', { donationStatus: 'available' }));
    await assertSucceeds(cancel('bob', { donationStatus: 'expired' }));
  });

  test('cancelling without freeing the donation is refused', async () => {
    await seedReservation('pending');
    await assertFails(cancel('bob', { skip: ['donation'] }));
  });

  test('nobody edits other fields or deletes a reservation', async () => {
    await seedReservation('pending');
    await assertFails(updateDoc(doc(as('bob'), 'reservations/r1'), { reviewed: true }));
    await assertFails(updateDoc(doc(as('alice'), 'reservations/r1'), { receiverName: 'X' }));
    await assertFails(deleteDoc(doc(as('alice'), 'reservations/r1')));
  });
});

// ---------- contacts (phone privacy) ----------
describe('reservations: phone numbers', () => {
  test('before confirmation the donor cannot read the receiver\'s phone', async () => {
    await seedReservation('pending');
    await assertFails(getDoc(doc(as('alice'), 'reservations/r1/contacts/bob')));
  });

  test('everyone can read their own card', async () => {
    await seedReservation('pending');
    await assertSucceeds(getDoc(doc(as('bob'), 'reservations/r1/contacts/bob')));
  });

  test('after confirmation both sides see each other\'s phone', async () => {
    await seedReservation('pending');
    await assertSucceeds(confirm());
    await assertSucceeds(getDoc(doc(as('alice'), 'reservations/r1/contacts/bob')));
    await assertSucceeds(getDoc(doc(as('bob'), 'reservations/r1/contacts/alice')));
  });

  test('a stranger never sees them', async () => {
    await seedReservation('confirmed');
    await assertFails(getDoc(doc(as('dora'), 'reservations/r1/contacts/bob')));
  });

  test('after a cancel the phones are hidden again', async () => {
    await seedReservation('confirmed');
    await assertSucceeds(cancel('bob'));
    await assertFails(getDoc(doc(as('alice'), 'reservations/r1/contacts/bob')));
  });

  test('the card must carry your real name and the phone from your profile', async () => {
    await seedReservation('pending');
    const db = as('bob');
    await assertFails(setDoc(doc(db, 'reservations/r1/contacts/bob'), { name: 'Bob', phone: '+1 555 0000' }));
    await assertFails(setDoc(doc(db, 'reservations/r1/contacts/bob'), { name: 'Bobby', phone: PHONES.bob }));
    await assertFails(setDoc(doc(db, 'reservations/r1/contacts/alice'), { name: 'Alice', phone: PHONES.alice }));
  });
});

// ---------- notifications ----------
describe('notifications', () => {
  test('a fake notification to another user is refused', async () => {
    // bob reserves for real, but tries to notify dora (not part of it).
    await assertFails(reserve('bob', { notification: { userId: 'dora' } }));
    // dora is no party at all.
    await seedReservation('pending');
    await assertFails(setDoc(doc(as('dora'), 'notifications/r1_reservation_confirmed'),
      note('r1', 'reservation_confirmed', 'dora', 'bob')));
  });

  test('a notification without its event in the same write is refused', async () => {
    await seedReservation('pending');
    await assertFails(setDoc(doc(as('alice'), 'notifications/r1_reservation_confirmed'),
      note('r1', 'reservation_confirmed', 'alice', 'bob')));
  });

  test('no notifying yourself', async () => {
    await assertFails(reserve('bob', { notification: { userId: 'bob' } }));
  });

  test('the text values must come from the real documents', async () => {
    await assertFails(reserve('bob', {
      notification: { params: { ...params('Bob'), name: 'The admins' } },
    }));
    await assertFails(reserve('bob', { notification: { params: { ...params('Bob'), quantity: 999 } } }));
  });

  test('the id must be {reservationId}_{type}', async () => {
    const db = as('bob');
    const b = writeBatch(db);
    b.set(doc(db, 'reservations/r1'), {
      donationId: 'd1', donorId: 'alice', receiverId: 'bob', donorName: 'Alice', receiverName: 'Bob',
      donation: snapshotOf(D), status: 'pending', cancelledBy: null, reservedAt: serverTimestamp(),
      confirmedAt: null, completedAt: null, cancelledAt: null, reviewed: false,
    });
    b.update(doc(db, 'donations/d1'), { status: 'reserved', activeReservationId: 'r1', updatedAt: serverTimestamp() });
    b.set(doc(db, 'users/bob/private/limits'), { lastReserveAt: serverTimestamp() });
    b.set(doc(db, 'notifications/anything'), note('r1', 'reservation_created', 'bob', 'alice'));
    await assertFails(b.commit());
  });

  test('each event notifies only once', async () => {
    await assertSucceeds(reserve('bob'));
    await assertFails(setDoc(doc(as('bob'), 'notifications/r1_reservation_created'),
      note('r1', 'reservation_created', 'bob', 'alice')));
  });

  test('"new food near you" cannot be sent from the phone (needs Cloud Functions)', async () => {
    await assertFails(setDoc(doc(as('alice'), 'notifications/n1'), {
      userId: 'bob', fromUserId: 'alice', type: 'donation_nearby', params: params('Alice'),
      reservationId: null, donationId: 'd1', isRead: false, createdAt: serverTimestamp(),
    }));
  });

  test('the recipient reads, lists, marks read and deletes; nothing else', async () => {
    await assertSucceeds(reserve('bob'));
    const path = 'notifications/r1_reservation_created';
    const alice = as('alice');
    await assertSucceeds(getDoc(doc(alice, path)));
    await assertSucceeds(getDocs(query(collection(alice, 'notifications'), where('userId', '==', 'alice'))));
    await assertFails(updateDoc(doc(alice, path), { isRead: true, type: 'review_received' }));
    await assertSucceeds(updateDoc(doc(alice, path), { isRead: true }));
    await assertFails(updateDoc(doc(alice, path), { isRead: false }));
    await assertSucceeds(deleteDoc(doc(alice, path)));
  });

  test('others cannot read or touch someone\'s notifications', async () => {
    await assertSucceeds(reserve('bob'));
    const path = 'notifications/r1_reservation_created';
    await assertFails(getDoc(doc(as('dora'), path)));
    await assertFails(getDoc(doc(as('bob'), path)));
    await assertFails(updateDoc(doc(as('bob'), path), { isRead: true }));
    await assertFails(getDocs(collection(as('bob'), 'notifications')));
  });

  test('confirm, complete and cancel each notify the other side', async () => {
    await seedReservation('pending');
    await assertSucceeds(confirm());
    await assertSucceeds(complete());
    assert.equal((await readDoc('notifications/r1_reservation_completed')).userId, 'bob');
    await seedReservation('pending', { rid: 'r2' });
    await assertSucceeds(cancel('bob', { rid: 'r2' }));
    assert.equal((await readDoc('notifications/r2_reservation_cancelled')).userId, 'alice');
  });
});
