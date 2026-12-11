import * as admin from "firebase-admin";
import {createHmac, randomInt, timingSafeEqual} from "crypto";
import {onCall, HttpsError} from "firebase-functions/v2/https";
import {setGlobalOptions} from "firebase-functions/v2";

setGlobalOptions({region: "europe-west1"});

admin.initializeApp();
const db = admin.firestore();

type PrizeDoc = {
  name?: string;
  probability?: number;
  remainingQuantity?: number;
  active?: boolean;
};

type StoreSettings = {
  campaignActive?: boolean;
  maxSpins?: number;
};

/**
 * Optional Telegram Mini App initData validation.
 * Set token: firebase functions:secrets:set TELEGRAM_BOT_TOKEN
 */
function validateTelegramInitData(initData: string, botToken: string): {
  id: string;
  firstName: string;
  username: string;
} {
  const params = new URLSearchParams(initData);
  const hash = params.get("hash");
  if (!hash) {
    throw new HttpsError("unauthenticated", "Telegram initData hash yo‘q.");
  }
  params.delete("hash");

  const dataCheckString = [...params.entries()]
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([k, v]) => `${k}=${v}`)
    .join("\n");

  const secretKey = createHmac("sha256", "WebAppData").update(botToken).digest();
  const computed = createHmac("sha256", secretKey)
    .update(dataCheckString)
    .digest("hex");

  const a = Buffer.from(computed, "hex");
  const b = Buffer.from(hash, "hex");
  if (a.length !== b.length || !timingSafeEqual(a, b)) {
    throw new HttpsError("unauthenticated", "Telegram initData yaroqsiz.");
  }

  const authDate = Number(params.get("auth_date") || "0");
  const now = Math.floor(Date.now() / 1000);
  if (!authDate || now - authDate > 86400) {
    throw new HttpsError("unauthenticated", "Telegram initData eskirgan.");
  }

  const userRaw = params.get("user");
  if (!userRaw) {
    throw new HttpsError("unauthenticated", "Telegram user topilmadi.");
  }
  const user = JSON.parse(userRaw) as {
    id: number;
    first_name?: string;
    username?: string;
  };

  return {
    id: String(user.id),
    firstName: user.first_name || "User",
    username: user.username || "",
  };
}

function pickPrize(
  prizes: Array<{id: string; probability: number; name: string}>,
): {id: string; name: string} {
  const weights = prizes.map((p) => Math.max(0, Math.round(p.probability * 1000)));
  const total = weights.reduce((sum, w) => sum + w, 0);
  if (total <= 0) {
    throw new HttpsError("failed-precondition", "Faol sovrin ehtimolligi yo‘q.");
  }
  let cursor = randomInt(0, total);
  for (let i = 0; i < prizes.length; i++) {
    cursor -= weights[i];
    if (cursor < 0) {
      return {id: prizes[i].id, name: prizes[i].name};
    }
  }
  const last = prizes[prizes.length - 1];
  return {id: last.id, name: last.name};
}

/**
 * Server-side Lucky Wheel spin.
 * Body: { telegramId?, userName?, initData? }
 *
 * Winner selection + stock decrement + spin limit are transactional.
 */
