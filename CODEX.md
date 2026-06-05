# MAHALLA APP — GitHub Codex Qo'llanmasi

## Loyiha Haqida

**Mahalla** — O'zbekiston tumanlari uchun mahalliy Super App.
- Flutter (Android + iOS)
- Supabase (PostgreSQL + Auth + Storage + Realtime)
- OTP telefon autentifikatsiya

---

## Texnik Stack

| Qism | Texnologiya |
|------|-------------|
| Mobile | Flutter 3.24 |
| Backend | Supabase |
| Database | PostgreSQL 16 |
| Auth | Supabase Phone OTP |
| Storage | Supabase Storage |
| State | Flutter BLoC |
| Navigation | go_router 14 |

---

## Loyiha Tuzilmasi

```
lib/
├── main.dart                    # Entry point
├── app.dart                     # MaterialApp.router
├── core/
│   ├── config/
│   │   ├── app_config.dart      # Supabase URL va Keys
│   │   └── router.dart          # go_router konfiguratsiya
│   └── theme/
│       ├── app_colors.dart      # Rang palitasi
│       └── app_theme.dart       # Material tema
├── presentation/
│   ├── auth/                    # Kirish sahifalari
│   ├── home/                    # Bosh sahifa (feed)
│   ├── listings/                # E'lonlar
│   ├── business/                # Biznes profillar
│   ├── chat/                    # Real-time xabarlar
│   ├── profile/                 # Foydalanuvchi profili
│   ├── location/                # Geo tanlash
│   └── main_shell/              # Bottom navigation
└── widgets/                     # Umumiy widgetlar
```

---

## Muhit Sozlash

### 1. Flutter O'rnatish
```bash
# flutter.dev/docs/get-started/install
flutter --version  # 3.24.x bo'lishi kerak
```

### 2. Supabase Sozlash
`lib/core/config/app_config.dart` faylida:
```dart
static const String supabaseUrl    = 'https://YOUR_PROJECT.supabase.co';
static const String supabaseAnonKey = 'YOUR_ANON_KEY';
```

**Hozirgi loyiha:**
- URL: `https://laqsrobytlwxvmlfiati.supabase.co`
- Anon Key: `sb_publishable_1sfA71m7cDwpIyxcN24ZxA_mRpZc1RF`

### 3. Phone Auth Yoqish (MUHIM)
```
supabase.com/dashboard/project/laqsrobytlwxvmlfiati/auth/providers
→ Phone → Toggle ON → Save
```

### 4. Firebase (Push Notifications)
```bash
# google-services.json faylini android/app/ ga qo'ying
# console.firebase.google.com dan yuklab olinadi
```

---

## Ishga Tushirish

```bash
flutter pub get
flutter run                        # Debug
flutter build apk --release        # APK build
```

---

## Database Schema

`supabase_schema.sql` — barcha jadvallar, RLS policies, geo ma'lumotlar

Yangi Supabase loyihasiga yuklash:
```bash
python run_sql.py   # avtomatik yuklash skripti
```

---

## Asosiy Modullar

### Auth Flow
```
Phone → OTP (SMS) → Location → Home
```

### E'lon Joylash
```
PostListingPage → Kategoriya → Narx → Aloqa → Supabase
```

### Real-time Chat
```
Supabase Realtime WebSocket → messages jadval → LiveStream
```

### Stories
```
24 soat muddatli → Supabase Storage → Feed'da ko'rinadi
```

---

## Keyingi Vazifalar (TODO)

- [ ] SMS provider (Eskiz.uz) ulash
- [ ] Firebase Push Notifications
- [ ] iOS versiyasi
- [ ] Taxi moduli
- [ ] Payment (Click/Payme)
- [ ] Admin panel deploy
- [ ] Ko'p tuman qo'shish

---

## Codex / AI Uchun Kontekst

Bu Flutter loyiha O'zbekistoning Oqdaryo tumani uchun yozilgan.
Asosiy til: O'zbek (uz). Ikkinchi til: Rus (ru).
Barcha UI matnlari o'zbek tilida bo'lishi kerak.

**Muhim qoidalar:**
- AppColors faylidan rang ishlatish
- AppTheme tema sozlamalaridan foydalanish
- Supabase PostgREST orqali barcha DB so'rovlar
- BLoC pattern state management uchun
- go_router barcha navigatsiya uchun

---

*Mahalla App — O'z mahallangda bo'l* 🏘️
