# EVR Mobile

แอปมือถือของระบบ AI Emergency Voice Rescuer ผู้ดูแลผู้ป่วยได้รับแจ้งเตือนทันทีเมื่อบอร์ดไมค์ข้างเตียงได้ยินเสียงขอความช่วยเหลือ ฟังเสียง รับทราบ และบันทึกผลการช่วยเหลือได้ในมือถือ

งานกลุ่มวิชา 226314 การพัฒนาซอฟต์แวร์บนอุปกรณ์เคลื่อนที่ ภาค 2/2569 ต่อยอดจากโปรเจกต์ 1

| คน | ดูแลส่วน | คู่มือ |
|---|---|---|
| นนท์ | เหตุฉุกเฉิน ประวัติ รอบตรวจเยี่ยม การแจ้งเตือน | [docs/people/nont.md](docs/people/nont.md) |
| อัง | ผู้ป่วย บันทึกการดูแล บัญชี | [docs/people/ang.md](docs/people/ang.md) |
| กิต | ผู้ดูแลระบบ อุปกรณ์ ประกาศ รายงาน | [docs/people/kit.md](docs/people/kit.md) |

## นนท์เริ่มตรงนี้ (ครั้งเดียว)

1. แตก zip ไว้ในโฟลเดอร์ที่ชื่อไม่มีภาษาไทยและไม่มีเว้นวรรค เช่น `C:\dev\evr-mobile`
2. เปิด PowerShell แล้วพิมพ์

   ```powershell
   cd C:\dev\evr-mobile
   claude
   ```

3. พิมพ์ `/evr-create` แล้วตอบคำถามที่ถามกลับมา

ถ้าไม่ขึ้นคำสั่งนี้ ให้วางข้อความนี้แทน: `อ่าน .claude/skills/evr-create/SKILL.md แล้วทำตามทีละขั้น`

## เพื่อนเริ่มตรงนี้

1. รับคำเชิญเข้า repo ในอีเมลของ GitHub
2. ติดตั้ง Git, Android Studio (พร้อม emulator หนึ่งเครื่อง) และ Claude Code ถ้ายังไม่มี
3. clone แล้วเปิด Claude Code ในโฟลเดอร์นั้น

   ```powershell
   mkdir C:\dev -Force
   cd C:\dev
   git clone <ลิงก์ repo>
   cd evr-mobile
   claude
   ```

4. พิมพ์ `/evr-setup` แล้วเปิดอ่านคู่มือของตัวเองจากตารางข้างบน
5. เริ่มหน้าแรกด้วย `/evr-page` ตามด้วยรหัสหน้า เช่น `/evr-page C06`

## รันแอป

ทั้งกลุ่มใช้ Flutter 3.38.9 (ดูเลขใน `app/.fvmrc`) เครื่องที่เป็นรุ่นอื่นใช้ `fvm flutter` แทน `flutter`

```powershell
cd app
flutter pub get
flutter run
```

ค่าเริ่มต้นใช้ข้อมูลจำลอง ไม่ต้องมีเซิร์ฟเวอร์ บัญชีทดลองอยู่ใน `docs/mock_data.json` วิธีเปิด backend จริงอยู่ท้าย [docs/api.md](docs/api.md)

## กำหนดส่ง

| วันที่ | งาน |
|---|---|
| 30 ธ.ค. 2569 | รายงาน 1 (PDF ใน `docs/report/` และส่งลิงก์ repo ใน Teams) |
| 8 ม.ค. 2570 | Layout คนละอย่างน้อย 7 หน้า |
| 15 ม.ค. 2570 | ทุกหน้ากดถึงกัน และขึ้น Closed testing |
| 22 ม.ค. 2570 | SQLite และการแจ้งเตือนทั้งในเครื่องและ Push |
| 29 ม.ค. 2570 | สมัคร ล็อกอิน ลืมรหัส และเพิ่ม/แก้/ลบผ่าน API |
| 5 ก.พ. 2570 | รายงาน 2 และขอสิทธิ์ Production |
| 19 ก.พ. 2570 | นำเสนอ และสอบปิดตำรา |

## เอกสาร

- [docs/skeleton.md](docs/skeleton.md) โครงของแอป อ่านก่อนทำหน้าแรก มีคำถามติว 10 ข้อ
- [docs/pages.md](docs/pages.md) หน้าทั้งหมด ใครทำ อยู่ไฟล์ไหน
- [docs/api.md](docs/api.md) API ที่มีแล้ว ที่ต้องเพิ่ม และวิธีเปิด backend
- [docs/database.md](docs/database.md) ER diagram และตาราง SQLite
- [docs/git.md](docs/git.md) ใช้ Git สามคนโดยไม่ชนกัน
- [CLAUDE.md](CLAUDE.md) กติกาที่ Claude Code อ่านทุกครั้ง และคำสั่งลัดทั้งหมด

ห้าม commit `.env`, `google-services.json`, `key.properties`, `*.jks` และไฟล์ service account
