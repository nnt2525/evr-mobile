---
name: evr-create
description: สร้าง repo ของแอป EVR Mobile ครั้งแรก ตั้งแต่โครงแอปจนขึ้น GitHub ให้นนท์รันคนเดียวครั้งเดียว
disable-model-invocation: true
---

# สร้าง repo EVR Mobile

โฟลเดอร์นี้มีเอกสาร ภาพหน้าจอ และกติกาครบแล้ว งานคือสร้างโครงแอป `app/` คัดลอก `backend/` จากโปรเจกต์ 1 แล้วเอาขึ้น GitHub

อ่านก่อนเริ่ม: `CLAUDE.md`, `docs/pages.md`, `docs/people/` ทั้งสามไฟล์, `docs/api.md`, `docs/database.md`, `docs/mock_data.json`

กติกาของงานนี้

- ทำทีละขั้นตามลำดับ จบแต่ละขั้นให้ commit แล้วสรุปเป็นภาษาไทยง่าย ๆ ไม่เกิน 3 บรรทัด
- ทำเฉพาะโครงกลางกับหน้า G01 หน้าอื่นเป็นหน้าเปล่าที่กดไปถึงได้ เจ้าของหน้าต้องทำและอธิบายเอง
- เจอคำว่า **หยุดถาม** ต้องหยุดรอคำตอบจริง ๆ
- คำสั่งเดิมพลาดสองครั้ง ให้หยุด บอกว่าติดอะไร และเสนอทางเลือก
- โปรแกรมที่ขาด ให้บอกคำสั่งติดตั้งแล้วให้ผู้ใช้รันเอง

## ขั้น 1 ตรวจเครื่อง

รัน `git --version`, `flutter --version`, `flutter doctor`, `gh auth status`, `go version`, `docker --version` แล้วรายงานเป็นตาราง มี / ไม่มี / ต้องทำอะไร

- ต้องมีก่อนไปต่อ: git, Flutter, Android SDK และ emulator หรือมือถือหนึ่งเครื่อง
- ใช้ Flutter **3.38.9** ทั้งกลุ่ม ชุด package ในขั้น 3 ตรวจแล้วว่าเข้ากับรุ่นนี้ ถ้าเครื่องเป็นรุ่นอื่นให้ใช้ FVM ตามสไลด์ Chapter 1: `dart pub global activate fvm` แล้ว `fvm install 3.38.9`
- `gh` ยังไม่ล็อกอิน ให้ผู้ใช้รัน `gh auth login` เองในหน้าต่างอื่น ห้ามขอโทเคนในแชต
- Go กับ Docker ขาดได้ ใช้ตอนทำ backend

ดู `git config user.name` และ `user.email` ว่าเป็นบัญชี GitHub ของผู้ใช้ ถ้าว่างให้ถามแล้วตั้ง

## ขั้น 2 หยุดถาม 3 ข้อ

1. ชื่อ repo และให้เป็น public หรือ private เสนอ `evr-mobile` แบบ public เพราะต้องส่งลิงก์ให้อาจารย์เปิดดูใน Teams บอกผู้ใช้ด้วยว่า public แปลว่าใครก็เปิดดูได้ รวมถึงชื่อและรหัสนิสิตใน PDF รายงาน ถ้าเลือก private ต้องเชิญอาจารย์เข้า repo เอง
2. `applicationId` เสนอ `com.cpeup.evr` คือชื่อประจำตัวแอปบน Play Store เปลี่ยนไม่ได้หลังอัปขึ้นไปแล้ว ถามว่าทั้งสามคนตกลงชื่อนี้หรือยัง
3. ชื่อบัญชี GitHub ของอังกับกิต (ข้ามได้ เชิญทีหลังได้)

ได้คำตอบแล้ว `git init -b main` และ commit แรก: `docs: เอกสาร mockup และกติกาของกลุ่ม`

## ขั้น 3 สร้างแอปเปล่า

```
flutter create --org com.cpeup --project-name evr --platforms android app
```

