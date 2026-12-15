// Security rules tests for stats/impact (docs/data-model.md, section 11.6): the public Impact
// page. Everyone may read it; a change must name a real event happening in the same write,
// and the numbers must move by exactly that event.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  deleteDoc,
  doc,
  GeoPoint,
  getDoc,
  increment,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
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

const NAMES = { admin1: 'Admin', alice: 'Alice', bob: 'Bob', carl: 'Carl', nina: 'Nina' };
const as = (uid) =>
  env.authenticatedContext(uid, {
    email: `${uid}@example.com`, email_verified: true, ...(uid === 'admin1' ? { admin: true } : {}),
  }).firestore();

const HOUR = 3600 * 1000;
const at = (hours) => Timestamp.fromMillis(Date.now() + hours * HOUR);
// The day key the app uses: days since 1970 in Cairo standard time (UTC+2).
const dayKey = (ms = Date.now()) => String(Math.floor((ms + 2 * HOUR) / (24 * HOUR)));

const D = {
  donorId: 'alice', donorName: 'Alice', foodType: 'bakery', description: 'Fresh bread from today',
  quantity: 2.5, unit: 'kg', expiryTime: at(6), pickupStart: at(1), pickupEnd: at(3),
  address: '12 Nile St, Zamalek', location: new GeoPoint(30.06, 31.22), geohash: 'stq4s3x1m',
};
const snapshotOf = (d) => ({
  foodType: d.foodType, description: d.description, quantity: d.quantity, unit: d.unit,
  imageUrl: null, address: d.address, location: d.location,
  pickupStart: d.pickupStart, pickupEnd: d.pickupEnd, expiryTime: d.expiryTime,
});

const START = {
  completedPickups: 3, rescued: { kg: { quantity: 10, pickups: 2 }, meals: { quantity: 4, pickups: 1 } },
  byFoodType: { bakery: 4, dairy: 1 }, byDay: {}, areas: { stq4s: 2 }, donors: 2, receivers: 3,
  event: { kind: 'seed', id: 'x' },
};

// d1: reserved by bob, r1 confirmed. d2: available.
async function seed() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const roles = { admin1: 'admin', alice: 'donor', bob: 'receiver', carl: 'receiver' };
    for (const [uid, role] of Object.entries(roles)) {
      await setDoc(doc(db, `users/${uid}`), {
        name: NAMES[uid], role, status: 'active', ratingTotal: 0, ratingCount: 0, createdAt: Timestamp.now(),
      });
    }
    const base = { ...D, createdAt: Timestamp.now(), updatedAt: Timestamp.now() };
    await setDoc(doc(db, 'donations/d1'), { ...base, status: 'reserved', activeReservationId: 'r1' });
    await setDoc(doc(db, 'donations/d2'), { ...base, status: 'available', activeReservationId: null });
    await setDoc(doc(db, 'reservations/r1'), {
      donationId: 'd1', donorId: 'alice', receiverId: 'bob', donorName: 'Alice', receiverName: 'Bob',
      donation: snapshotOf(D), status: 'confirmed', cancelledBy: null, reservedAt: Timestamp.now(),
      confirmedAt: Timestamp.now(), completedAt: null, cancelledAt: null, reviewed: false,
    });
    await setDoc(doc(db, 'stats/impact'), START);
  });
}

const stats = (db) => doc(db, 'stats/impact');

// What the app writes when a pickup is completed (reservation_repository.act).
function completeBatch(db, { stat = {}, day = dayKey(), withStats = true } = {}) {
  const b = writeBatch(db)
    .update(doc(db, 'reservations/r1'), { status: 'completed', completedAt: serverTimestamp() })
    .update(doc(db, 'donations/d1'), { status: 'completed', activeReservationId: null, updatedAt: serverTimestamp() });
  if (withStats) {
    b.set(stats(db), {
      completedPickups: increment(1),
      rescued: { kg: { quantity: increment(2.5), pickups: increment(1) } },
      byDay: { [day]: increment(1) },
      event: { kind: 'complete', id: 'r1', day },
      ...stat,
    }, { merge: true });
  }
  return b.commit();
}

describe('reading', () => {
  test('anyone may read the impact numbers, also when logged out', async () => {
    await assertSucceeds(getDoc(stats(env.unauthenticatedContext().firestore())));
    await assertSucceeds(getDoc(stats(as('bob'))));
  });

  test('a logged-out visitor can not write them', async () => {
    await assertFails(setDoc(stats(env.unauthenticatedContext().firestore()), { donors: 99 }, { merge: true }));
  });

  test('a change without a real event is refused', async () => {
    await assertFails(updateDoc(stats(as('alice')), { donors: increment(1) }));
    await assertFails(updateDoc(stats(as('admin1')), { completedPickups: 1000 }));
  });
});

