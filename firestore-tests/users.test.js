// Security rules tests for users/{uid} and users/{uid}/private/profile.
// Run with: npm test   (starts its own Firestore emulator, see firebase.json here)
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collectionGroup,
  deleteDoc,
  doc,
  GeoPoint,
  getDoc,
  getDocs,
  query,
  where,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
} from 'firebase/firestore';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-food-rescue',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});

after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

// ---------- people ----------
const alice = () => env.authenticatedContext('alice', { email: 'alice@example.com', email_verified: true });
const bob = () => env.authenticatedContext('bob', { email: 'bob@example.com', email_verified: true });
const admin = () =>
  env.authenticatedContext('admin1', { email: 'admin@example.com', email_verified: true, admin: true });
const guest = () => env.unauthenticatedContext();

// ---------- documents ----------
const newUser = (over = {}) => ({
  name: 'Alice',
  role: 'donor',
  status: 'active',
  ratingTotal: 0,
  ratingCount: 0,
  createdAt: serverTimestamp(),
  ...over,
});

const newPrivate = (over = {}) => ({
  email: 'alice@example.com',
  phone: '+20 100 000 0000',
  updatedAt: serverTimestamp(),
  ...over,
});

/** Puts Alice's documents in place without checking the rules. */
async function seedAlice(over = {}) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'users/alice'), { ...newUser(), createdAt: Timestamp.now(), ...over });
    await setDoc(doc(db, 'users/alice/private/profile'), {
      email: 'alice@example.com',
      updatedAt: Timestamp.now(),
    });
    // The admin has an (active) profile too: every write checks the writer is active.
    await setDoc(doc(db, 'users/admin1'), {
      ...newUser({ name: 'Admin', role: 'admin' }), createdAt: Timestamp.now(),
    });
  });
}

describe('users/{uid}: create (sign up)', () => {
  test('a donor can create their own profile', async () => {
    await assertSucceeds(setDoc(doc(alice().firestore(), 'users/alice'), newUser()));
  });

  test('a receiver can create their own profile', async () => {
    await assertSucceeds(setDoc(doc(alice().firestore(), 'users/alice'), newUser({ role: 'receiver' })));
  });

  test('nobody can sign up as admin', async () => {
    await assertFails(setDoc(doc(alice().firestore(), 'users/alice'), newUser({ role: 'admin' })));
  });

  test('an unknown role is refused', async () => {
    await assertFails(setDoc(doc(alice().firestore(), 'users/alice'), newUser({ role: 'superuser' })));
  });

  test('cannot start as suspended or with any other status', async () => {
    await assertFails(setDoc(doc(alice().firestore(), 'users/alice'), newUser({ status: 'suspended' })));
  });

  test('cannot start with a fake rating', async () => {
    const db = alice().firestore();
    await assertFails(setDoc(doc(db, 'users/alice'), newUser({ ratingTotal: 50, ratingCount: 10 })));
  });

  test('cannot add extra fields', async () => {
    await assertFails(setDoc(doc(alice().firestore(), 'users/alice'), newUser({ isVip: true })));
  });

  test('cannot leave out a field', async () => {
    const { ratingCount, ...missing } = newUser();
    await assertFails(setDoc(doc(alice().firestore(), 'users/alice'), missing));
  });

  test('createdAt must be the server time', async () => {
    const db = alice().firestore();
    await assertFails(setDoc(doc(db, 'users/alice'), newUser({ createdAt: Timestamp.fromDate(new Date(2020, 0, 1)) })));
  });

  test('the name must be 2 to 100 characters', async () => {
    const db = alice().firestore();
    await assertFails(setDoc(doc(db, 'users/alice'), newUser({ name: ' A ' })));
    await assertFails(setDoc(doc(db, 'users/alice'), newUser({ name: 'x'.repeat(101) })));
  });

  test('cannot create a profile for someone else', async () => {
    await assertFails(setDoc(doc(bob().firestore(), 'users/alice'), newUser()));
  });

  test('a logged-out visitor cannot create a profile', async () => {
    await assertFails(setDoc(doc(guest().firestore(), 'users/alice'), newUser()));
  });
});

describe('users/{uid}: read', () => {
  test('signed-in users can read public profiles', async () => {
    await seedAlice();
    await assertSucceeds(getDoc(doc(bob().firestore(), 'users/alice')));
  });

  test('logged-out visitors cannot', async () => {
    await seedAlice();
    await assertFails(getDoc(doc(guest().firestore(), 'users/alice')));
  });
});

