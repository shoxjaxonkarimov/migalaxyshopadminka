# MIGALAXYSHOP Admin Panel

Flutter Admin Panel + Firebase (Auth, Firestore, Storage) + Lucky Wheel Cloud Functions.

**Firebase project:** `baraban-b501c`

## Stack

- Flutter (Admin UI)
- Firebase Authentication (email/password)
- Cloud Firestore
- Firebase Storage (`prizes/`, `branding/`, `banners/`)
- Cloud Functions (`spinWheel`, `confirmInstagramFollowManual`)

## 1. Talablar

- Flutter SDK
- Node.js 20+
- Firebase CLI (`npm i -g firebase-tools`)
- (ixtiyoriy) FlutterFire CLI: `dart pub global activate flutterfire_cli`

## 2. Firebase login va loyiha

```bash
firebase login
firebase use baraban-b501c
firebase projects:list
```

Agar login ochilmasa, brauzerda Google hisobiga kiring.

## 3. Flutter bog‘liqliklar

```bash
flutter pub get
```

`lib/firebase_options.dart` allaqachon `baraban-b501c` web config bilan to‘ldirilgan.

Android/iOS uchun Firebase Console’da alohida app yaratib `appId` ni yangilang yoki:

```bash
flutterfire configure --project=baraban-b501c
```

## 4. Birinchi adminni yaratish (muhim)

1. Firebase Console → **Authentication** → **Email/Password** provayderini yoqing.
2. Rules ni deploy qiling (`firebase deploy --only firestore:rules`).
3. Admin panelni oching (`flutter run -d chrome`).
4. Ilova **“Birinchi adminni yarating”** rejimini ko‘rsatadi.
5. O‘zingiz email + parol tanlab **Admin yaratish** bosing.

Tayyor default email/parol yo‘q. Keyingi kirishlarda shu hisob bilan kirasiz.

> Faqat `admins/{uid}` hujjati bor foydalanuvchi admin panelga kira oladi.

## 5. Boshlang‘ich settings hujjati

Firestore’da `settings/store` yarating:

```json
{
  "storeName": "MIGALAXYSHOP",
  "telegramLink": "",
  "telegramUsername": "",
  "instagramLink": "",
  "maxSpins": 1,
  "campaignActive": false,
  "storeLogo": "",
  "campaignBanner": ""
}
```

## 6. Security Rules deploy

```bash
firebase deploy --only firestore:rules,storage
```

## 7. Cloud Functions deploy

> Cloud Functions odatda **Blaze (pay-as-you-go)** tarifini talab qiladi.
> Billingni ruxsatsiz yoqmang. Blaze yoqilgach:

```bash
cd functions
npm install
npm run build
cd ..
firebase deploy --only functions
```

Telegram Mini App uchun bot token:

```bash
firebase functions:secrets:set TELEGRAM_BOT_TOKEN
```

Keyin `functions/src/index.ts` dagi `spinWheel` ga secret ulashni deploy oldidan sozlang.

### Lucky Wheel chaqirish (foydalanuvchi ilovasi)

```js
const spinWheel = firebase.functions().httpsCallable('spinWheel');
const result = await spinWheel({
  // Mini App:
  initData: window.Telegram.WebApp.initData,
  // yoki oddiy test:
  // telegramId: '123456',
  // userName: 'Ali',
});
```

Server:

- `campaignActive` tekshiradi
- `maxSpins` tekshiradi
- faqat `active && remainingQuantity > 0` sovrinlardan tanlaydi
- `remainingQuantity` ni transaction ichida kamaytiradi
- `winners` va `spins` yozadi

Frontend g‘olib tanlamasin.

## 8. Admin panelni ishga tushirish

```bash
flutter run -d chrome
# yoki
flutter run -d windows
```

## 9. Web build + Hosting

```bash
flutter build web
firebase deploy --only hosting
```

## 10. Instagram

Instagram obunasini API orqali ishonchli avtomatik tekshirib bo‘lmaydi.
Shuning uchun soxta auto-check yo‘q. Admin qo‘lda tasdiqlaydi:

- Callable: `confirmInstagramFollowManual`
- Body: `{ telegramId, confirmed: true }`

## 11. Telegram kanal a’zoligi

Agar kanal a’zoligi tekshirilsa:

1. Botni kanalga **admin** qiling.
2. Bot token faqat Cloud Functions secret’da saqlansin.
3. `initData` ni faqat serverda verify qiling.

## 12. Asosiy kolleksiyalar

| Collection | Vazifa |
|---|---|
| `admins/{uid}` | Admin huquqi |
| `prizes/{id}` | Sovrinlar CRUD |
| `settings/store` | Do‘kon / aksiya sozlamalari |
| `winners/{id}` | G‘oliblar + claimed |
| `users/{telegramId}` | spinsUsed va profil |
| `spins/{id}` | Aylantirish tarixi |

## 13. Xavfsizlik qoidalari

- Oddiy foydalanuvchi `prizes` / `settings` yozolmaydi
- `winners` yaratish faqat Cloud Functions (Admin SDK)
- Admin faqat `claimed/claimedAt/claimedBy` ni, va faqat bir marta o‘zgartira oladi
- Storage upload faqat admin + image + max 5MB
