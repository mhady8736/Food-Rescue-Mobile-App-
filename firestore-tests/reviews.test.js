// Security rules tests for reviews (docs/data-model.md, sections 5 and 11.2).
// Website rule (lib/reviews.ts): the receiver rates the donor 1-5 stars (optional comment up
// to 300 characters), once, after a COMPLETED pickup. The app sends ONE batch: the review,
// the donor's ratingTotal/ratingCount, the reservation's `reviewed` flag and a notification.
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
  increment,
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

// alice: donor. bob, carl: receivers. uma: receiver without a confirmed email. sam: suspended.
const NAMES = { alice: 'Alice', bob: 'Bob', carl: 'Carl', uma: 'Uma', sam: 'Sam' };
const as = (uid, verified = true) =>
  env.authenticatedContext(uid, { email: `${uid}@example.com`, email_verified: verified }).firestore();

const HOUR = 3600 * 1000;
const at = (hours) => Timestamp.fromMillis(Date.now() + hours * HOUR);

const D = {
  donorId: 'alice', donorName: 'Alice', foodType: 'bakery', description: 'Fresh bread from today',
  quantity: 5, unit: 'bags', expiryTime: at(6), pickupStart: at(1), pickupEnd: at(3),
  address: '12 Nile St, Zamalek', location: new GeoPoint(30.06, 31.22), geohash: 'stq4s3x1m',
  activeReservationId: null, createdAt: Timestamp.now(), updatedAt: Timestamp.now(),
};
const snapshotOf = (d) => ({
  foodType: d.foodType, description: d.description, quantity: d.quantity, unit: d.unit,
  imageUrl: null, address: d.address, location: d.location,
  pickupStart: d.pickupStart, pickupEnd: d.pickupEnd, expiryTime: d.expiryTime,
});

// r1: bob picked up d1 (completed). r2: bob's confirmed (not picked up yet) reservation of d2.
// r3: carl picked up d3. r4: uma picked up d4. r5: sam picked up d5 (sam is suspended now).
const RESERVATIONS = {
  r1: ['bob', 'd1', 'completed'], r2: ['bob', 'd2', 'confirmed'], r3: ['carl', 'd3', 'completed'],
  r4: ['uma', 'd4', 'completed'], r5: ['sam', 'd5', 'completed'],
};

async function seed() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    for (const [uid, role] of [['alice', 'donor'], ['bob', 'receiver'], ['carl', 'receiver'],
      ['uma', 'receiver'], ['sam', 'receiver']]) {
      await setDoc(doc(db, `users/${uid}`), {
        name: NAMES[uid], role, status: uid === 'sam' ? 'suspended' : 'active',
        ratingTotal: 0, ratingCount: 0, createdAt: Timestamp.now(),
      });
    }
    for (const [rid, [receiver, did, status]] of Object.entries(RESERVATIONS)) {
      const done = status === 'completed';
      await setDoc(doc(db, `donations/${did}`), {
        ...D, status: done ? 'completed' : 'reserved', activeReservationId: done ? null : rid,
      });
      await setDoc(doc(db, `reservations/${rid}`), {
        donationId: did, donorId: 'alice', receiverId: receiver, donorName: 'Alice',
        receiverName: NAMES[receiver], donation: snapshotOf(D), status, cancelledBy: null,
        reservedAt: Timestamp.now(), confirmedAt: Timestamp.now(),
        completedAt: done ? Timestamp.now() : null, cancelledAt: null, reviewed: false,
      });
    }
  });
}

