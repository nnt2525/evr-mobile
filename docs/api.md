# API ของแอป

API คือช่องทางที่แอปคุยกับเซิร์ฟเวอร์ แอปส่งคำขอไปที่ที่อยู่หนึ่ง เซิร์ฟเวอร์ตอบข้อมูลกลับมาเป็นข้อความรูปแบบ JSON

| เครื่อง | ที่อยู่ |
|---|---|
| คอมพิวเตอร์ของเรา | `http://localhost:8090` |
| เรียกจาก emulator | `http://10.0.2.2:8090` |
| เซิร์ฟเวอร์จริงของโปรเจกต์ 1 | `https://kwsb.wattanapong.com` ห้ามใช้ทดลองสร้างหรือลบข้อมูล และยังไม่มี API ใหม่จนกว่าจะเอาขึ้น |

API ในหัวข้อ "มีแล้ว" ทดลองเรียกจริงครบทุกตัวกับ backend โปรเจกต์ 1 (commit `7820c3b`) เมื่อ 27 ธ.ค. 2569 ด้วยข้อมูลตัวอย่าง ยกเว้นล็อกอินด้วย Google ที่ต้องใช้บัญชีจริง คำตอบจริงของตัวหลักเก็บไว้ใน `docs/api_samples/` ใช้เขียน `fromJson` (ฟังก์ชันแปลง JSON เป็นข้อมูลในแอป) ได้เลย

## เรื่องที่ต้องรู้ก่อนเขียน

1. **ล็อกอินแล้วได้ `token`** (บัตรผ่าน อายุ 3 วัน) ต้องแนบไปทุกครั้งที่หัวคำขอ `Authorization: Bearer <token>` ทำที่ `ApiClient` ที่เดียว
2. **error อยู่ใน `error`** เช่น `{"error": "อีเมลหรือรหัสผ่านไม่ถูกต้อง"}` แอปตัวอย่างของอาจารย์อ่านจาก `message` จึงคัดลอก `ApiClient` มาตรง ๆ ไม่ได้
3. **หลาย API ตอบเป็นรายการ `[...]` ตรง ๆ** ได้แก่ patients, alerts, history, audio, admin/users, admin/patients ส่วน `/api/devices` ห่อเป็น `{"data": [...]}`
4. **ชื่อช่องของผู้ป่วยตอนรับกับตอนส่งไม่เหมือนกัน** รับเป็น `ID` `Name` `RoomNumber` `MedicalCondition` (ตัวแรกเป็นตัวใหญ่) ส่งเป็น `patientName` `roomNumber` `medicalCondition` และทางผู้ดูแลระบบส่งเป็น `name` `room_number` `medical_condition`
5. **เลขตอบกลับ** 401 = บัตรผ่านหมดอายุ ให้กลับไปหน้าล็อกอิน · 403 = ไม่มีสิทธิ์ · 404 = ไม่พบ · 400/409 = ข้อมูลผิดหรือซ้ำ แสดงข้อความจาก `error`
6. **ระดับไมค์** `mic_levels` เป็นเลข 0–1 เรียง [ซ้าย, ขวา] แปลงเป็นเดซิเบลด้วย `dB = ระดับ × 60 − 60` เหตุเก่าอาจเป็น `null`
7. **ไฟล์เสียงต้องแนบ token** ให้โหลดผ่าน `ApiClient` มาเก็บเป็นไฟล์ชั่วคราวก่อน แล้วค่อยเล่นจากไฟล์ เสียงจริงยาว 2 วินาที
8. **ลิงก์รูปโปรไฟล์เป็นลิงก์เต็ม** ขึ้นต้นด้วยค่า `API_BASE_URL` ใน `backend/.env` ถ้ารันบน emulator ให้ตั้งเป็น `http://10.0.2.2:8090` ไม่งั้นรูปไม่ขึ้น
9. **`POST /api/alerts/acknowledge` ที่มีอยู่แล้วไม่ใช่ "รับทราบ"** มันคือการปิดเหตุจากลิงก์ใน LINE ห้ามเรียกจากแอป ของเราคือ `PUT /api/alerts/:id/acknowledge` ซึ่งต้องเพิ่ม