export const spinWheel = onCall({cors: true}, async (request) => {
  const settingsSnap = await db.collection("settings").doc("store").get();
  const settings = (settingsSnap.data() || {}) as StoreSettings;

  if (!settings.campaignActive) {
    throw new HttpsError("failed-precondition", "Aksiya hozircha to‘xtatilgan.");
  }

  const maxSpins = Number(settings.maxSpins ?? 1);
  if (maxSpins < 0) {
    throw new HttpsError("failed-precondition", "maxSpins noto‘g‘ri.");
  }

  let telegramId = String(request.data?.telegramId || "").trim();
  let userName = String(request.data?.userName || "").trim() || "User";
  const initData = String(request.data?.initData || "").trim();

  const botToken = process.env.TELEGRAM_BOT_TOKEN || "";
  if (initData) {
    if (!botToken) {
      throw new HttpsError(
        "failed-precondition",
        "TELEGRAM_BOT_TOKEN serverda sozlanmagan.",
      );
    }
    const tg = validateTelegramInitData(initData, botToken);
    telegramId = tg.id;
    userName = tg.firstName;
  }

  if (!telegramId) {
    throw new HttpsError("invalid-argument", "telegramId yoki initData kerak.");
  }

  const userRef = db.collection("users").doc(telegramId);

  const result = await db.runTransaction(async (tx) => {
    const userSnap = await tx.get(userRef);
    const spinsUsed = Number(userSnap.data()?.spinsUsed || 0);
    if (spinsUsed >= maxSpins) {
      throw new HttpsError(
        "resource-exhausted",
        `Aylantirish limiti tugadi (${maxSpins}).`,
      );
    }

    const prizesSnap = await tx.get(db.collection("sovrunlar"));
    const eligible = prizesSnap.docs
      .map((doc) => {
        const data = doc.data() as PrizeDoc;
        return {
          id: doc.id,
          name: String(data.name || "Sovrin"),
          probability: Number(data.probability || 0),
          remainingQuantity: Number(data.remainingQuantity || 0),
          active: data.active === true,
        };
      })
      .filter((p) => p.active && p.remainingQuantity > 0 && p.probability > 0);

    if (eligible.length === 0) {
      throw new HttpsError("resource-exhausted", "Mavjud sovrin qolmadi.");
    }

    const selected = pickPrize(
      eligible.map((p) => ({
        id: p.id,
        name: p.name,
        probability: p.probability,
      })),
    );

    const prizeRef = db.collection("sovrunlar").doc(selected.id);
    const prizeSnap = prizesSnap.docs.find((d) => d.id === selected.id);
    if (!prizeSnap) {
      throw new HttpsError("not-found", "Sovrin topilmadi.");
    }
    const prize = prizeSnap.data() as PrizeDoc;
    const remaining = Number(prize.remainingQuantity || 0);
    if (prize.active !== true || remaining <= 0) {
      throw new HttpsError("aborted", "Sovrin zaxirasi tugagan. Qayta urinib ko‘ring.");
    }

    const winnerRef = db.collection("winners").doc();
    const spinRef = db.collection("spins").doc();
    const now = admin.firestore.FieldValue.serverTimestamp();

    tx.set(
      userRef,
      {
        telegramId,
        name: userName,
        spinsUsed: spinsUsed + 1,
        updatedAt: now,
        createdAt: userSnap.exists ? userSnap.data()?.createdAt || now : now,
      },
      {merge: true},
    );

    tx.update(prizeRef, {
      remainingQuantity: remaining - 1,
      updatedAt: now,
    });

    tx.set(winnerRef, {
      userName,
      telegramId,
      prizeId: selected.id,
      prizeName: String(prize.name || selected.name),
      wonAt: now,
      claimed: false,
      claimedAt: null,
      claimedBy: null,
      uid: request.auth?.uid || null,
    });

    tx.set(spinRef, {
      telegramId,
      uid: request.auth?.uid || null,
      prizeId: selected.id,
      prizeName: String(prize.name || selected.name),
      createdAt: now,
    });

    return {
      winnerId: winnerRef.id,
      prizeId: selected.id,
      prizeName: String(prize.name || selected.name),
      remainingQuantity: remaining - 1,
      spinsUsed: spinsUsed + 1,
      maxSpins,
    };
  });

  return result;
});

/**
 * Manual Instagram confirmation for admins.
 * Instagram API orqali avtomatik tekshiruv yo‘q — soxta tekshiruv yaratilmagan.
 */
export const confirmInstagramFollowManual = onCall({cors: true}, async (request) => {
  if (!request.auth?.uid) {
    throw new HttpsError("unauthenticated", "Login qiling.");
  }
  const adminSnap = await db.collection("admins").doc(request.auth.uid).get();
  if (!adminSnap.exists) {
    throw new HttpsError("permission-denied", "Faqat admin.");
  }

  const telegramId = String(request.data?.telegramId || "").trim();
  const confirmed = request.data?.confirmed === true;
  if (!telegramId) {
    throw new HttpsError("invalid-argument", "telegramId kerak.");
  }

  await db.collection("users").doc(telegramId).set(
    {
      instagramFollowConfirmed: confirmed,
      instagramConfirmedAt: admin.firestore.FieldValue.serverTimestamp(),
      instagramConfirmedBy: request.auth.uid,
    },
    {merge: true},
  );

  return {ok: true, telegramId, confirmed};
});