describe('users/{uid}: update', () => {
  test('the owner can change their name', async () => {
    await seedAlice();
    await assertSucceeds(updateDoc(doc(alice().firestore(), 'users/alice'), { name: 'Alice Ahmed' }));
  });

  test('the owner can NOT change their own role (e.g. to admin)', async () => {
    await seedAlice();
    const db = alice().firestore();
    await assertFails(updateDoc(doc(db, 'users/alice'), { role: 'admin' }));
    await assertFails(updateDoc(doc(db, 'users/alice'), { role: 'receiver' }));
  });

  test('the owner can NOT change their own status', async () => {
    await seedAlice({ status: 'suspended' });
    await assertFails(updateDoc(doc(alice().firestore(), 'users/alice'), { status: 'active' }));
  });

  test('the owner can NOT change their rating', async () => {
    await seedAlice();
    const db = alice().firestore();
    await assertFails(updateDoc(doc(db, 'users/alice'), { ratingTotal: 500, ratingCount: 100 }));
  });

  test('the owner can NOT sneak a role change in with a name change', async () => {
    await seedAlice();
    await assertFails(updateDoc(doc(alice().firestore(), 'users/alice'), { name: 'Al', role: 'admin' }));
  });

  test('another user cannot change my profile', async () => {
    await seedAlice();
    await assertFails(updateDoc(doc(bob().firestore(), 'users/alice'), { name: 'Hacked' }));
  });

  test('an admin can suspend and reactivate someone', async () => {
    await seedAlice();
    const db = admin().firestore();
    await assertSucceeds(updateDoc(doc(db, 'users/alice'), { status: 'suspended' }));
    await assertSucceeds(updateDoc(doc(db, 'users/alice'), { status: 'active' }));
  });

  test('an admin can NOT change a role or set an unknown status', async () => {
    await seedAlice();
    const db = admin().firestore();
    await assertFails(updateDoc(doc(db, 'users/alice'), { role: 'admin' }));
    await assertFails(updateDoc(doc(db, 'users/alice'), { status: 'banned' }));
  });

  test('role "admin" in the document gives no admin powers without the claim', async () => {
    await seedAlice();
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), 'users/bob'), { ...newUser({ name: 'Bob', role: 'admin' }), createdAt: Timestamp.now() }),
    );
    await assertFails(updateDoc(doc(bob().firestore(), 'users/alice'), { status: 'suspended' }));
  });

  test('an admin can NOT suspend themselves', async () => {
    await seedAlice();
    await assertFails(updateDoc(doc(admin().firestore(), 'users/admin1'), { status: 'suspended' }));
  });

  test('a suspended admin can no longer suspend anyone', async () => {
    await seedAlice();
    await env.withSecurityRulesDisabled((ctx) =>
      updateDoc(doc(ctx.firestore(), 'users/admin1'), { status: 'suspended' }),
    );
    await assertFails(updateDoc(doc(admin().firestore(), 'users/alice'), { status: 'suspended' }));
  });

  test('a suspended user can NOT change their name any more', async () => {
    await seedAlice({ status: 'suspended' });
    await assertFails(updateDoc(doc(alice().firestore(), 'users/alice'), { name: 'Alicia' }));
  });

  test('the owner can NOT give themselves a rating (the review rules: reviews.test.js)', async () => {
    await seedAlice();
    await assertFails(
      updateDoc(doc(alice().firestore(), 'users/alice'), { ratingTotal: 5, ratingCount: 1, lastReviewId: 'x' }),
    );
  });

  test('nobody can delete a profile', async () => {
    await seedAlice();
    await assertFails(deleteDoc(doc(alice().firestore(), 'users/alice')));
    await assertFails(deleteDoc(doc(admin().firestore(), 'users/alice')));
  });
});

