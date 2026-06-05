# GitHub ga Push Qilish — Qo'llanma

## 1. GitHub da Repo Yaratish

1. github.com ga kiring
2. "New repository" tugmasini bosing
3. Repository name: `mahalla-app`
4. Description: `Mahalla — O'zbekiston mahalliy Super App`
5. Private: belgilang (xohlasangiz)
6. "Create repository" bosing

## 2. Terminal da Push Qilish

```bash
cd C:\Loyiha\mahalla_app

# GitHub remote qo'shish (USERNAME ni o'zgartiring)
git remote add origin https://github.com/USERNAME/mahalla-app.git

# Push qilish
git branch -M main
git push -u origin main
```

## 3. GitHub Codex (Copilot) Ulash

GitHub repository ochilgach:
1. "Code" tugmasi → Codespaces → "Create codespace on main"
2. Codespace ichida terminal oching:
   ```bash
   flutter pub get
   flutter analyze
   ```

---

## OTP (SMS Auth) Yoqish — 1 QADAM

Bu MUHIM! SMS olmasa kirish bo'lmaydi:

```
1. supabase.com/dashboard/project/laqsrobytlwxvmlfiati/auth/providers
2. "Phone" bo'limini toping
3. Toggle ni "Enable" qiling
4. "Save" bosing
```

Shundan keyin test qilish:
- OTP kod Supabase Auth Logs'da ko'rinadi
- `supabase.com/dashboard/project/laqsrobytlwxvmlfiati/auth/logs`

---

## Eskiz.uz SMS (Bepul, O'zbekiston)

1. eskiz.uz ga ro'yxatdan o'ting (bepul)
2. API login va API password oling
3. Supabase da:
   - Authentication → Providers → Phone
   - Provider: Custom HTTP
   - URL: `https://notify.eskiz.uz/api/message/sms/send`
   - Body: `{"mobile_phone": "{{ .Phone }}", "message": "Mahalla: {{ .OTP }}", "from": "4546"}`
   - Headers: `Authorization: Bearer YOUR_ESKIZ_TOKEN`

---

## Loyiha Ma'lumotlari

| Parametr | Qiymat |
|----------|--------|
| Supabase URL | https://laqsrobytlwxvmlfiati.supabase.co |
| Anon Key | sb_publishable_1sfA71m7cDwpIyxcN24ZxA_mRpZc1RF |
| DB Host | db.laqsrobytlwxvmlfiati.supabase.co |
| Region | Singapore |

---

*Saqlang: Service Role Key (sb_secret_...) ni hech qachon GitHub ga yuklamang!*
