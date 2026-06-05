# 🏘️ Mahalla App

**O‘zbekiston tumanlari uchun mahalliy Super App**

[![Flutter](https://img.shields.io/badge/Flutter-3.24-blue.svg)](https://flutter.dev)
[![Supabase](https://img.shields.io/badge/Supabase-2.14-green.svg)](https://supabase.com)

## Haqida

Mahalla — O‘zbekistoning **Oqdaryo tumani** uchun yaratilgan mahalliy Super App.
Bir ilovada barcha mahalliy xizmatlar: savdo, biznes, taxi, yangiliklar.

## Xususiyatlar

- 📱 **Marketplace** — Elektronika, ko‘chmas mulk, avtomobil e’lonlari
- 🏪 **Biznes Profil** — Do‘konlar, kafelar, ustalar
- 💬 **Real-time Chat** — Sotuvchi bilan to‘g‘ridan muloqot
- 📸 **Stories** — 24 soatlik e’lonlar (Instagram uslubida)
- 🚗 **Taxi** — Mahalliy haydovchilar
- 📍 **Geo Tanlash** — Viloyat → Tuman → Mahalla

## Texnik Stack

| Qism | Texnologiya |
|------|-------------|
| Mobile | Flutter 3.24 (Android + iOS) |
| Backend | Supabase (PostgreSQL + Auth + Storage + Realtime) |
| State | Flutter BLoC |
| Navigation | go_router 14 |
| Auth | SMS OTP (Phone Auth) |

## Ishga Tushirish

```bash
git clone https://github.com/nadiadogafurov-hash/mahalla-app
cd mahalla-app
flutter pub get
flutter run
```

## Supabase

- URL: `https://laqsrobytlwxvmlfiati.supabase.co`
- Schema: `supabase_schema.sql`
- Qo‘shimcha: `CODEX.md` faylini o‘qing

## Loyiha Tuzilmasi

```
lib/
├── core/config/        # Router, AppConfig
├── core/theme/         # Ranglar, Tema
├── presentation/
│   ├── auth/          # Kirish (OTP)
│   ├── home/          # Bosh sahifa + Stories
│   ├── listings/      # E’lonlar (CRUD)
│   ├── business/      # Biznes profillar
│   ├── chat/          # Real-time xabarlar
│   └── profile/       # Foydalanuvchi profili
└── widgets/           # Umumiy widgetlar
```

---
*Mahalla App — O‘z mahallangda bo‘l 🏘️ | Flutter + Supabase | 2026*
