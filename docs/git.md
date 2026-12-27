# ใช้ Git ทำงานสามคน

| คำ | แปลว่า |
|---|---|
| repo | โฟลเดอร์งานของกลุ่มที่เก็บประวัติการแก้ไว้ทั้งหมด |
| clone | โหลด repo จาก GitHub ลงเครื่องครั้งแรก |
| branch | สำเนางานแยกไว้แก้ โดยไม่กระทบของเพื่อน `main` คือ branch หลัก |
| commit | จุดบันทึกหนึ่งจุด มีข้อความบอกว่าทำอะไร |
| push / pull | ส่งขึ้น GitHub / ดึงของใหม่ลงเครื่อง |
| Pull Request (PR) | ขอรวม branch ของเราเข้า `main` ให้เพื่อนดูก่อน |
| conflict | สองคนแก้บรรทัดเดียวกัน Git เลือกให้ไม่ได้ ต้องเลือกเอง |

## ครั้งแรก

ตั้งชื่อและอีเมลให้ตรงกับบัญชี GitHub ของตัวเอง ไม่งั้นงานจะไม่ขึ้นชื่อเรา

```powershell
git config --global user.name "ชื่อของเรา"
git config --global user.email "อีเมลที่ใช้กับ GitHub"
```

repo นี้ใครก็เปิดดูได้ อีเมลที่ตั้งตรงนี้จะติดไปกับทุก commit และลบทีหลังไม่ได้ ถ้าไม่อยากให้คนอื่นเห็น เปิด GitHub → Settings → Emails ติ๊ก **Keep my email addresses private** แล้วใช้อีเมลที่ลงท้ายด้วย `@users.noreply.github.com` ในหน้านั้นแทน งานยังขึ้นชื่อเราเหมือนเดิม

รับคำเชิญเข้า repo ในอีเมลก่อน แล้ว clone ลงโฟลเดอร์ที่ชื่อไม่มีภาษาไทยและไม่มีเว้นวรรค เช่น `C:\dev`

## ทุกวัน

```powershell
git switch main
git pull
git switch -c page/c06        # ชื่อ branch = page/ ตามด้วยรหัสหน้า
```

ทำงานทีละส่วนเล็ก ๆ เสร็จหนึ่งส่วน commit หนึ่งครั้ง

```powershell
git status                    # ดูก่อนว่าจะบันทึกไฟล์อะไรบ้าง
git add app/lib/pages/patients/c06_patients_page.dart
git commit -m "C06: เพิ่มช่องค้นหาและตัวกรอง"
git push -u origin page/c06
```

เปิด GitHub กด **Compare & pull request** ให้เพื่อนหนึ่งคนดู แล้วกด **Merge** ลบ branch ได้เลย รอบหน้าเริ่มจาก `git switch main` ใหม่

ข้อความ commit ขึ้นต้นด้วยรหัสหน้า เช่น `C06: ...` หรือ `backend: ...` จะได้ค้นย้อนหลังง่ายและใช้ยืนยันได้ว่าใครทำหน้าไหน

## ลดการชนกัน

- แก้เฉพาะไฟล์ของหน้าตัวเอง `router.dart` มีทุกหน้าครบแล้ว ไม่ต้องแก้
- จะแก้ `theme.dart` `widgets/` `models/` หรือ `pubspec.yaml` บอกในกลุ่มก่อน แล้วทำเป็น PR แยก
- เปิด PR ทุกวัน อย่าเก็บไว้หลายหน้าแล้วรวมทีเดียว

เจอ conflict ให้พิมพ์ใน Claude Code ว่า "มี conflict ช่วยอธิบายว่าสองฝั่งต่างกันยังไง ยังไม่ต้องแก้" แล้วคุยกับเพื่อนเจ้าของไฟล์ก่อนเลือก

## วันส่งตรวจ

อาจารย์ให้ push ก่อนตรวจและบอก commit ที่ใช้ตรวจ พอรวมงานเข้า `main` ครบแล้ว ให้คนเดียวติดป้าย (tag)

```powershell
git switch main
git pull
git tag m1-layout
git push origin m1-layout
git rev-parse --short HEAD    # เลข commit ที่ส่งให้อาจารย์
```

| ป้าย | กำหนด | ต้องมีอะไร |
|---|---|---|
| `m0-report1` | 30 ธ.ค. 2569 | PDF รายงาน 1 อยู่ใน `docs/report/` และส่งลิงก์ repo ใน Teams |
| `m1-layout` | 8 ม.ค. 2570 | คนละอย่างน้อย 7 หน้าตาม mockup ไม่มี overflow |
| `m2-navigation` | 15 ม.ค. 2570 | กดไปได้ทุกหน้า Back ทำงาน และอัป .aab เข้า Closed testing |
| `m3-local-push` | 22 ม.ค. 2570 | SQLite, แจ้งเตือนในเครื่อง, Push |
| `m4-backend` | 29 ม.ค. 2570 | สมัคร ล็อกอิน ลืมรหัส และเพิ่ม/แก้/ลบผ่าน API บนอินเทอร์เน็ต |
| `m5-report2` | 5 ก.พ. 2570 | รายงาน 2 และขอสิทธิ์ Production ใน Play Console |

## ไฟล์ที่ห้ามขึ้น GitHub

`.env` · `google-services.json` · `key.properties` · `*.jks` · ไฟล์ service account · โฟลเดอร์ `build/` และ `.dart_tool/`

`.gitignore` กันไว้ให้แล้ว แต่ยังต้องดู `git status` ก่อน commit ทุกครั้ง ถ้าเผลอ push ความลับขึ้นไปแล้ว การลบไฟล์ใน commit ถัดไปไม่ช่วย เพราะยังอยู่ในประวัติ ต้องเปลี่ยนรหัสหรือออกคีย์ใหม่ทันที

ส่งให้เพื่อนได้แค่ `google-services.json` ทางแชตส่วนตัว ส่วน `.env` แต่ละคนสร้างเองจาก `.env.example` ไฟล์ `.jks` กับ `key.properties` เก็บไว้ที่นนท์คนเดียว และไฟล์ service account ส่งให้เฉพาะคนที่เปิดเซิร์ฟเวอร์
