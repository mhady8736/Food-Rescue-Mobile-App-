// Security rules tests for donations/{donationId}.
// Same business rules as the website: only verified, active donors create; the owner
// edits only while available; deletes unless reserved; all times use the server clock.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  deleteDoc,
  deleteField,
  doc,
  GeoPoint,
  getDoc,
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
beforeEach(async () => {
  await env.clearFirestore();
  await seedUsers();
});

// ---------- people ----------
// alice: verified active donor. bob: receiver. dora: another donor.
// sam: suspended donor. uma: donor who hasn't confirmed her email.
const as = (uid, verified = true) =>
  env.authenticatedContext(uid, { email: `${uid}@example.com`, email_verified: verified }).firestore();
const alice = () => as('alice');
const bob = () => as('bob');
const dora = () => as('dora');
const guest = () => env.unauthenticatedContext().firestore();

async function seedUsers() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const user = (name, role, status = 'active') => ({
      name, role, status, ratingTotal: 0, ratingCount: 0, createdAt: Timestamp.now(),
    });
    await setDoc(doc(db, 'users/alice'), user('Alice', 'donor'));
    await setDoc(doc(db, 'users/bob'), user('Bob', 'receiver'));
    await setDoc(doc(db, 'users/dora'), user('Dora', 'donor'));
    await setDoc(doc(db, 'users/sam'), user('Sam', 'donor', 'suspended'));
    await setDoc(doc(db, 'users/uma'), user('Uma', 'donor'));
  });
}

// ---------- documents ----------
const HOUR = 3600 * 1000;
const at = (hours) => Timestamp.fromMillis(Date.now() + hours * HOUR);
const CLOUD = 'https://res.cloudinary.com/hfjoihyp/image/upload/';
/** The two photo fields, like the app saves them after an upload. */
const photo = (id = 'inazus0gwi8cv0d5eqka', ext = 'jpg') =>
  ({ imagePublicId: id, imageUrl: `${CLOUD}v1797351262/${id}.${ext}` });

const newDonation = (over = {}) => ({
  donorId: 'alice',
  donorName: 'Alice',
  foodType: 'bakery',
  description: 'Fresh bread from today',
  quantity: 5,
  unit: 'bags',
  expiryTime: at(6),
  pickupStart: at(1),
  pickupEnd: at(3),
  address: '12 Nile St, Zamalek',
  location: new GeoPoint(30.06, 31.22),
  geohash: 'stq4s3x1m',
  status: 'available',
  activeReservationId: null,
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...over,
});

const without = (obj, key) => {
  const { [key]: _, ...rest } = obj;
  return rest;
};

/** Puts a donation in place without checking the rules (server times become "now"). */
async function seed(over = {}, id = 'd1') {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), `donations/${id}`), {
      ...newDonation(),
      createdAt: Timestamp.now(),
      updatedAt: Timestamp.now(),
      ...over,
    });
  });
}

const create = (db, data, id = 'd1') => setDoc(doc(db, `donations/${id}`), data);
const edit = (db, data, id = 'd1') => updateDoc(doc(db, `donations/${id}`), { ...data, updatedAt: serverTimestamp() });

