# M05 Service Incident

ใช้ [บทเรียน M05](../README.md) และ Ubuntu Bash บน VM ที่ได้รับอนุมัติ ผู้สอนอนุมัติทุกการเปลี่ยน unit/state ใช้เฉพาะ linux-training-M05.service

รับ ticket ว่า “บริการฝึกหยุดหลัง restart” เก็บ status, enable state และ journal ก่อนแก้ เขียน timeline และแยก observation จากสมมติฐาน เลือกคำสั่งเองเพื่อยืนยันว่าเป็น marker หรือสาเหตุอื่น ห้ามแก้ service ระบบอื่นเพื่อให้ demo ผ่าน

หลังผู้สอนยืนยันการแก้เฉพาะ fixture ให้พิสูจน์ active state และ heartbeat หลังแก้สองครั้งที่ห่างกัน 15 วินาที เทียบ timestamps กับ error เก่า

อธิบายผลเมื่อ stop แต่คง enabled และเมื่อ start ขณะ disabled โดยใช้การตรวจแยกกัน ไม่ต้อง reboot VM ส่ง incident report แบบส่วนตัวและทำ cleanup/recovery ตามบทเรียนหลังผู้สอนตรวจหลักฐาน ใช้คำใบ้ทีละระดับเมื่อบันทึกสิ่งที่ตรวจแล้ว
