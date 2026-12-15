// Which Cloudinary photos does nothing point to any more? (Pure logic, tested in
// cloudinary-orphans.test.mjs; used by cleanup-cloudinary.mjs.)

/** A new photo is online for a moment before its donation is saved: leave it alone. */
export const MIN_AGE_HOURS = 24;

/** The public id inside a Cloudinary link, or null. */
export function publicIdOf(url) {
  const match = /^https:\/\/res\.cloudinary\.com\/[^/]+\/image\/upload\/(?:v\d+\/)?(.+)\.[a-z]+$/.exec(url ?? '');
  return match?.[1] ?? null;
}

/**
 * @param images  Cloudinary resources: { public_id, created_at }
 * @param used    Set of public ids that Firestore points to
 * @param now     milliseconds
 */
export function findOrphans(images, used, now) {
  const limit = now - MIN_AGE_HOURS * 3600000;
  const result = { used: [], tooNew: [], orphans: [] };
  for (const image of images) {
    const created = Date.parse(image.created_at);
    if (used.has(image.public_id)) result.used.push(image);
    // An unreadable date counts as new: when in doubt, keep the photo.
    else if (!(created < limit)) result.tooNew.push(image);
    else result.orphans.push(image);
  }
  return result;
}