// ---------- create ----------
describe('donations: create', () => {
  test('a verified, active donor can add a donation without a photo', async () => {
    await assertSucceeds(create(alice(), newDonation()));
  });

  test('…and with a photo from our Cloudinary account', async () => {
    await assertSucceeds(create(alice(), newDonation(photo())));
  });

  test('…and with notes', async () => {
    await assertSucceeds(create(alice(), newDonation({ notes: 'Ask for Ahmed at the back door.' })));
  });

  test('a receiver cannot add donations', async () => {
    await assertFails(create(bob(), newDonation({ donorId: 'bob', donorName: 'Bob' })));
  });

  test('a donor whose email is not confirmed cannot', async () => {
    await assertFails(create(as('uma', false), newDonation({ donorId: 'uma', donorName: 'Uma' })));
  });

  test('a suspended donor cannot', async () => {
    await assertFails(create(as('sam'), newDonation({ donorId: 'sam', donorName: 'Sam' })));
  });

  test('a logged-out visitor cannot', async () => {
    await assertFails(create(guest(), newDonation()));
  });

  test('cannot post in someone else\'s name', async () => {
    await assertFails(create(dora(), newDonation()));
    await assertFails(create(alice(), newDonation({ donorName: 'Famous Restaurant' })));
  });

  test('must start as available, with no reservation and server times', async () => {
    await assertFails(create(alice(), newDonation({ status: 'reserved' })));
    await assertFails(create(alice(), newDonation({ status: 'completed' })));
    await assertFails(create(alice(), newDonation({ activeReservationId: 'r1' })));
    await assertFails(create(alice(), newDonation({ createdAt: at(-24) })));
    await assertFails(create(alice(), newDonation({ updatedAt: at(-24) })));
  });

  describe('times (server clock)', () => {
    test('expiry in the past is refused', async () => {
      await assertFails(create(alice(), newDonation({ expiryTime: at(-1), pickupStart: at(-3), pickupEnd: at(-2) })));
    });

    test('pickup end before or equal to pickup start is refused', async () => {
      await assertFails(create(alice(), newDonation({ pickupStart: at(3), pickupEnd: at(2) })));
      await assertFails(create(alice(), newDonation({ pickupStart: at(2), pickupEnd: at(2) })));
    });

    test('pickup ending after the food expires is refused', async () => {
      await assertFails(create(alice(), newDonation({ pickupEnd: at(7) })));
    });

    test('pickup may end exactly when the food expires', async () => {
      const t = at(5);
      await assertSucceeds(create(alice(), newDonation({ pickupEnd: t, expiryTime: t })));
    });

    test('times must be timestamps', async () => {
      await assertFails(create(alice(), newDonation({ expiryTime: '2030-01-01T10:00' })));
    });
  });

  describe('content', () => {
    test('food type and unit must be from the website lists', async () => {
      await assertFails(create(alice(), newDonation({ foodType: 'pizza' })));
      await assertFails(create(alice(), newDonation({ unit: 'tons' })));
    });

    test('description 3 to 1000 characters', async () => {
      await assertFails(create(alice(), newDonation({ description: '  ab  ' })));
      await assertFails(create(alice(), newDonation({ description: 'x'.repeat(1001) })));
      await assertSucceeds(create(alice(), newDonation({ description: 'x'.repeat(1000) })));
    });

    test('quantity greater than 0 and at most 100000', async () => {
      await assertFails(create(alice(), newDonation({ quantity: 0 })));
      await assertFails(create(alice(), newDonation({ quantity: -2 })));
      await assertFails(create(alice(), newDonation({ quantity: 100001 })));
      await assertFails(create(alice(), newDonation({ quantity: '5' })));
      await assertSucceeds(create(alice(), newDonation({ quantity: 2.5, unit: 'kg' })));
    });

    test('address 3 to 300 characters, notes at most 500', async () => {
      await assertFails(create(alice(), newDonation({ address: 'ab' })));
      await assertFails(create(alice(), newDonation({ address: 'x'.repeat(301) })));
      await assertFails(create(alice(), newDonation({ notes: 'x'.repeat(501) })));
    });

    test('location must be a geopoint, geohash a short string', async () => {
      await assertFails(create(alice(), newDonation({ location: { lat: 30, lng: 31 } })));
      await assertFails(create(alice(), newDonation({ geohash: 'x'.repeat(13) })));
    });

    test('no extra fields, none missing', async () => {
      await assertFails(create(alice(), newDonation({ featured: true })));
      await assertFails(create(alice(), without(newDonation(), 'geohash')));
      await assertFails(create(alice(), without(newDonation(), 'activeReservationId')));
    });
  });

  describe('photo fields', () => {
    const bad = (imageUrl, imagePublicId = photo().imagePublicId) =>
      assertFails(create(alice(), newDonation({ imagePublicId, imageUrl })));

    test('the public id and the URL come together', async () => {
      await assertFails(create(alice(), newDonation({ imagePublicId: photo().imagePublicId })));
      await assertFails(create(alice(), newDonation({ imageUrl: photo().imageUrl })));
    });

    test('JPG, PNG and WEBP links are accepted, also with the id in a folder', async () => {
      await assertSucceeds(create(alice(), newDonation(photo('abc', 'png')), 'p1'));
      await assertSucceeds(create(alice(), newDonation(photo('abc', 'webp')), 'p2'));
      await assertSucceeds(create(alice(), newDonation(photo('food-rescue/donations/a_b-1')), 'p3'));
    });

    test('the URL must be https, at Cloudinary, in our own account', async () => {
      const id = photo().imagePublicId;
      await bad(`https://evil.example/v1/${id}.jpg`);
      await bad(`http://res.cloudinary.com/hfjoihyp/image/upload/v1/${id}.jpg`);
      await bad(`https://res.cloudinary.com/someone/image/upload/v1/${id}.jpg`);
      await bad(`https://res.cloudinary.com.evil.example/hfjoihyp/image/upload/v1/${id}.jpg`);
      await bad(`https://resXcloudinary.com/hfjoihyp/image/upload/v1/${id}.jpg`);
      await bad(`https://res.cloudinary.com/hfjoihyp/raw/upload/v1/${id}.jpg`);
      await bad(`https://evil.example/?u=${photo().imageUrl}`);
    });

    test('images only, and nothing after the file name', async () => {
      await bad(`${CLOUD}v1/${photo().imagePublicId}.html`);
      await bad(`${CLOUD}v1/${photo().imagePublicId}.svg`);
      await bad(`${CLOUD}v1/${photo().imagePublicId}.jpg?x=1`);
      await bad(`${CLOUD}v1/${photo().imagePublicId}.jpg\nhttps://evil.example`);
    });

    test('the URL must be the link of that public id', async () => {
      await bad(photo('another').imageUrl);
      await bad(photo().imageUrl, '.*');
      await bad(photo().imageUrl, '');
      await bad(photo().imageUrl, 7);
    });

    test('the old Firebase Storage field is refused', async () => {
      await assertFails(create(alice(), newDonation({ ...photo(), imagePath: 'donations/alice/d1/photo_1.jpg' })));
    });
  });
});