ถ้าผู้ใช้เลือก `applicationId` อื่น ให้ปรับ `--org` และ `--project-name` ให้ออกมาตรงกัน สร้าง `app/.fvmrc` เป็น `{"flutter": "3.38.9"}`

เขียนส่วนนี้ใน `app/pubspec.yaml` โดยตรง แล้ว `flutter pub get` (อย่าใช้ `flutter pub add` กับเครื่องหมาย `^` บน Windows เครื่องหมายอาจหาย)

```yaml
environment:
  sdk: ^3.10.0

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  intl: any
  go_router: ^17.0.0
  provider: ^6.1.5
  dio: ^5.9.0
  flutter_secure_storage: ^11.2.0
  sqflite: ^2.4.2
  path: ^1.9.1
  path_provider: ^2.1.5
  shared_preferences: ^2.5.3
  mobile_scanner: ^7.5.1
  qr_flutter: ^4.1.0
  permission_handler: ^12.0.1
  image_picker: ^1.2.3
  just_audio: ^0.10.6
  fl_chart: ^1.3.2
  url_launcher: ^6.3.1
  firebase_core: ^5.1.0
  firebase_messaging: ^17.0.1
  flutter_local_notifications: ^22.3.3
  timezone: ^0.11.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  flutter_launcher_icons: ^0.14.4
```

โหลดแอปตัวอย่างของอาจารย์ไว้ดูนอก repo ในโฟลเดอร์ชั่วคราวของเครื่อง: `https://github.com/wattanapong/226314-Project-Example` ใช้ดูวิธีตั้งค่าและรูปแบบโค้ด

ตั้งค่า Android ตามแอปตัวอย่างนั้น:

- `build.gradle.kts`: Java 17, เปิด core library desugaring (`desugar_jdk_libs:2.1.4`), ใช้ปลั๊กอิน google-services เฉพาะเมื่อมีไฟล์ `google-services.json`, อ่านกุญแจเซ็นแอปจาก `key.properties` เฉพาะเมื่อมีไฟล์
- `AndroidManifest.xml`: ชื่อแอป `EVR`, สิทธิ์ INTERNET CAMERA POST_NOTIFICATIONS RECEIVE_BOOT_COMPLETED, ตัวรับการแจ้งเตือนที่ตั้งเวลาไว้, meta-data `firebase_messaging_installation_id_enabled`, ช่องแจ้งเตือนเริ่มต้นชื่อ `emergency`, `<queries>` สำหรับลิงก์ `https` และการโทร `tel`
- ไม่ขอสิทธิ์ SCHEDULE_EXACT_ALARM เพราะ Google Play จำกัด

สร้าง `.vscode/launch.json` ให้กด F5 ได้สองแบบ: ใช้ข้อมูลจำลอง และต่อ backend ในเครื่อง

`flutter build apk --debug` ต้องผ่านก่อน commit

## ขั้น 4 โครงกลาง

แยก commit ตามข้อ ทุกไฟล์มีคอมเมนต์ภาษาไทยสั้น ๆ บอกว่าทำหน้าที่อะไร

**4.1 หน้าตา** `theme.dart`, `utils/format.dart`, `widgets/`

- ฟอนต์ IBM Plex Sans Thai คัดลอกจาก `design/assets/fonts/` ไป `app/assets/fonts/` พร้อม `OFL.txt`
- สีจาก mockup: หลัก `0B6BCB` · ฉุกเฉิน `B91C1C` · สำเร็จ `15803D` · เตือน `92400E` บน `FEF3C7` · พื้นหลัง `F4F6FA` · ตัวหนังสือ `0F172A` · รอง `64748B` · เส้น `E2E8F0` · ป้ายแดง `991B1B` บน `FEE2E2` · ป้ายเขียว `166534` บน `DCFCE7`
- widget กลาง: การ์ด, ป้ายสถานะ, วงกลมตัวอักษรแรกของชื่อ, การ์ดตัวเลข, ช่องค้นหา, แถบตัวกรอง, หัวข้อส่วน, กล่องยืนยัน, `AsyncView`, `EmptyView`, `ErrorView`, ตัวเล่นเสียง
- `format.dart`: วันที่ไทยแบบ พ.ศ., "วันนี้/เมื่อวาน", เวลา, แปลงระดับไมค์เป็น dB ตาม `docs/api.md`