## มีแล้ว ใช้ได้เลย

### บัญชีและโปรไฟล์

| API | ใช้ในหน้า | ส่งไป | ได้กลับ |
|---|---|---|---|
| `POST /api/auth/login` | G01 | `{email, password}` | `{message, token, user:{name,email,role}}` ใน `user` ไม่มี `id` ต้องเก็บ token แล้วเรียก `GET /api/user/profile` ต่อ · ไม่ถูก 401 · ยังไม่ยืนยันอีเมล 403 |
| `POST /api/auth/register` | G02 | `{name, email, password}` | 201 `{message, email}` · ซ้ำหรือรหัสสั้นกว่า 6 ตัว 400 |
| `POST /api/auth/forgot-password` | - | `{email}` | 200 เสมอ แล้วส่งลิงก์ทางอีเมล (ใช้ได้ 1 ชั่วโมง เปิดหน้าเว็บโปรเจกต์ 1) แอปใช้ `forgot-code` แทน |
| `POST /api/auth/reset-password` | - | `{token, new_password}` | 200 หรือ 400 (หน้าเว็บใช้อยู่) |
| `POST /api/auth/google` | G01 | `{id_token}` | เหมือน login |
| `GET /api/user/profile` | G01 C17 C18 A14 | - | `{id,name,email,role,phone,profileImage,isLineConnected,isTelegramConnected,notifyTelegram,...}` |
| `PUT /api/user/profile` | C18 A14 | `{name?, phone?}` | `{message}` |
| `POST /api/user/upload-profile` | C18 | ไฟล์ช่อง `profile_image` ต้องเล็กกว่า 4 MB (JPEG PNG WebP) ใหญ่กว่านี้เซิร์ฟเวอร์ไม่รับ | `{message, imageUrl}` |
| `POST /api/user/telegram/link-token` | C17 | - | `{token, deep_link, expires_in}` เปิด `deep_link` เพื่อเชื่อม |
| `POST /api/user/telegram/toggle` | C17 | `{status: true/false}` | `{message}` |
| `DELETE /api/user/telegram/disconnect` | C17 | - | `{message}` |
| `DELETE /api/user/unlink-line` | C17 | - | `{message}` (การเชื่อม LINE ต้องทำในเว็บ) |

### ผู้ป่วยและอุปกรณ์

| API | ใช้ในหน้า | ส่งไป | ได้กลับ |
|---|---|---|---|
| `GET /api/patients` | C01 C06 C07 | - | รายการผู้ป่วยของผู้ดูแลที่ล็อกอิน พร้อม `DeviceAssignments` |
| `POST /api/patients/register` | C08 | `{patientName, age, gender, roomNumber, medicalCondition, board_id?, deviceName}` | `{message}` · บอร์ดไม่พร้อม 400 พร้อม `field` |
| `PUT /api/patients/:id` | C08 A03 | `{patientName, age, gender, roomNumber, medicalCondition}` | `{message, patient}` ไม่แตะรายชื่อผู้ดูแล |
| `DELETE /api/patients/:id` | C07 | - | `{message}` |
| `GET /api/devices` | C01 A05 | - | `{data:[{id, mac_address, patient_name, device_name, status, is_active, is_verified}]}` ผู้ดูแลเห็นเฉพาะบอร์ดของผู้ป่วยตัวเอง |
| `POST /api/devices` | A06 | `{mac_address}` | 201 `{data}` · ซ้ำ 409 |

### เหตุฉุกเฉินและเสียง

| API | ใช้ในหน้า | ส่งไป | ได้กลับ |
|---|---|---|---|
| `GET /api/alerts` | C01 C06 | - | เฉพาะเหตุที่ยังไม่ปิด |
| `GET /api/alerts/history?from=&to=` | C11–C14 A07 A08 | วันที่แบบ `2026-12-01` | ทุกเหตุ มี `confidence` `decibel_level` `is_resolved` `mic_levels` |
| `GET /api/alerts/stats?days=30` | C13 (ถ้าอยากใช้) | - | `{daily, hourly, monthly, summary}` |
| `PUT /api/alerts/:id/resolve` | C04 | (ตอนนี้ไม่เก็บข้อมูลที่ส่งไป) | `{message}` · ไม่ใช่ผู้ดูแลของผู้ป่วยคนนี้ 403 |
| `GET /api/audio/:filename` | C02 C03 A08 | - | ไฟล์ WAV |
| `GET /api/audio` | A08 | - | `[{filename, size_bytes, created_at, url}]` เฉพาะผู้ดูแลระบบ |
| `DELETE /api/audio/:filename` | A08 | - | `{message}` เฉพาะผู้ดูแลระบบ |

