# Skills Checklist

ติ๊กเมื่อทำซ้ำได้โดยเลือกคำสั่งเองและอธิบายหลักฐานได้ ใช้ [Roadmap](TRAINING_ROADMAP.md) ดูวันที่ฝึก และส่งหลักฐานผ่านช่องทางส่วนตัว

- [ ] **M00** ตรวจ VM, ยืนยัน SSH host fingerprint, รัน preflight และแสดงหลักฐาน snapshot/restore
- [ ] **M01** หา syntax จาก man page ใช้ pipe แปลง output และอธิบาย exit status
- [ ] **M02** ระบุชนิดไฟล์และตรวจ permissions ด้วยบัญชีที่มีสิทธิ์ต่างกัน
- [ ] **M03** จัดกลุ่มและทดสอบสิทธิ์อ่านหรือเขียนจากบัญชีจำลอง
- [ ] **M04** ตรวจ package และระบุ process ก่อนหยุดอย่างเหมาะสม
- [ ] **M05** อ่านสถานะ unit และใช้ journal ยืนยัน service recovery
- [ ] **M06** แยกปัญหา interface, route, DNS, TCP และ HTTP
- [ ] **M07** ใช้ SSH key และทดสอบสิทธิ์เข้าถึงด้วยบัญชี lab
- [ ] **M08** สำรองและกู้ข้อมูลสังเคราะห์พร้อมตรวจ checksum และ permissions
- [ ] **M09** เขียน read-only Bash health check พร้อม input/error handling ทดสอบ exit status และยืนยัน user cron/cleanup โดยรักษางานเดิม
- [ ] **M10** Validate Nginx ก่อน reload ตรวจ HTTP/recovery และ approved loopback-only container พร้อม resource limits, privilege awareness และ cleanup
- [ ] **M11** วิเคราะห์ incident, ส่งมอบ service/health checks, checksum-verified restore และ changed-condition demonstration พร้อม incident report/handover และ Safety PASS
