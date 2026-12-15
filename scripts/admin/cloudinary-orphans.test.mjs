import assert from 'node:assert/strict';
import { test } from 'node:test';

import { findOrphans, publicIdOf } from './cloudinary-orphans.mjs';

const NOW = Date.parse('2026-12-15T12:00:00Z');
const image = (public_id, created_at) => ({ public_id, created_at });

test('reads the public id from a link, with or without a folder or version', () => {
  const base = 'https://res.cloudinary.com/hfjoihyp/image/upload/';
  assert.equal(publicIdOf(`${base}v123/abc.jpg`), 'abc');
  assert.equal(publicIdOf(`${base}v123/food-rescue/donations/abc.webp`), 'food-rescue/donations/abc');
  assert.equal(publicIdOf(`${base}abc.png`), 'abc');
  assert.equal(publicIdOf('https://example.com/abc.jpg'), null);
  assert.equal(publicIdOf(null), null);
});

test('only unused photos older than 24 hours are orphans', () => {
  const { used, tooNew, orphans } = findOrphans(
    [
      image('used-old', '2026-12-01T00:00:00Z'),
      image('orphan', '2026-12-14T11:59:59Z'),
      image('just-uploaded', '2026-12-14T12:00:00Z'),
      image('strange-date', 'not a date'),
    ],
    new Set(['used-old']),
    NOW,
  );
  const ids = (list) => list.map((i) => i.public_id);
  assert.deepEqual(ids(used), ['used-old']);
  assert.deepEqual(ids(tooNew), ['just-uploaded', 'strange-date']);
  assert.deepEqual(ids(orphans), ['orphan']);
});
