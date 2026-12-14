// Security rules tests for donation photos in Cloud Storage.
// The rules read users/{uid} from Firestore (role, status), so this file seeds
// Firestore too; both emulators run together (see package.json).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { doc, setDoc, Timestamp } from 'firebase/firestore';
import { deleteObject, getBytes, ref, uploadBytes } from 'firebase/storage';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-food-rescue',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
    storage: { rules: readFileSync(new URL('../storage.rules', import.meta.url), 'utf8') },
  });
});

after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.clearStorage();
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
});

const storageOf = (uid, verified = true) =>
  env.authenticatedContext(uid, { email: `${uid}@example.com`, email_verified: verified }).storage();
const alice = () => storageOf('alice');
const guest = () => env.unauthenticatedContext().storage();

const jpeg = (size = 2048) => {
  const bytes = new Uint8Array(size);
  bytes.set([0xff, 0xd8, 0xff, 0xe0]); // JPEG header
  return bytes;
};
const JPEG = { contentType: 'image/jpeg' };
// A new file name for every call: the emulator may keep files a moment after clearStorage().
let counter = 1734170000000;
const path = (uid = 'alice', name = `photo_${counter++}.jpg`) => `donations/${uid}/d1/${name}`;
const upload = (storage, p, data = jpeg(), meta = JPEG) => uploadBytes(ref(storage, p), data, meta);

/** Puts a photo in place without checking the rules. */
async function seedPhoto(p = path()) {
  await env.withSecurityRulesDisabled((ctx) => uploadBytes(ref(ctx.storage(), p), jpeg(), JPEG));
  return p;
}

describe('donation photos: upload', () => {
  test('a verified, active donor can upload a JPEG into their own folder', async () => {
    await assertSucceeds(upload(alice(), path()));
  });

  test('WEBP is accepted too', async () => {
    await assertSucceeds(upload(alice(), path(), jpeg(), { contentType: 'image/webp' }));
  });

  test('not into someone else\'s folder', async () => {
    await assertFails(upload(alice(), path('dora')));
  });

  test('a receiver cannot upload, even into their own folder', async () => {
    await assertFails(upload(storageOf('bob'), path('bob')));
  });

  test('a suspended donor or one without a confirmed email cannot', async () => {
    await assertFails(upload(storageOf('sam'), path('sam')));
    await assertFails(upload(storageOf('uma', false), path('uma')));
  });

  test('a logged-out visitor cannot', async () => {
    await assertFails(upload(guest(), path()));
  });

  test('at most 5 MB', async () => {
    await assertSucceeds(upload(alice(), path(), jpeg(5 * 1024 * 1024)));
    await assertFails(upload(alice(), path(), jpeg(5 * 1024 * 1024 + 1)));
  });

  test('images only (JPEG or WEBP)', async () => {
    await assertFails(upload(alice(), path(), jpeg(), { contentType: 'image/png' }));
    await assertFails(upload(alice(), path(), jpeg(), { contentType: 'text/html' }));
    await assertFails(upload(alice(), path(), jpeg(), { contentType: 'application/octet-stream' }));
  });

  test('only our file name pattern', async () => {
    await assertFails(upload(alice(), path('alice', 'evil.html')));
    await assertFails(upload(alice(), path('alice', 'photo.jpg')));
  });

  test('an existing photo cannot be overwritten', async () => {
    const p = await seedPhoto();
    await assertFails(upload(alice(), p));
  });

  test('nothing outside donations/', async () => {
    await assertFails(upload(alice(), 'avatars/alice/photo_1.jpg'));
    await assertFails(upload(alice(), 'photo_1.jpg'));
  });
});

describe('donation photos: read and delete', () => {
  test('signed-in users can see photos', async () => {
    const p = await seedPhoto();
    await assertSucceeds(getBytes(ref(storageOf('bob'), p)));
  });

  test('logged-out visitors cannot', async () => {
    const p = await seedPhoto();
    await assertFails(getBytes(ref(guest(), p)));
  });

  test('the owner can delete their photo', async () => {
    const p = await seedPhoto();
    await assertSucceeds(deleteObject(ref(alice(), p)));
  });

  test('nobody else can', async () => {
    const p = await seedPhoto();
    await assertFails(deleteObject(ref(storageOf('bob'), p)));
    await assertFails(deleteObject(ref(storageOf('dora'), p)));
    await assertFails(deleteObject(ref(guest(), p)));
  });
});
