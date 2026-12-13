const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
initializeApp();
const db = getFirestore();
const TYPES = ['washout', 'downed_tree', 'ice', 'wildlife', 'closure', 'clear'];

exports.createReport = onCall(async ({ auth, data }) => {
  if (!auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const { trailId, type, note = '' } = data;
  if (typeof trailId !== 'string' || !/^[\w-]+$/.test(trailId) || !TYPES.includes(type) ||
      typeof note !== 'string' || note.length > 280)
    throw new HttpsError('invalid-argument', 'Invalid report');
  const limit = db.doc(`rateLimits/${auth.uid}`);
  await db.runTransaction(async (tx) => {
    const now = Date.now();
    const recent = ((await tx.get(limit)).data()?.times || []).filter((t) => now - t < 600000);
    if (recent.length >= 5) throw new HttpsError('resource-exhausted', 'Try again later');
    tx.set(limit, { times: [...recent, now] });
    tx.create(db.collection(`trails/${trailId}/reports`).doc(), {
      authorUid: auth.uid, type, note, hidden: false, createdAt: FieldValue.serverTimestamp(),
    });
  });
});

exports.hideFlagged = onDocumentCreated('trails/{t}/reports/{r}/flags/{u}', async (e) => {
  const report = e.data.ref.parent.parent;
  const flags = await report.collection('flags').count().get();
  if (flags.data().count >= 3) await report.update({ hidden: true });
});

exports.awardHikeXp = onDocumentCreated('users/{uid}/hikes/{hikeId}', async (e) => {
  const { uid, hikeId } = e.params;
  const batch = db.batch();
  batch.create(db.doc(`users/${uid}/xpEvents/${hikeId}`), { xp: 50 });
  batch.set(db.doc(`users/${uid}`), { stats: { xp: FieldValue.increment(50) } }, { merge: true });
  await batch.commit().catch((err) => { if (err.code !== 6) throw err; }); // 6 = already awarded
});