### ผู้ดูแลระบบ

| API | ใช้ในหน้า | ส่งไป | ระวัง |
|---|---|---|---|
| `GET /api/admin/users` | A04 A11 | - | รายชื่อผู้ใช้ทั้งหมด |
| `PUT /api/admin/users/:id` | A12 | `{name, email, role, is_verified, is_linked_line, is_telegram_connected}` | เขียนทับทุกช่อง ช่องที่ไม่ส่งจะกลายเป็นค่าว่างหรือ false |
| `DELETE /api/admin/users/:id` | A12 | - | |
| `GET /api/admin/patients` | A02 A03 A04 | - | มี `Caregivers` ของผู้ป่วยแต่ละคน ไม่มี API ที่ขอทีละคน A03 กับ A04 จึงหาจากรายการนี้ |
| `PUT /api/admin/patients/:id` | A04 | `{name, age, room_number, medical_condition, caregiver_ids:[2,3]}` | ไม่ส่ง `caregiver_ids` = ล้างผู้ดูแลทั้งหมด และมีบั๊กด้านล่าง |
| `DELETE /api/admin/patients/:id` | A02 A03 | - | |

## บั๊กที่ต้องแก้ก่อนทำหน้า A04

ทดลองแล้วเจอใน backend โปรเจกต์ 1: ถ้าเอาผู้ดูแลออกจากผู้ป่วย แล้วมอบหมายคนเดิมกลับมา เซิร์ฟเวอร์ตอบว่า "อัปเดตข้อมูลสำเร็จ" แต่คนนั้น**ไม่ได้กลับมาเป็นผู้ดูแลจริง** จึงไม่เห็นผู้ป่วยและไม่ได้รับแจ้งเตือน

สาเหตุ: ตาราง `caregiver_patients` ลบแบบซ่อน (soft delete คือใส่เวลาลบไว้แต่แถวยังอยู่) พอเพิ่มคู่เดิมซ้ำ ฐานข้อมูลเห็นว่ามีแถวอยู่แล้วเลยข้ามไป

วิธีแก้ที่ลองแล้วได้ผล: ใน `backend/controllers/admin_controller.go` ฟังก์ชัน `AdminUpdatePatient` เพิ่มส่วนนี้ต่อจากคำสั่ง `Replace(caregivers)` ที่ตรวจ error เสร็จแล้ว

```go
// แถวของคนที่เคยถูกเอาออกยังอยู่ในตารางแบบ soft delete คำสั่ง Replace จึงข้ามไป ต้องเปิดกลับเอง
if len(input.CaregiverIDs) > 0 {
	if err := database.DB.Unscoped().Model(&models.CaregiverPatient{}).
		Where("patient_id = ? AND user_id IN ?", patient.ID, input.CaregiverIDs).
		Update("deleted_at", nil).Error; err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "อัปเดตผู้ดูแลไม่สำเร็จ"})
	}
}
```

เจ้าของงาน: อัง · เว็บของโปรเจกต์ 1 เจอปัญหาเดียวกัน ให้แก้ที่ repo โปรเจกต์ 1 ด้วยเป็นงานแยก

## ต้องเพิ่มเอง

ทำให้เสร็จก่อนตรวจ 29 ม.ค. 2570 คนที่ทำหน้าไหนเป็นคนทำ API ของหน้านั้น ตกลงชื่อช่องตามนี้ไว้ก่อน จะได้เขียนแอปกับเซิร์ฟเวอร์ขนานกันได้

### นนท์: เหตุฉุกเฉินและแจ้งเตือนแบบพุช

