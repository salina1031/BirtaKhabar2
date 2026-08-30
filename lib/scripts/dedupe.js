/**
 * BirtaKhabar – remove duplicate seeded documents
 * Run once from the same folder as seed.js / serviceAccountKey.json:
 *   node dedupe.js
 *
 * Keeps the OLDEST document for each duplicate title/name and deletes the rest.
 */

const path = require('path');
const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');

let serviceAccount;
try {
  serviceAccount = require(path.join(__dirname, 'serviceAccountKey.json'));
} catch (e) {
  console.error('\nMissing serviceAccountKey.json next to dedupe.js\n');
  process.exit(1);
}

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

// collection name -> field that identifies "the same" document
const collections = {
  articles: 'title',
  alerts: 'title',
  businesses: 'name',
};

async function dedupeCollection(collectionName, keyField) {
  const snap = await db.collection(collectionName).get();
  const seen = new Map(); // key -> { id, hasTimestamp }
  const toDelete = [];

  // Sort docs by timestamp (oldest first) where available, so we keep the earliest copy.
  const docs = snap.docs.slice().sort((a, b) => {
    const ta = a.data().timestamp?.toMillis?.() ?? 0;
    const tb = b.data().timestamp?.toMillis?.() ?? 0;
    return ta - tb;
  });

  for (const doc of docs) {
    const key = (doc.data()[keyField] || '').trim().toLowerCase();
    if (!key) continue; // skip weird docs without the key field
    if (seen.has(key)) {
      toDelete.push(doc.ref);
    } else {
      seen.set(key, doc.id);
    }
  }

  console.log(`${collectionName}: ${snap.size} total, ${toDelete.length} duplicate(s) to delete`);

  // Firestore batches max out at 500 writes
  for (let i = 0; i < toDelete.length; i += 450) {
    const batch = db.batch();
    toDelete.slice(i, i + 450).forEach((ref) => batch.delete(ref));
    await batch.commit();
  }
}

async function run() {
  for (const [name, field] of Object.entries(collections)) {
    await dedupeCollection(name, field);
  }
  console.log('\nDone deduping. Refresh the app.\n');
  process.exit(0);
}

run().catch((err) => {
  console.error(err);
  process.exit(1);
});