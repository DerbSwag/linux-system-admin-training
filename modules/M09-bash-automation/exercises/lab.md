# M09 Independent Automation Lab

ใช้ Ubuntu Bash บัญชีผู้เรียนตาม [M09](../README.md) ภายใน ~/linux-training/M09 เขียน script ของตนเองด้วย editor ก่อนเทียบ reference scripts

## วัน 23

สร้าง read-only script ที่แสดง UTC time, CPU count และ RAM total/available ให้ error handling เมื่อ command ขาดหรือ query fail โดยไม่แสดง hostname, addresses หรือ credentials อธิบาย quoting และ exit status ที่ใช้

## วัน 24

สร้าง health check รับ service, directory และ threshold ผ่าน arguments Validate ก่อนรัน อ่าน service กับ disk แบบ read-only ใช้ function เพื่อบันทึก status และวนตรวจ required commands ให้มี test cases ปกติ, warning, failure, unreadable/query failure และ invalid input

เลือก threshold จากค่าที่วัดได้หรือ simulated output ที่ระบุชัด ห้ามสร้าง CPU load หรือเติม disk ใช้เฉพาะ synthetic service ที่ผู้สอนยืนยัน ห้ามเพิ่ม auto-restart หรือ cleanup disk ให้ script

## วัน 25

ติดตั้ง user schedule ด้วย marker ของบทเรียนหลัง manual tests ผ่าน เก็บหลักฐานสอง scheduler timestamps และ exit codes ตรวจว่าลบ schedule แล้วงานเดิมยังอยู่ ให้ผู้สอนเลือกหนึ่ง changed condition เช่น threshold ใหม่ แล้วอธิบายและทดสอบซ้ำ

ส่ง script, test matrix และคำอธิบายที่ทำเองผ่าน private channel ใช้ [AI policy](../../../docs/ai-usage-policy.md) และ cleanup/recovery ในบทเรียน ห้ามส่ง raw crontab ของงานอื่นหรือ log ที่มีข้อมูลจริง