**4.2 ข้อมูล** `models/`, `data/`

- คัดลอก `docs/mock_data.json` ไป `app/assets/mock/` และ `design/assets/sample_alert.wav` ไป `app/assets/audio/`
- repository แยกตามเรื่อง: auth alert patient care_note audio device user announcement round inbox admin ชื่อคำสั่งดูจากบรรทัด "ข้อมูล" ของแต่ละหน้าใน `docs/people/`
- ตัวจำลองอ่านจากไฟล์ mock เพิ่ม แก้ ลบได้ในหน่วยความจำ และหน่วงเวลาเล็กน้อยให้เห็นสถานะกำลังโหลด
- `data/repos.dart` เลือกตัวจริงหรือจำลองที่เดียว `USE_MOCK` ค่าเริ่มต้นเป็น true ถ้าเป็น false แต่เรื่องนั้นยังไม่มีตัวจริง ให้ใช้ตัวจำลองต่อ
- หน้าไหนใช้ข้อมูลจำลองอยู่ ต้องมีป้าย "ข้อมูลจำลอง" ที่มุมจอเสมอ (widget `Banner`) แม้ในแอปที่ส่งให้คนอื่นทดสอบ กันคนเข้าใจผิดว่าเป็นเหตุฉุกเฉินจริง
- `fromJson` เขียนตามคำตอบจริงใน `docs/api_samples/`

**4.3 บริการ** `services/`, `data/local/local_db.dart`

- `api_client.dart` อ่านข้อความผิดพลาดจากช่อง `error` และรับคำตอบได้ทั้งรายการและก้อนเดียว ดู "เรื่องที่ต้องรู้ก่อนเขียน" ใน `docs/api.md`
- `local_db.dart` สร้าง 5 ตารางตาม `docs/database.md` ตรงตัว
- `notification_service.dart` มีช่องแจ้งเตือน `emergency` `device` `round` `announcement` และ `push_service.dart` ที่แอปยังเปิดได้แม้ไม่มี `google-services.json`

**4.4 การนำทาง** `state/`, `router.dart`, `app.dart`, `main.dart`, `pages/`

- ทุกหน้าใน `docs/pages.md` ต้องมีไฟล์ class และ route ตามตาราง หน้าเปล่าแสดงรหัส ชื่อ เจ้าของ และข้อความว่ายังไม่ได้ทำ
- แท็บล่างผู้ดูแล: หน้าหลัก ผู้ป่วย แจ้งเตือน ประวัติ บัญชี · ผู้ดูแลระบบ: ภาพรวม ผู้ป่วย อุปกรณ์ ผู้ใช้ บัญชี
- หน้าที่ไม่ใช่แท็บเปิดทับเต็มจอด้วย `context.push` เพื่อให้ Back ทำงานจากทุกทาง route `/new` ต้องอยู่ก่อน `/:id`
- ยังไม่ล็อกอินไปได้แค่หน้า G01–G05 และผู้ดูแลเข้าหน้า `/admin` ไม่ได้
- หน้า `/dev/pages` รวมลิงก์ทุกหน้าแยกตามเจ้าของ ใช้ตอนอาจารย์ตรวจ แสดงเฉพาะตอนรันแบบ debug

**4.5 หน้า G01** ทำให้เสร็จจริงตาม `docs/people/nont.md` และภาพ mockup ใช้เป็นหน้าตัวอย่างให้ทุกคน แล้วเปลี่ยนสถานะในคู่มือของนนท์

## ขั้น 5 ทดสอบ