| API | ส่งไป | ได้กลับ |
|---|---|---|
| `GET /api/alerts/:id` | - | ข้อมูลเหตุครบชุดสำหรับ C02 C03 (ดูตัวอย่างด้านล่าง) |
| `PUT /api/alerts/:id/acknowledge` | `{acknowledged_at?}` ใส่เฉพาะตอนส่งงานค้าง คือเวลาที่กดจริง | `{message, acknowledged_by_name, acknowledged_at}` · มีคนรับทราบไปแล้ว 409 ใส่ชื่อในข้อความเลย เช่น `{"error": "คุณกมล ศรีงาม รับทราบไปแล้วเมื่อ 14:32 น."}` เพราะแอปแสดงข้อความนี้ตรง ๆ |
| `PUT /api/alerts/:id/resolve` (เพิ่มของเดิม) | `{result?, finding?, action?}` | เหมือนเดิม ไม่ส่งอะไรมาต้องยังใช้ได้ เพราะเว็บเรียกแบบนั้น |
| `GET /api/alerts` และ `/history` (เพิ่มช่อง) | - | เพิ่ม `patient_id, acknowledged_by_name, acknowledged_at, resolved_by_name, resolved_at, result` (`patient_id` ใช้นับ "มีเหตุค้าง" ใน C06 และสีวงกลมของผู้ป่วย) |
| `POST /api/user/fcm-token` | `{token, platform:"android"}` | `{message}` ส่งซ้ำได้ ไม่เกิดแถวใหม่ |
| `DELETE /api/user/fcm-token` | `{token}` | `{message}` เรียกตอนออกจากระบบ |

ตัวอย่างคำตอบของ `GET /api/alerts/:id`

```json
{
  "id": 40, "created_at": "2026-12-27T16:44:50+07:00", "status": "needs_help", "is_resolved": false,
  "confidence": 0.94, "decibel_level": -12.0, "mic_levels": [0.8, 0.683],
  "audio_url": "/api/audio/xxx.wav", "device_mac": "02:5E:ED:00:00:01", "device_name": "หัวเตียงห้อง B-205",
  "patient": {"id": 2, "name": "นางสาวมานี สุขใจ", "age": 72, "room": "B-205", "condition": "เบาหวาน", "relative_name": "คุณมานะ", "relative_phone": "086-222-3333"},
  "acknowledged_by_name": null, "acknowledged_at": null,
  "resolved_by_name": null, "resolved_at": null, "result": "", "finding": "", "action": ""
}
```

ระวัง: รับทราบแล้วต้องคง `status` เป็น `needs_help` ไว้ ถ้าเปลี่ยน เว็บของโปรเจกต์ 1 จะเลิกแสดงเหตุนั้นทั้งที่ยังไม่มีใครปิด

**การส่ง Push** เซิร์ฟเวอร์ส่งข้อความผ่าน Firebase Cloud Messaging (FCM บริการส่งแจ้งเตือนของ Google) ถึงผู้ดูแลทุกคนของผู้ป่วยคนนั้น ในจุดที่สร้างเหตุใหม่ (`SaveEmergencyAudio` และ `CreateAlert`) และตอนปิดเหตุ (`ResolveAlert`)

- ใส่ `data` เป็นข้อความล้วน เช่น `{"type":"emergency","alert_id":"40"}` แอปใช้เลือกหน้าที่จะเปิด
- ใช้ไฟล์ service account จาก Firebase บอกที่อยู่ไฟล์ผ่าน `FIREBASE_SERVICE_ACCOUNT_FILE` ใน `.env` ถ้าไม่ได้ตั้งไว้ให้ข้ามการส่ง อย่าให้เซิร์ฟเวอร์ล้ม
- ดูวิธีของอาจารย์ที่ `server/src/services/push.js` และ `app/lib/services/push_service.dart` ในแอปตัวอย่าง
- ใช้ฟังก์ชันส่งเดียวกันนี้กับประกาศ (กิต) และบอร์ดออฟไลน์ (`UpdateDevices` ตอนได้สถานะ offline)
- ทุกข้อความต้องใส่ช่องแจ้งเตือน `android.notification.channel_id` ตามตารางนี้ ถ้าไม่ใส่ Android จะใช้ช่อง `emergency` ประกาศธรรมดาจะดังเหมือนเหตุฉุกเฉิน

