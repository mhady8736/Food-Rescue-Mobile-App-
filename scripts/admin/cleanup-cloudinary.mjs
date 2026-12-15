// Deletes donation photos on Cloudinary that nothing in Firestore points to any more
// (deleted donations, replaced photos, uploads whose donation was never saved). The app
// can't do it itself: deleting needs the API secret, which must never be in the app.
//
//   node scripts/admin/cleanup-cloudinary.mjs              dry run: only shows the list
//   node scripts/admin/cleanup-cloudinary.mjs --delete     really deletes (can't be undone)
//
// A photo is kept when a donation uses it, when a reservation's saved copy shows it, or
// when it is less than 24 hours old.
//
// Needs two files, both kept OUTSIDE the project:
//   * the Cloudinary credentials: D:\dev\secrets\cloudinary.json, or the path in
//     CLOUDINARY_CREDENTIALS (same shape as cloudinary.example.json);
//   * the service-account key of the real project, in GOOGLE_APPLICATION_CREDENTIALS.
import { readFileSync } from 'node:fs';

import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

import { findOrphans, MIN_AGE_HOURS, publicIdOf } from './cloudinary-orphans.mjs';

const PROJECT_ID = 'food-rescue-cd0ad';
const CLOUD = 'hfjoihyp';
const FOLDER = 'food-rescue/donations';

function stop(message) {
  console.error(message);
  process.exit(1);
}

const args = process.argv.slice(2);
if (args.some((a) => a !== '--delete' && a !== '--dry-run')) {
  stop('Usage: node scripts/admin/cleanup-cloudinary.mjs [--dry-run | --delete]');
}
const reallyDelete = args.includes('--delete') && !args.includes('--dry-run');

// Cloudinary is always the real one, so Firestore must be too: compared with the emulator's
// test data, every real photo would look unused.
if (process.env.FIRESTORE_EMULATOR_HOST) stop('FIRESTORE_EMULATOR_HOST is set. This script only works with the real project.');
if (!process.env.GOOGLE_APPLICATION_CREDENTIALS) {
  stop("No key: $env:GOOGLE_APPLICATION_CREDENTIALS = 'D:\\dev\\secrets\\food-rescue-admin.json'");
}

const credentialsPath = process.env.CLOUDINARY_CREDENTIALS ?? 'D:\\dev\\secrets\\cloudinary.json';
let credentials;
try {
  credentials = JSON.parse(readFileSync(credentialsPath, 'utf8').replace(/^\uFEFF/, ''));
} catch (error) {
  stop(`Can't read ${credentialsPath} (${error.code ?? 'not valid JSON'}). Copy cloudinary.example.json there and fill it in.`);
}
const { cloud_name: cloudName, api_key: apiKey, api_secret: apiSecret } = credentials;
if (cloudName !== CLOUD) stop(`cloud_name must be "${CLOUD}", the one the app uploads to.`);
if (!apiKey || !apiSecret || `${apiKey}${apiSecret}`.includes('YOUR_')) stop(`Fill in api_key and api_secret in ${credentialsPath}.`);

async function cloudinary(method, path, params) {
  const response = await fetch(`https://api.cloudinary.com/v1_1/${cloudName}/${path}?${new URLSearchParams(params)}`, {
    method,
    headers: { Authorization: `Basic ${Buffer.from(`${apiKey}:${apiSecret}`).toString('base64')}` },
  });
  const body = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(`Cloudinary answered ${response.status}: ${body.error?.message ?? 'no details'}`);
  return body;
}

/** Every image in our folder (500 per page). */
async function listImages() {
  const images = [];
  let cursor;
  do {
    const page = await cloudinary('GET', 'resources/by_asset_folder', [
      ['asset_folder', FOLDER],
      ['max_results', '500'],
      ...(cursor ? [['next_cursor', cursor]] : []),
    ]);
    images.push(...page.resources.filter((r) => r.resource_type === 'image' && r.type === 'upload'));
    cursor = page.next_cursor;
  } while (cursor);
  return images;
}

/** Every public id Firestore points to. */
async function usedPhotos(db) {
  const used = new Set();
  const donations = await db.collection('donations').select('imagePublicId', 'imageUrl').get();
  for (const doc of donations.docs) {
    used.add(doc.get('imagePublicId'));
    used.add(publicIdOf(doc.get('imageUrl')));
  }
  const reservations = await db.collection('reservations').select('donation.imageUrl').get();
  for (const doc of reservations.docs) used.add(publicIdOf(doc.get('donation.imageUrl')));
  used.delete(null);
  used.delete(undefined);
  return used;
}

try {
  initializeApp({ credential: applicationDefault(), projectId: PROJECT_ID });

  // Cloudinary first: a donation saved while this runs is then seen by the second read.
  const images = await listImages();
  const { used, tooNew, orphans } = findOrphans(images, await usedPhotos(getFirestore()), Date.now());

  console.log(`${images.length} photos in ${FOLDER}: ${used.length} used, ${tooNew.length} unused but newer than ${MIN_AGE_HOURS}h, ${orphans.length} to delete.`);
  for (const o of orphans) console.log(`  ${o.public_id}  ${o.created_at}  ${Math.round(o.bytes / 1024)} KB`);

  if (!reallyDelete) {
    console.log('Dry run: nothing was deleted. Run again with --delete to delete them.');
  } else {
    let deleted = 0;
    for (let i = 0; i < orphans.length; i += 100) {
      const answer = await cloudinary('DELETE', 'resources/image/upload', [
        ...orphans.slice(i, i + 100).map((o) => ['public_ids[]', o.public_id]),
        ['invalidate', 'true'],
      ]);
      deleted += Object.values(answer.deleted).filter((state) => state === 'deleted').length;
    }
    console.log(`Deleted ${deleted} of ${orphans.length}.`);
    if (deleted !== orphans.length) process.exitCode = 1;
  }
} catch (error) {
  stop(error.message);
}