// ---------- read ----------
describe('donations: read', () => {
  test('any signed-in user can read', async () => {
    await seed();
    await assertSucceeds(getDoc(doc(bob(), 'donations/d1')));
    await assertSucceeds(getDoc(doc(dora(), 'donations/d1')));
  });

  test('logged-out visitors cannot', async () => {
    await seed();
    await assertFails(getDoc(doc(guest(), 'donations/d1')));
  });
});

// ---------- update ----------
describe('donations: edit', () => {
  test('the owner can edit while available', async () => {
    await seed();
    await assertSucceeds(edit(alice(), { description: 'Bread and croissants', quantity: 8 }));
  });

  test('the owner can add, replace and remove the photo', async () => {
    await seed();
    await assertSucceeds(edit(alice(), photo()));
    await assertSucceeds(edit(alice(), photo('second')));
    await assertSucceeds(edit(alice(), { imagePublicId: deleteField(), imageUrl: deleteField() }));
  });

  test('a receiver cannot edit someone else\'s donation', async () => {
    await seed();
    await assertFails(edit(bob(), { description: 'Hacked' }));
    await assertFails(edit(bob(), { status: 'reserved', activeReservationId: 'r1' }));
  });

  test('another donor cannot edit it', async () => {
    await seed();
    await assertFails(edit(dora(), { description: 'Mine now' }));
    await assertFails(edit(dora(), { donorId: 'dora' }));
  });

  test('the owner cannot change who, status or creation time', async () => {
    await seed();
    await assertFails(edit(alice(), { donorId: 'dora' }));
    await assertFails(edit(alice(), { donorName: 'Someone else' }));
    await assertFails(edit(alice(), { status: 'completed' }));
    await assertFails(edit(alice(), { activeReservationId: 'r1' }));
    await assertFails(edit(alice(), { createdAt: at(-48) }));
  });

  test('the same content and time rules apply to edits', async () => {
    await seed();
    await assertFails(edit(alice(), { pickupStart: at(4), pickupEnd: at(2) }));
    await assertFails(edit(alice(), { expiryTime: at(-1) }));
    await assertFails(edit(alice(), { pickupEnd: at(8) }));
    await assertFails(edit(alice(), { foodType: 'pizza' }));
    await assertFails(edit(alice(), { description: deleteField() }));
    await assertFails(edit(alice(), { ...photo(), imageUrl: 'https://evil.example/x.jpg' }));
  });

  test('updatedAt must be the server time', async () => {
    await seed();
    await assertFails(updateDoc(doc(alice(), 'donations/d1'), { quantity: 9, updatedAt: at(-1) }));
  });

  test('cannot edit while reserved', async () => {
    await seed({ status: 'reserved', activeReservationId: 'r1' });
    await assertFails(edit(alice(), { description: 'Changed after reserving' }));
  });

  test('cannot edit once completed or expired', async () => {
    await seed({ status: 'completed' }, 'd2');
    await assertFails(edit(alice(), { description: 'Changed later' }, 'd2'));
    await seed({ expiryTime: at(-1), pickupStart: at(-4), pickupEnd: at(-2) }, 'd3');
    await assertFails(edit(alice(), { description: 'Too late', expiryTime: at(5), pickupStart: at(1), pickupEnd: at(2) }, 'd3'));
  });

  test('a suspended owner cannot edit', async () => {
    await seed({ donorId: 'sam', donorName: 'Sam' });
    await assertFails(edit(as('sam'), { description: 'Still mine' }));
  });

  test('tidy-up: the owner may mark it expired once its time has passed', async () => {
    await seed({ expiryTime: at(-1), pickupStart: at(-4), pickupEnd: at(-2) });
    await assertSucceeds(edit(alice(), { status: 'expired' }));
  });

  test('…but not before', async () => {
    await seed();
    await assertFails(edit(alice(), { status: 'expired' }));
  });
});

// ---------- delete ----------
describe('donations: delete', () => {
  test('the owner can delete an available, expired or completed donation', async () => {
    await seed({}, 'a');
    await seed({ status: 'expired' }, 'b');
    await seed({ status: 'completed' }, 'c');
    for (const id of ['a', 'b', 'c']) {
      await assertSucceeds(deleteDoc(doc(alice(), `donations/${id}`)));
    }
  });

  test('not while it is reserved', async () => {
    await seed({ status: 'reserved', activeReservationId: 'r1' });
    await assertFails(deleteDoc(doc(alice(), 'donations/d1')));
  });

  test('not while a reservation is still attached', async () => {
    await seed({ activeReservationId: 'r1' });
    await assertFails(deleteDoc(doc(alice(), 'donations/d1')));
  });

  test('nobody else can delete it', async () => {
    await seed();
    await assertFails(deleteDoc(doc(bob(), 'donations/d1')));
    await assertFails(deleteDoc(doc(dora(), 'donations/d1')));
    await assertFails(deleteDoc(doc(guest(), 'donations/d1')));
  });
});