/** The receiver's batch: review + donor numbers + reviewed flag + notification. */
function rate(uid = 'bob', {
  rid = 'r1', rating = 4, comment = 'Lovely bread, thank you!', skip = [], verified = true,
  review = {}, user = {}, reservation = {}, notification = {},
} = {}) {
  const db = as(uid, verified);
  const did = RESERVATIONS[rid]?.[1] ?? 'd1';
  const b = writeBatch(db);
  if (!skip.includes('review')) {
    b.set(doc(db, `reviews/${rid}`), {
      reservationId: rid, donationId: did, reviewerId: uid, reviewerName: NAMES[uid], revieweeId: 'alice',
      donationDescription: D.description, rating, comment, createdAt: serverTimestamp(), ...review,
    });
  }
  if (!skip.includes('user')) {
    b.update(doc(db, 'users/alice'), {
      ratingTotal: increment(rating), ratingCount: increment(1), lastReviewId: rid, ...user,
    });
  }
  if (!skip.includes('reservation')) {
    b.update(doc(db, `reservations/${rid}`), { reviewed: true, ...reservation });
  }
  if (!skip.includes('notification')) {
    b.set(doc(db, `notifications/${rid}_review_received`), {
      userId: 'alice', fromUserId: uid, type: 'review_received',
      params: { name: NAMES[uid], foodType: 'bakery', quantity: 5, unit: 'bags', rating },
      reservationId: rid, donationId: did, isRead: false, createdAt: serverTimestamp(), ...notification,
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

describe('rating a completed pickup', () => {
  test('the receiver rates the donor: review, numbers, flag and notification together', async () => {
    await assertSucceeds(rate('bob', { rating: 4 }));
    const alice = await readDoc('users/alice');
    assert.equal(alice.ratingTotal, 4);
    assert.equal(alice.ratingCount, 1);
    assert.equal(alice.lastReviewId, 'r1');
    assert.equal((await readDoc('reservations/r1')).reviewed, true);
    assert.equal((await readDoc('notifications/r1_review_received')).params.rating, 4);
  });

  test('the comment is optional', async () => {
    await assertSucceeds(rate('bob', { comment: null }));
  });

  test('two receivers rating the same donor at once are both counted', async () => {
    await Promise.all([
      assertSucceeds(rate('bob', { rid: 'r1', rating: 5 })),
      assertSucceeds(rate('carl', { rid: 'r3', rating: 2 })),
    ]);
    const alice = await readDoc('users/alice');
    assert.equal(alice.ratingTotal, 7);
    assert.equal(alice.ratingCount, 2);
  });
});

describe('what is refused', () => {
  test('rating the same pickup twice', async () => {
    await assertSucceeds(rate('bob', { rating: 5 }));
    await assertFails(rate('bob', { rating: 1 }));
    // even when the app "forgets" that it already set the flag
    await assertFails(rate('bob', { rating: 1, skip: ['reservation'] }));
    assert.equal((await readDoc('users/alice')).ratingCount, 1);
  });

  test('rating before the pickup is completed', async () => {
    await assertFails(rate('bob', { rid: 'r2' }));
  });

  test('fake numbers: the counters must go up by exactly this review', async () => {
    // review says 1 star, the counter gets +5
    await assertFails(rate('bob', { rating: 1, user: { ratingTotal: increment(5) } }));
    // counted twice
    await assertFails(rate('bob', { user: { ratingCount: increment(2) } }));
    // or not counted at all
    await assertFails(rate('bob', { skip: ['user'] }));
  });

  test('stars must be a whole number from 1 to 5', async () => {
    for (const rating of [0, 6, -1, 3.5]) {
      await assertFails(rate('bob', { rating }));
    }
    await assertFails(rate('bob', { review: { rating: '5' }, user: { ratingTotal: increment(5) } }));
  });

  test('the comment is at most 300 characters', async () => {
    await assertFails(rate('bob', { comment: 'x'.repeat(301) }));
    await assertSucceeds(rate('bob', { comment: 'x'.repeat(300) }));
  });

  test('only the receiver of that pickup can rate it', async () => {
    await assertFails(rate('carl', { rid: 'r1' })); // a stranger
    await assertFails(rate('alice', { rid: 'r1' })); // the donor rating herself
  });

  test('the review must be true to the reservation', async () => {
    await assertFails(rate('bob', { review: { reviewerName: 'Someone famous' } }));
    await assertFails(rate('bob', { review: { revieweeId: 'carl' } }));
    await assertFails(rate('bob', { review: { donationDescription: 'Caviar' } }));
    await assertFails(rate('bob', { review: { extra: true } }));
  });

  test('every part of the batch is needed', async () => {
    for (const part of ['review', 'reservation', 'notification']) {
      await assertFails(rate('bob', { skip: [part] }));
    }
  });

  test('the notification can not lie about the stars or go to someone else', async () => {
    await assertFails(rate('bob', {
      rating: 2,
      notification: { params: { name: 'Bob', foodType: 'bakery', quantity: 5, unit: 'bags', rating: 5 } },
    }));
    await assertFails(rate('bob', { notification: { userId: 'carl' } }));
  });

  test('unconfirmed or suspended receivers can not rate', async () => {
    await assertFails(rate('uma', { rid: 'r4', verified: false }));
    await assertFails(rate('sam', { rid: 'r5' }));
  });
});

describe('reading reviews', () => {
  test('any signed-in user can read them (public profile); nobody can change or delete them', async () => {
    await assertSucceeds(rate('bob', { rating: 4 }));
    const carl = as('carl');
    await assertSucceeds(getDocs(query(collection(carl, 'reviews'), where('revieweeId', '==', 'alice'))));
    await assertFails(updateDoc(doc(as('bob'), 'reviews/r1'), { rating: 5 }));
    await assertFails(deleteDoc(doc(as('bob'), 'reviews/r1')));
    await assertFails(deleteDoc(doc(as('alice'), 'reviews/r1')));
  });

  test('logged-out visitors can not read them', async () => {
    await assertSucceeds(rate('bob'));
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'reviews/r1')));
  });

  test('a review can not be written alone, outside the batch', async () => {
    await assertFails(setDoc(doc(as('bob'), 'reviews/r1'), {
      reservationId: 'r1', donationId: 'd1', reviewerId: 'bob', reviewerName: 'Bob', revieweeId: 'alice',
      donationDescription: D.description, rating: 5, comment: null, createdAt: serverTimestamp(),
    }));
  });
});