| เรื่อง | `data` (ค่าทุกช่องเป็นข้อความ) | `channel_id` | แตะแล้วเปิด |
|---|---|---|---|
| เกิดเหตุ | `{"type":"emergency","alert_id":"40"}` | `emergency` | C02 |
| ปิดเหตุแล้ว | `{"type":"resolved","alert_id":"40"}` | `announcement` | C03 |
| บอร์ดออฟไลน์ | `{"type":"device","patient_id":"3"}` | `device` | C07 |
| ประกาศ | `{"type":"announcement","announcement_id":"2"}` | `announcement` | C05 |
| มีคนรับทราบแล้ว | `{"type":"acknowledged","alert_id":"40"}` | ไม่ใส่ เพราะไม่แสดงข้อความ | ไม่มี ใช้ยกเลิกการเตือนซ้ำ 2 นาทีในเครื่องของผู้ดูแลคนอื่น |

### อัง: ผู้ป่วย บันทึกการดูแล และบัญชี

| API | ส่งไป | ได้กลับ |
|---|---|---|
| ผู้ป่วยเดิมทุกเส้น (เพิ่มช่อง) | `relativeName, relativePhone` | `RelativeName, RelativePhone` |
| `POST /api/patients/register` (เพิ่มช่อง) | - | เพิ่ม `patient` ที่เพิ่งสร้าง แอปใช้ `id` เปิดหน้า C07 ต่อ |
| `GET /api/care-notes?patient_id=1` | - | `[{id, patient_id, category, noted_at, detail, author_id, author_name}]` ใหม่สุดก่อน |
| `POST /api/care-notes` | `{client_id, patient_id, category, noted_at, detail}` | 201 พร้อมบันทึกที่สร้าง · `client_id` ซ้ำให้ตอบของเดิม ไม่สร้างใหม่ |
| `PUT /api/care-notes/:id` · `DELETE /api/care-notes/:id` | `{category, noted_at, detail}` | เฉพาะเจ้าของบันทึก คนอื่น 403 |
| `GET /api/devices/available` | - | `[{id, mac_address, status, is_active, name, zone, created_at, last_seen}]` บอร์ดที่ออนไลน์และยังไม่ผูก |
| `POST /api/patients/:id/devices` | `{device_id, device_name}` | ผูกบอร์ดกับผู้ป่วยที่มีอยู่แล้ว |
| `DELETE /api/patients/:id/devices/:deviceId` | - | ยกเลิกการผูก |
| `POST /api/auth/register` (เพิ่มช่อง) | `phone?` | เหมือนเดิม |
| `POST /api/auth/resend-verification` | `{email}` | 200 เสมอ ไม่ถี่กว่า 10 นาทีต่ออีเมล |
| `DELETE /api/user/account` | `{password}` | ลบข้อมูลส่วนตัวออกจริง ไม่ใช่ลบแบบซ่อน เพราะเป็นเงื่อนไขของ Google Play · รหัสผิด 400 ห้ามใช้ 401 เพราะแอปจะเข้าใจว่าบัตรผ่านหมดอายุแล้วพาออกจากระบบ · บัญชีที่สมัครด้วย Google ไม่มีรหัสผ่าน ให้ตอบ 400 พร้อมข้อความให้ไปตั้งรหัสที่หน้าลืมรหัสผ่านก่อน |

`category` มี 4 ค่า: `vital` วัดสัญญาณชีพ · `food_med` อาหาร/ยา · `symptom` อาการ · `other` อื่น ๆ
`client_id` คือรหัสสุ่มที่แอปสร้างตอนบันทึก ใช้กันข้อมูลซ้ำเวลาส่งงานค้างหลังเน็ตกลับมา

### กิต: อุปกรณ์ ประกาศ รายงาน และรหัสผ่าน