- `test/pages_smoke_test.dart`: เปิดทุก route ด้วยข้อมูลจำลองที่จอ 360×640 และ 412×915 ตัวอักษร 1.0 และ 1.3 เท่า ต้องไม่มี error (overflow จะทำให้ test นี้ไม่ผ่าน) โหลดฟอนต์จริงด้วย `FontLoader` ก่อน เพราะฟอนต์เริ่มต้นของ test กว้างกว่าของจริง
- `test/mock_data_test.dart`: ผู้ดูแลมีผู้ป่วย 5 คน บอร์ดออนไลน์ 3 จาก 5 เหตุยังไม่ปิด 2 เวลาตอบสนองเฉลี่ย 1.3 นาที
- `flutter analyze` และ `flutter test` ผ่าน แล้วรันบน emulator

**หยุดถาม** ให้ผู้ใช้ลองล็อกอินทั้งสองบัญชีใน `docs/mock_data.json` กดทุกแท็บ และกด Back ว่าตรงตามที่คิดไหม

## ขั้น 6 backend จากโปรเจกต์ 1

- clone `https://github.com/kimuz57/AI-Emergency-Voice-Rescuer` ไว้ในโฟลเดอร์ชั่วคราวนอก repo แล้วคัดลอกเฉพาะ `backend/` มา ห้ามคัดลอกจากโฟลเดอร์ในเครื่อง เพราะมี `.env` จริงอยู่ และห้ามแก้ repo ต้นทาง
- ไฟล์ใน `controllers/` ที่ชื่อลงท้าย `history.go` มีวรรณยุกต์ไทยติดอยู่หน้าชื่อ ให้เปลี่ยนเป็น `history_controller.go`
- แก้ `backend/.env.example`: `PORT=8090`, `API_BASE_URL=http://localhost:8090`, `DB_PORT=5434`, `REDIS_PORT=6380`, `SMTP_DISABLE=true` และเพิ่ม `FIREBASE_SERVICE_ACCOUNT_FILE=` พร้อมคำอธิบายว่าไม่บังคับ
- มี Go ให้รัน `go build ./...` และ `go test ./...` (บาง test ต้องมี gcc ถ้าไม่มีให้บอกว่าข้ามเพราะอะไร)
- ยังไม่ต้องเพิ่ม API ใหม่ ข้อความ commit ใส่เลข commit ของต้นทางด้วย

## ขั้น 7 อธิบายโครงให้ทั้งกลุ่ม

เขียน `docs/skeleton.md` จากโค้ดจริงที่เพิ่งสร้าง เล่าตั้งแต่เปิดแอป → `main.dart` → `router.dart` → หน้าจอ → repository → ข้อมูลจำลอง ใช้ภาษาคนเริ่มต้น บอกชื่อไฟล์และหน้าที่ มีคำถามท้ายไฟล์ 10 ข้อไว้ติวกัน แล้วจดใน `docs/ai_usage/nont.md` ว่าโครงกลางใช้ Claude Code สร้าง

## ขั้น 8 ขึ้น GitHub

1. ตรวจว่าไม่มีไฟล์ความลับใน `git ls-files`: `.env`, `google-services.json`, `key.properties`, `.jks`, `.keystore`, service account
2. **หยุดถาม** แสดงชื่อ repo, public หรือ private, จำนวน commit แล้วรอคำว่าตกลง
3. `gh repo create <ชื่อ> --public --source . --push` (หรือ `--private`)
4. เชิญเพื่อนตามชื่อบัญชีที่ให้ไว้: `gh api -X PUT repos/<เจ้าของ>/<ชื่อ>/collaborators/<บัญชีเพื่อน>`

จบงานด้วยข้อความสั้น ๆ: ลิงก์ repo, เพื่อนต้องรับคำเชิญในอีเมลแล้วทำตาม `README.md` หัวข้อ "เพื่อนเริ่มตรงนี้", และเตือนว่ารายงาน 1 เป็น PDF ต้องอยู่ใน `docs/report/` ก่อน 30 ธ.ค. 2569