describe('users/{uid}/private/profile', () => {
  test('the owner can create it with their own email', async () => {
    await assertSucceeds(setDoc(doc(alice().firestore(), 'users/alice/private/profile'), newPrivate()));
  });

  test('the phone is optional', async () => {
    const { phone, ...noPhone } = newPrivate();
    await assertSucceeds(setDoc(doc(alice().firestore(), 'users/alice/private/profile'), noPhone));
  });

  test("cannot store someone else's email", async () => {
    const db = alice().firestore();
    await assertFails(setDoc(doc(db, 'users/alice/private/profile'), newPrivate({ email: 'bob@example.com' })));
  });

  test('the phone must be at most 30 characters, digits only', async () => {
    const db = alice().firestore();
    await assertFails(setDoc(doc(db, 'users/alice/private/profile'), newPrivate({ phone: '1'.repeat(31) })));
    await assertFails(setDoc(doc(db, 'users/alice/private/profile'), newPrivate({ phone: 'call me' })));
  });

  test('cannot add unknown fields', async () => {
    const db = alice().firestore();
    await assertFails(setDoc(doc(db, 'users/alice/private/profile'), newPrivate({ role: 'admin' })));
  });

  test('only the document called "profile" is allowed', async () => {
    await assertFails(setDoc(doc(alice().firestore(), 'users/alice/private/other'), newPrivate()));
  });

  test('the owner can read and update it', async () => {
    await seedAlice();
    const db = alice().firestore();
    await assertSucceeds(getDoc(doc(db, 'users/alice/private/profile')));
    await assertSucceeds(
      updateDoc(doc(db, 'users/alice/private/profile'), { phone: '0100', updatedAt: serverTimestamp() }),
    );
  });

  test('other users can NOT read it (phone and email stay private)', async () => {
    await seedAlice();
    await assertFails(getDoc(doc(bob().firestore(), 'users/alice/private/profile')));
  });

  test('other users can NOT write it', async () => {
    const db = bob().firestore();
    await assertFails(setDoc(doc(db, 'users/alice/private/profile'), newPrivate({ email: 'bob@example.com' })));
  });

  test('an admin can read it but not change it', async () => {
    await seedAlice();
    const db = admin().firestore();
    await assertSucceeds(getDoc(doc(db, 'users/alice/private/profile')));
    await assertFails(updateDoc(doc(db, 'users/alice/private/profile'), { phone: '0' }));
  });

  test('profile edit: phone, address and location can be changed and removed', async () => {
    await seedAlice();
    const db = alice().firestore();
    await assertSucceeds(updateDoc(doc(db, 'users/alice/private/profile'), {
      phone: '+20 111 222 3333', address: '5 Tahrir St', location: new GeoPoint(30.04, 31.23),
      geohash: 'stq4s3x1m', updatedAt: serverTimestamp(),
    }));
    await assertSucceeds(updateDoc(doc(db, 'users/alice/private/profile'), {
      phone: null, address: null, location: null, geohash: null, updatedAt: serverTimestamp(),
    }));
  });

  test('profile edit: the address is at most 300 characters and the location a real point', async () => {
    await seedAlice();
    const db = alice().firestore();
    await assertFails(updateDoc(doc(db, 'users/alice/private/profile'), {
      address: 'x'.repeat(301), updatedAt: serverTimestamp(),
    }));
    await assertFails(updateDoc(doc(db, 'users/alice/private/profile'), {
      location: 'Cairo', updatedAt: serverTimestamp(),
    }));
  });

  test('profile edit: the email can not be changed and updatedAt must be the server time', async () => {
    await seedAlice();
    const db = alice().firestore();
    await assertFails(updateDoc(doc(db, 'users/alice/private/profile'), {
      email: 'other@example.com', updatedAt: serverTimestamp(),
    }));
    await assertFails(updateDoc(doc(db, 'users/alice/private/profile'), {
      phone: '+20 1', updatedAt: Timestamp.fromMillis(0),
    }));
  });

  test('a suspended user can NOT edit their private profile', async () => {
    await seedAlice({ status: 'suspended' });
    await assertFails(updateDoc(doc(alice().firestore(), 'users/alice/private/profile'), {
      phone: '+20 1', updatedAt: serverTimestamp(),
    }));
  });

  test('admins can find a user by email (collection-group search); others can not', async () => {
    await seedAlice();
    const byEmail = (db) =>
      getDocs(query(collectionGroup(db, 'private'), where('email', '==', 'alice@example.com')));
    await assertSucceeds(byEmail(admin().firestore()));
    await assertFails(byEmail(bob().firestore()));
  });

  test('logged-out visitors can NOT read it', async () => {
    await seedAlice();
    await assertFails(getDoc(doc(guest().firestore(), 'users/alice/private/profile')));
  });
});

describe('everything else stays closed', () => {
  // Donations, reservations, reviews and notifications have their own rules and tests.
  // Here: documents that don't exist can't be read or invented.
  test('unknown documents and collections are deny-all', async () => {
    for (const col of ['reservations', 'notifications', 'anything']) {
      await assertFails(getDoc(doc(alice().firestore(), `${col}/x`)));
      await assertFails(setDoc(doc(alice().firestore(), `${col}/x`), { a: 1 }));
    }
  });
});
