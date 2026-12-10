# Training Roadmap

30 วันเรียน · 6 สัปดาห์ · สัปดาห์ละ 5 วัน · ประมาณ 2–3 ชั่วโมงต่อวัน ระยะ Phase 1 มีบทเรียน [M00](modules/M00-lab-setup/README.md) วันที่ 1–2 ส่วนวันที่ 3–30 เป็นแผนหลักสูตรที่จะพัฒนาต่อ

| วัน | สัปดาห์ | Module | งานฝึกและหลักฐาน |
|---|---|---|---|
| 1 | 1 | M00 Lab Setup and Virtual Machines | ทำ pre-test ตรวจ VM จาก console และจดผล preflight |
| 2 | 1 | M00 | ตรวจ host fingerprint ใช้ Windows SSH, VS Code และทดสอบ snapshot/restore ด้วยไฟล์จำลอง |
| 3 | 1 | M01 Linux Fundamentals | ใช้ shell, path, man pages และฝึก Nano กับ Vim บนไฟล์ทดสอบ |
| 4 | 1 | M01 | อ่านและกรอง log จำลองด้วย less, grep, pipe และ redirection |
| 5 | 1 | M01 | ทำโจทย์ log แบบอิสระและใช้ Git ฝึกอ่าน status, diff และ history ใน scratch repository |
| 6 | 2 | M02 Filesystem and Permissions | สำรวจ filesystem และเปรียบเทียบ symlink กับไฟล์จริง |
| 7 | 2 | M02 | ปรับ ownership และ permissions พร้อมพิสูจน์สิทธิ์ด้วยบัญชีจำลอง |
| 8 | 2 | M03 User and Group Management | จัดการผู้ใช้และกลุ่ม ตรวจด้วย id และ getent |
| 9 | 2 | M03 | ทดสอบ shared directory ด้วยบัญชีที่ได้รับและไม่ได้รับสิทธิ์ |
| 10 | 2 | M04 Package and Process Management | อ่าน package metadata และติดตั้งจากแหล่งที่ lab อนุญาต |
| 11 | 3 | M04 | ระบุ PID และ resource usage ก่อนหยุด process ของผู้เรียน |
| 12 | 3 | M05 Systemd and Logging | อ่าน unit state และทดสอบ service lifecycle |
| 13 | 3 | M05 | สร้าง service จำลองและกรอง journal ตาม unit และเวลา |
| 14 | 3 | M05 | วินิจฉัย service ที่เริ่มไม่ได้และยืนยัน recovery |
| 15 | 3 | M06 Linux Networking | อ่าน interface, address และ route ภายใน lab |
| 16 | 4 | M06 | แยกปัญหา DNS, TCP และ HTTP จากผลตรวจใน lab |
| 17 | 4 | M06 | แก้ network configuration ตามโจทย์และตรวจจาก console กับ Windows |
| 18 | 4 | M07 SSH and Basic Security | ทดลอง key authentication และตรวจ SSH host identity |
| 19 | 4 | M07 | จำกัดการเข้าถึงและทดสอบทั้งกรณีอนุญาตและปฏิเสธ |
| 20 | 4 | M08 Storage, Backup and Restore | ตรวจพื้นที่และฝึก mount บน loopback image ที่จำกัดขนาด |
| 21 | 5 | M08 | สำรองไฟล์สังเคราะห์และบันทึก checksum |
| 22 | 5 | M08 | Restore ไปยัง directory แยก ตรวจเนื้อหาและ permissions |
| 23 | 5 | M09 Bash Scripting and Automation | ทดลอง quoting, arguments และ exit status |
| 24 | 5 | M09 | เขียน health-check script และทดสอบผลปกติกับข้อผิดพลาด |
| 25 | 5 | M09 | ตั้งเวลาให้ script ทำงานและตรวจผลจาก logs |
| 26 | 6 | M10 Nginx and Docker Fundamentals | เปิด static site ตรวจ Nginx configuration, HTTP และ logs |
| 27 | 6 | M10 | รัน container จาก image ที่เตรียมไว้ ตรวจ lifecycle และ port บน loopback |
| 28 | 6 | M11 Troubleshooting and Final Project | รับ incident ticket ตั้งสมมติฐานและเก็บหลักฐาน |
| 29 | 6 | M11 | ส่งมอบ Nginx service ใน lab พร้อม health check และผล restore |
| 30 | 6 | M11 | สาธิตแก้โจทย์ที่เปลี่ยนเงื่อนไข ยืนยัน recovery และส่ง incident report กับ handover |

ทำ [Weekly review](templates/weekly-review.md) หลังวันที่ 5, 10, 15, 20, 25 และ 30 ใช้ [AI usage policy](docs/ai-usage-policy.md) และ [Learning method](docs/learning-method.md) ตั้งแต่ M00