describe('a completed pickup', () => {
  test('counts once, in its own unit, on today', async () => {
    await assertSucceeds(completeBatch(as('alice')));
    const s = (await getDoc(stats(as('bob')))).data();
    if (s.completedPickups !== 4 || s.rescued.kg.quantity !== 12.5 || s.rescued.kg.pickups !== 3) {
      throw new Error(JSON.stringify(s));
    }
  });

  test('the first event also creates the document', async () => {
    await env.withSecurityRulesDisabled((ctx) => deleteDoc(stats(ctx.firestore())));
    await assertSucceeds(completeBatch(as('alice')));
  });

  test('still works after years of data (big day and area maps)', async () => {
    const byDay = {}, areas = {};
    for (let i = 0; i < 1500; i++) byDay[String(19000 + i)] = 1;
    for (let i = 0; i < 400; i++) areas[`a${String(i).padStart(4, '0')}`] = 1;
    await env.withSecurityRulesDisabled((ctx) => setDoc(stats(ctx.firestore()), { ...START, byDay, areas }));
    await assertSucceeds(completeBatch(as('alice')));
  });

  test('a phone clock a little off around midnight is accepted (one day either way)', async () => {
    await assertSucceeds(completeBatch(as('alice'), { day: dayKey(Date.now() - 20 * HOUR) }));
  });

  test('a day far away is refused', async () => {
    await assertFails(completeBatch(as('alice'), { day: dayKey(Date.now() - 5 * 24 * HOUR) }));
  });

  test('fake numbers are refused', async () => {
    await assertFails(completeBatch(as('alice'), { stat: { completedPickups: increment(2) } }));
    await assertFails(completeBatch(as('alice'), {
      stat: { rescued: { kg: { quantity: increment(100), pickups: increment(1) } } },
    }));
  });

  test('units are never mixed: the quantity goes to the reservation\'s own unit', async () => {
    await assertFails(completeBatch(as('alice'), {
      stat: { rescued: { meals: { quantity: increment(2.5), pickups: increment(1) } } },
    }));
  });

  test('other numbers can not change on the side', async () => {
    await assertFails(completeBatch(as('alice'), { stat: { donors: increment(5) } }));
    await assertFails(completeBatch(as('alice'), { stat: { byFoodType: { dairy: increment(1) } } }));
  });

  test('the same pickup can not be counted twice', async () => {
    await assertSucceeds(completeBatch(as('alice')));
    await assertFails(updateDoc(stats(as('alice')), {
      completedPickups: increment(1),
      'rescued.kg.quantity': increment(2.5),
      'rescued.kg.pickups': increment(1),
      [`byDay.${dayKey()}`]: increment(1),
      event: { kind: 'complete', id: 'r1', day: dayKey() },
    }));
  });

  test('only its donor can count it', async () => {
    await assertFails(updateDoc(stats(as('bob')), {
      completedPickups: increment(1), event: { kind: 'complete', id: 'r1', day: dayKey() },
    }));
  });
});