| API | ส่งไป | ได้กลับ |
|---|---|---|
| `POST /api/devices` (เพิ่มช่อง) | `{mac_address, name?, zone?}` | เหมือนเดิม |
| `GET /api/devices/:id` | - | ข้อมูลบอร์ด + ผู้ป่วยที่ผูก + วันที่ลงทะเบียน |
| `PUT /api/devices/:id` · `DELETE /api/devices/:id` | `{name, zone, is_active}` | เฉพาะผู้ดูแลระบบ |
| `GET /api/announcements` | - | `[{id, title, body, push_sent, created_at, read_count, audience_count}]` ใหม่สุดก่อน |
| `POST /api/announcements/:id/read` | - | บันทึกว่าอ่านแล้ว ใช้นับ `read_count` ในหน้า A09 |
| `POST /api/admin/announcements` · `PUT` · `DELETE /:id` | `{title, body, send_push}` | เฉพาะผู้ดูแลระบบ |
| `GET /api/admin/summary` | - | `{users:{total,caregivers,admins}, patients:{total,unassigned}, devices:{total,online,offline,inactive}, alerts:{today,unresolved}}` |
| `GET /api/admin/response-times?month=2026-11` | - | `{total, waiting, average_seconds, by_caregiver:[{user_id,name,count,average_seconds}]}` ต้องรอ API รับทราบเหตุของนนท์ |
| `PUT /api/user/password` | `{old_password, new_password}` | รหัสเดิมผิด 400 · บัญชี Google ที่ยังไม่มีรหัสผ่านตอบ 400 แบบเดียวกับการลบบัญชี |
| `POST /api/auth/forgot-code` · `POST /api/auth/reset-with-code` | `{email}` · `{email, code, new_password}` | รหัส 6 หลักทางอีเมล หมดอายุใน 10 นาที ผิดได้ไม่เกิน 5 ครั้ง |

`GET /api/admin/summary` ตอบแค่ตัวเลข ส่วนรายการที่ต้องดำเนินการของ A01 ให้แอปคำนวณเองจาก `/api/devices` `/api/admin/patients` `/api/alerts/history` แบบเดียวกับใน `admin_mock.dart`

## เปิด backend ในเครื่องเรา

ต้องมี Docker Desktop (โปรแกรมเปิดฐานข้อมูลสำเร็จรูป) และ Go 1.26 ขึ้นไป รันจากโฟลเดอร์นอกสุดของ repo

```powershell
Copy-Item backend\.env.example backend\.env
notepad backend\.env
```

แก้ใน Notepad สองบรรทัด ตั้งรหัสเองอย่างน้อย 8 ตัว ใช้แค่ตัวอักษรอังกฤษกับตัวเลข (ถ้ามี `$` รหัสอาจไม่ตรงกับที่พิมพ์) รหัสนี้อยู่ในเครื่องเราเท่านั้น ห้ามวางในแชตหรือ commit

```
SEED_ADMIN_PASSWORD=
SEED_CAREGIVER_PASSWORD=
```

```powershell
docker compose --env-file backend/.env up -d
cd backend
go run ./cmd/seed
go run .
```

เปิด `http://localhost:8090/api/health` เห็น `"status":"ok"` แปลว่าใช้ได้ บัญชีตัวอย่างคือ `admin.seed@example.com` และ `caregiver.seed@example.com` ใช้รหัสที่ตั้งไว้ข้างบน

สมัครสมาชิกใหม่กับเซิร์ฟเวอร์ในเครื่อง อีเมลยืนยันจะส่งไม่ออก เพราะยังไม่ได้ตั้งค่า Gmail บัญชีใหม่จึงล็อกอินไม่ได้ (403) ให้ใช้บัญชีผู้ดูแลระบบเรียก `PUT /api/admin/users/:id` ตั้ง `is_verified` เป็น `true` โดยส่งช่องอื่นไปให้ครบ

## รัน test ของ backend

```powershell
cd backend
go test ./...
```

เครื่องที่ไม่มี gcc (ตัวแปลภาษา C) จะขึ้น FAIL 21 ข้อ พร้อมข้อความ `go-sqlite3 requires cgo` แปลว่า test เหล่านั้นไม่ได้รัน ไม่ใช่โค้ดผิด ถ้าอยากรันให้ครบ ติดตั้ง gcc แล้วเปิดหน้าต่าง PowerShell ใหม่

```powershell
winget install -e --id BrechtSanders.WinLibs.POSIX.UCRT
```

โค้ดที่คัดลอกมาผ่านครบทั้ง 47 ข้อ (ลองเมื่อ 28 ธ.ค. 2569)
