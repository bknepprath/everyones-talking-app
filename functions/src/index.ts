import * as admin from 'firebase-admin';
import { onCall, HttpsError } from 'firebase-functions/v2/https';

import { moderateOrThrow } from './moderation';

admin.initializeApp();

const db = admin.firestore();

const PIN_THRESHOLD_WEIGHT = 25;
const PIN_BASE_SECONDS = 20 * 60;
const LIKE_ADD_SECONDS = 20;
const COIN_ADD_SECONDS = 60;

function assertAuthed(auth: unknown): asserts auth is { uid: string } {
  if (!auth || typeof auth !== 'object' || !('uid' in auth)) {
    throw new HttpsError('unauthenticated', 'Sign in required.');
  }
}

async function getUser(uid: string) {
  const ref = db.collection('users').doc(uid);
  const snap = await ref.get();
  if (!snap.exists) {
    // Ensure user exists (anonymous sign-in boot flow should do this).
    await ref.set(
      {
        displayName: 'Anonymous',
        coins: 0,
        isSubscriber: false,
        stats: {
          messagesAuthored: 0,
          likesReceived: 0,
          coinBoostsReceived: 0,
          weightReceived: 0,
        },
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
    return (await ref.get()).data()!;
  }
  return snap.data()!;
}

function nowSeconds(): number {
  return Math.floor(Date.now() / 1000);
}

function computeNextPinnedUntilSeconds(
  currentPinnedUntilSeconds: number | null,
  nextWeight: number,
  addSeconds: number,
): number | null {
  if (nextWeight < PIN_THRESHOLD_WEIGHT) return currentPinnedUntilSeconds;

  const now = nowSeconds();
  const base =
    currentPinnedUntilSeconds != null && currentPinnedUntilSeconds > now
      ? currentPinnedUntilSeconds
      : now + PIN_BASE_SECONDS;
  return base + addSeconds;
}

export const sendMessage = onCall(async (req) => {
  assertAuthed(req.auth);
  const uid = req.auth.uid;
  const user = await getUser(uid);

  if (user.isSubscriber !== true) {
    throw new HttpsError(
      'permission-denied',
      'Subscription required to send messages.',
    );
  }

  const text = typeof req.data?.text === 'string' ? req.data.text : '';
  let moderated: string;
  try {
    moderated = moderateOrThrow(text);
  } catch (e) {
    throw new HttpsError(
      'invalid-argument',
      'Message blocked by moderation.',
      { reason: String((e as Error).message ?? e) },
    );
  }

  const displayName =
    typeof user.displayName === 'string' && user.displayName.trim().length > 0
      ? user.displayName.trim()
      : 'Anonymous';

  const msgRef = db.collection('global_chat').doc();
  const userRef = db.collection('users').doc(uid);

  await db.runTransaction(async (tx) => {
    tx.set(msgRef, {
      uid,
      displayName,
      text: moderated,
      likes: 0,
      coinBoosts: 0,
      weight: 0,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    tx.set(
      userRef,
      {
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        'stats.messagesAuthored': admin.firestore.FieldValue.increment(1),
      },
      { merge: true },
    );
  });

  return { id: msgRef.id };
});

export const likeMessage = onCall(async (req) => {
  assertAuthed(req.auth);
  const uid = req.auth.uid;
  const user = await getUser(uid);

  if (user.isSubscriber !== true) {
    throw new HttpsError(
      'permission-denied',
      'Subscription required to like messages.',
    );
  }

  const messageId =
    typeof req.data?.messageId === 'string' ? req.data.messageId : '';
  if (!messageId) {
    throw new HttpsError('invalid-argument', 'messageId required.');
  }

  const msgRef = db.collection('global_chat').doc(messageId);

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(msgRef);
    if (!snap.exists) throw new HttpsError('not-found', 'Message not found.');
    const data = snap.data()!;

    const authorUid = String(data.uid ?? '');
    if (!authorUid) throw new HttpsError('failed-precondition', 'Bad message.');

    const likes = Number(data.likes ?? 0);
    const weight = Number(data.weight ?? 0);
    const pinnedUntil = data.pinnedUntil as admin.firestore.Timestamp | undefined;
    const pinnedUntilSec = pinnedUntil ? pinnedUntil.seconds : null;

    const nextLikes = likes + 1;
    const nextWeight = weight + 1;
    const nextPinnedUntilSec = computeNextPinnedUntilSeconds(
      pinnedUntilSec,
      nextWeight,
      LIKE_ADD_SECONDS,
    );

    tx.set(
      msgRef,
      {
        likes: nextLikes,
        weight: nextWeight,
        ...(nextPinnedUntilSec != null
          ? {
              pinnedUntil: admin.firestore.Timestamp.fromMillis(
                nextPinnedUntilSec * 1000,
              ),
            }
          : {}),
      },
      { merge: true },
    );

    tx.set(
      db.collection('users').doc(authorUid),
      {
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        'stats.likesReceived': admin.firestore.FieldValue.increment(1),
        'stats.weightReceived': admin.firestore.FieldValue.increment(1),
      },
      { merge: true },
    );
  });

  return { ok: true };
});

export const boostWithCoin = onCall(async (req) => {
  assertAuthed(req.auth);
  const uid = req.auth.uid;
  await getUser(uid); // ensure exists

  const messageId =
    typeof req.data?.messageId === 'string' ? req.data.messageId : '';
  if (!messageId) {
    throw new HttpsError('invalid-argument', 'messageId required.');
  }

  const msgRef = db.collection('global_chat').doc(messageId);
  const userRef = db.collection('users').doc(uid);

  await db.runTransaction(async (tx) => {
    const userSnap = await tx.get(userRef);
    if (!userSnap.exists) throw new HttpsError('not-found', 'User missing.');
    const user = userSnap.data()!;
    const coins = Number(user.coins ?? 0);
    if (coins < 1) {
      throw new HttpsError('failed-precondition', 'Not enough coins.');
    }

    const msgSnap = await tx.get(msgRef);
    if (!msgSnap.exists) throw new HttpsError('not-found', 'Message not found.');
    const msg = msgSnap.data()!;

    const authorUid = String(msg.uid ?? '');
    if (!authorUid) throw new HttpsError('failed-precondition', 'Bad message.');

    const coinBoosts = Number(msg.coinBoosts ?? 0);
    const weight = Number(msg.weight ?? 0);
    const pinnedUntil = msg.pinnedUntil as admin.firestore.Timestamp | undefined;
    const pinnedUntilSec = pinnedUntil ? pinnedUntil.seconds : null;

    const nextCoinBoosts = coinBoosts + 1;
    const nextWeight = weight + 3;
    const nextPinnedUntilSec = computeNextPinnedUntilSeconds(
      pinnedUntilSec,
      nextWeight,
      COIN_ADD_SECONDS,
    );

    tx.set(
      userRef,
      {
        coins: admin.firestore.FieldValue.increment(-1),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );

    tx.set(
      msgRef,
      {
        coinBoosts: nextCoinBoosts,
        weight: nextWeight,
        ...(nextPinnedUntilSec != null
          ? {
              pinnedUntil: admin.firestore.Timestamp.fromMillis(
                nextPinnedUntilSec * 1000,
              ),
            }
          : {}),
      },
      { merge: true },
    );

    tx.set(
      db.collection('users').doc(authorUid),
      {
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        'stats.coinBoostsReceived': admin.firestore.FieldValue.increment(1),
        'stats.weightReceived': admin.firestore.FieldValue.increment(3),
      },
      { merge: true },
    );
  });

  return { ok: true };
});

// Development-only helper to simulate buying coins without payment wiring.
export const grantCoinsDev = onCall(async (req) => {
  assertAuthed(req.auth);
  const uid = req.auth.uid;
  const amount = Number(req.data?.amount ?? 0);
  if (!Number.isFinite(amount) || amount <= 0 || amount > 100000) {
    throw new HttpsError('invalid-argument', 'Invalid amount.');
  }
  await db.collection('users').doc(uid).set(
    {
      coins: admin.firestore.FieldValue.increment(amount),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true },
  );
  return { ok: true };
});

// Development-only helper to simulate subscription without billing wiring.
export const setSubscriberDev = onCall(async (req) => {
  assertAuthed(req.auth);
  const uid = req.auth.uid;
  const value = Boolean(req.data?.value ?? false);
  await db.collection('users').doc(uid).set(
    {
      isSubscriber: value,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true },
  );
  return { ok: true };
});

