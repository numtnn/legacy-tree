# 🌿 Legacy Tree — ต้นไม้แห่งมรดก

> ทิ้งสิ่งที่สวยงามไว้เบื้องหลัง

## Stack
- **Next.js 14** (App Router)
- **TypeScript**
- **Tailwind CSS** + ฟอนต์ Kanit
- **Supabase** (Auth, Database, Storage)
- **Deploy:** Vercel (1 คลิก)

---

## 🚀 วิธีเริ่มใช้งาน

### 1. ติดตั้ง dependencies
```bash
npm install
```

### 2. สร้าง Supabase project
1. ไปที่ [supabase.com](https://supabase.com) → สร้าง project ใหม่
2. ไปที่ **SQL Editor** → วางและรัน `supabase-schema.sql` ทั้งหมด
3. ไปที่ **Settings → API** → คัดลอก URL และ anon key

### 3. ตั้งค่า environment variables
```bash
cp .env.local.example .env.local
```
แก้ไข `.env.local`:
```
NEXT_PUBLIC_SUPABASE_URL=https://xxxxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbGci...
SUPABASE_SERVICE_ROLE_KEY=eyJhbGci...
```

### 4. รันโปรเจกต์
```bash
npm run dev
```
เปิด [http://localhost:3000](http://localhost:3000)

---

## 📁 โครงสร้างโปรเจกต์

```
src/
├── app/
│   ├── auth/login/          # หน้า Login / Signup
│   └── dashboard/
│       ├── page.tsx         # หน้าภาพรวม
│       ├── memories/        # ความทรงจำ
│       ├── messages/        # ข้อความ & บทชีวิต
│       ├── assets/          # ทรัพย์สิน & คลังลับ
│       ├── lessons/         # บทเรียนชีวิต
│       ├── family/          # ประวัติครอบครัว
│       ├── future/          # จดหมายอนาคต
│       └── protocol/        # Death Protocol
├── components/
│   └── layout/Sidebar.tsx   # Navigation
├── lib/supabase/            # Supabase client
└── types/index.ts           # TypeScript types
```

---

## ☁️ Deploy บน Vercel

```bash
# ติดตั้ง Vercel CLI
npm i -g vercel

# Deploy
vercel
```

หรือ push ขึ้น GitHub แล้ว import ที่ [vercel.com](https://vercel.com)
อย่าลืมใส่ Environment Variables ใน Vercel dashboard ด้วย

---

## ฟีเจอร์ที่มีแล้ว ✅

| ฟีเจอร์ | สถานะ |
|---------|-------|
| Auth (Login / Signup) | ✅ |
| Dashboard ภาพรวม + Progress | ✅ |
| ความทรงจำ (แบ่งช่วงชีวิต) | ✅ |
| บทอัตชีวประวัติ (เขียน/แก้ไข) | ✅ |
| บทเรียนชีวิต + คลังค่านิยม | ✅ |
| รายการทรัพย์สิน | ✅ |
| ประวัติครอบครัว + Tree view | ✅ |
| จดหมายอนาคต (Date & Milestone) | ✅ |
| Death Protocol (Guardians, Conditions, Switch) | ✅ |
| Row Level Security (RLS) | ✅ |

## ฟีเจอร์ที่พัฒนาต่อได้ 🔮

- อัปโหลดไฟล์จริง (รูป, วิดีโอ, เสียง) ผ่าน Supabase Storage
- Scheduled email delivery ผ่าน Supabase Edge Functions + Resend
- Inactivity check cron job
- Guardian confirmation flow (email invite)
- Client-side encryption สำหรับ Vault
