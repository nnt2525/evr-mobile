---
name: evr-setup
description: ตั้งเครื่องของสมาชิกหลัง clone repo EVR Mobile ครั้งแรก แล้วรันแอปให้ขึ้น
disable-model-invocation: true
---

# ตั้งเครื่องครั้งแรก

1. ถามว่าเป็นอัง กิต หรือนนท์ แล้วอ่าน `docs/people/<ชื่อ>.md`
2. ตรวจ `git --version`, `flutter --version`, `flutter doctor` รายงานเป็นตาราง โปรแกรมที่ขาดให้บอกคำสั่งแล้วให้เจ้าของเครื่องติดตั้งเอง รุ่น Flutter ต้องตรงกับ `app/.fvmrc` ถ้าไม่ตรงใช้ FVM: `dart pub global activate fvm` แล้วในโฟลเดอร์ `app` รัน `fvm install`
3. ดู `git config user.name` และ `user.email` ถามให้แน่ใจว่าเป็นอีเมลที่ใช้กับ GitHub ของคนนี้ ไม่งั้นงานจะไม่ขึ้นชื่อเจ้าตัว บอกด้วยว่า repo เป็น public คนอื่นเห็นอีเมลนี้ได้ ใช้อีเมลที่ลงท้ายด้วย `@users.noreply.github.com` แทนได้ (วิธีอยู่ใน `docs/git.md`)
4. ในโฟลเดอร์ `app` รัน `flutter pub get` แล้ว `flutter run` บน emulator หรือมือถือ ล็อกอินด้วยบัญชีใน `docs/mock_data.json`
5. พาอ่าน `docs/skeleton.md` แบบสรุป เปิดให้ดูว่าหน้าแรกของคนนี้อยู่ไฟล์ไหน ข้อมูลมาจากไหน แล้วถามกลับ 2 ข้อ
6. ซ้อมส่งงานหนึ่งรอบ: สร้าง branch `setup/<ชื่อ>` เพิ่มหนึ่งแถวใน `docs/ai_usage/<ชื่อ>.md` commit แล้ว**หยุดถาม**ก่อน push และเปิด Pull Request
7. ปิดท้ายว่าควรเริ่มหน้าไหนก่อนตามตารางเวลาในคู่มือของคนนั้น และพิมพ์คำสั่งอะไร