describe('donations', () => {
  const newDonation = {
    ...D, status: 'available', activeReservationId: null,
    createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
  };
  const post = (db, extra = {}, area = 'stq4s') => writeBatch(db)
    .set(doc(db, 'donations/d9'), newDonation)
    .set(stats(db), {
      byFoodType: { bakery: increment(1) }, areas: { [area]: increment(1) },
      event: { kind: 'post', id: 'd9', area }, ...extra,
    }, { merge: true })
    .commit();

  test('posting adds one to its food type and its area', async () => {
    await assertSucceeds(post(as('alice')));
  });

  test('the area must be where the donation really is', async () => {
    await assertFails(post(as('alice'), {}, 'sv8wr'));
  });

  test('posting can not add to another food type', async () => {
    await assertFails(post(as('alice'), { byFoodType: { dairy: increment(1) } }));
  });

  test('an existing donation can not be counted again', async () => {
    await assertFails(updateDoc(stats(as('alice')), {
      'byFoodType.bakery': increment(1), 'areas.stq4s': increment(1),
      event: { kind: 'post', id: 'd2', area: 'stq4s' },
    }));
  });

  test('deleting takes one away from its food type', async () => {
    const db = as('alice');
    await assertSucceeds(writeBatch(db)
      .delete(doc(db, 'donations/d2'))
      .set(stats(db), { byFoodType: { bakery: increment(-1) }, event: { kind: 'delete', id: 'd2' } }, { merge: true })
      .commit());
  });

  // Regression (found on the emulator): after a completed pickup, `event` holds a `day`.
  // A merge keeps keys it is not given, so the app always writes all four event keys.
  test('the event after a completed pickup still works (all four event keys written)', async () => {
    await assertSucceeds(completeBatch(as('alice')));
    const db = as('alice');
    await assertSucceeds(writeBatch(db)
      .delete(doc(db, 'donations/d2'))
      .set(stats(db), {
        byFoodType: { bakery: increment(-1) }, event: { kind: 'delete', id: 'd2', day: null, area: null },
      }, { merge: true })
      .commit());
    const s = (await getDoc(stats(as('bob')))).data();
    if (s.byFoodType.bakery !== 3 || s.event.day !== null || s.completedPickups !== 4) {
      throw new Error(JSON.stringify(s));
    }
  });

  test('a shorter event would keep the old day, so it is refused', async () => {
    await assertSucceeds(completeBatch(as('alice')));
    const db = as('alice');
    await assertFails(writeBatch(db)
      .delete(doc(db, 'donations/d2'))
      .set(stats(db), { byFoodType: { bakery: increment(-1) }, event: { kind: 'delete', id: 'd2' } }, { merge: true })
      .commit());
  });

  test('a day or area on the wrong kind of event is refused', async () => {
    const db = as('alice');
    await assertFails(writeBatch(db)
      .delete(doc(db, 'donations/d2'))
      .set(stats(db), {
        byFoodType: { bakery: increment(-1) }, event: { kind: 'delete', id: 'd2', day: dayKey(), area: null },
      }, { merge: true })
      .commit());
  });

  test('a delete that does not happen can not lower the numbers', async () => {
    await assertFails(updateDoc(stats(as('alice')), {
      'byFoodType.bakery': increment(-1), event: { kind: 'delete', id: 'd2' },
    }));
  });

  test('changing the food type moves the count', async () => {
    const db = as('alice');
    await assertSucceeds(writeBatch(db)
      .update(doc(db, 'donations/d2'), { foodType: 'dairy', updatedAt: serverTimestamp() })
      .set(stats(db), {
        byFoodType: { bakery: increment(-1), dairy: increment(1) }, event: { kind: 'retype', id: 'd2' },
      }, { merge: true })
      .commit());
  });

  test('an admin removal takes one away', async () => {
    const db = as('admin1');
    await assertSucceeds(writeBatch(db)
      .update(doc(db, 'donations/d2'), { status: 'removed', activeReservationId: null, updatedAt: serverTimestamp() })
      .set(doc(db, 'notifications/d2_donation_removed'), {
        userId: 'alice', fromUserId: null, type: 'donation_removed',
        params: { foodType: 'bakery', quantity: 2.5, unit: 'kg' },
        reservationId: null, donationId: 'd2', isRead: false, createdAt: serverTimestamp(),
      })
      .set(stats(db), { byFoodType: { bakery: increment(-1) }, event: { kind: 'remove', id: 'd2' } }, { merge: true })
      .commit());
  });

  test('a donor can not use "remove" to lower the numbers', async () => {
    await assertFails(updateDoc(stats(as('alice')), {
      'byFoodType.bakery': increment(-1), event: { kind: 'remove', id: 'd2' },
    }));
  });
});

describe('people', () => {
  const join = (uid, role, counter = role === 'donor' ? 'donors' : 'receivers', n = 1) => {
    const db = as(uid);
    return writeBatch(db)
      .set(doc(db, `users/${uid}`), {
        name: NAMES[uid], role, status: 'active', ratingTotal: 0, ratingCount: 0, createdAt: serverTimestamp(),
      })
      .set(stats(db), { [counter]: increment(n), event: { kind: 'join', id: uid } }, { merge: true })
      .commit();
  };

  test('signing up adds one donor or receiver', async () => {
    await assertSucceeds(join('nina', 'donor'));
  });

  test('signing up can not add to the other role or add more than one', async () => {
    await assertFails(join('nina', 'donor', 'receivers'));
    await assertFails(join('nina', 'receiver', 'receivers', 3));
  });

  test('an existing user can not be counted again', async () => {
    await assertFails(updateDoc(stats(as('bob')), { receivers: increment(1), event: { kind: 'join', id: 'bob' } }));
  });

  const setStatus = (db, status, n) => writeBatch(db)
    .update(doc(db, 'users/carl'), { status })
    .set(stats(db), { receivers: increment(n), event: { kind: 'status', id: 'carl' } }, { merge: true })
    .commit();

  test('suspending takes one away, activating adds it back', async () => {
    await assertSucceeds(setStatus(as('admin1'), 'suspended', -1));
    await assertSucceeds(setStatus(as('admin1'), 'active', 1));
  });

  test('suspending must take away exactly one', async () => {
    await assertFails(setStatus(as('admin1'), 'suspended', 1));
  });

  test('a non-admin can not use "status"', async () => {
    await assertFails(updateDoc(stats(as('alice')), { receivers: increment(-1), event: { kind: 'status', id: 'carl' } }));
  });
});
