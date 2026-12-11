# M06 Layered Diagnosis

ใช้ Ubuntu Bash ตาม [M06](../README.md) บน VM ที่อนุมัติ แก้ได้เฉพาะ workspace ส่วน network จริงต้องมี console/checkpoint และผู้สอน

## วัน 15–16

วาดเส้นทางจากโปรแกรมไปยัง local HTTP server อธิบาย loopback กับ training interface เลือกคำสั่งตรวจเมื่อเจออาการต่อไปนี้ แล้วบันทึก layer ที่หลักฐานรองรับ

- GET / ได้ข้อความ fixture
- GET /missing ได้ 404
- หลังหยุด local server คำร้องเดิมถูก connection refused หรือ timeout ตาม environment

ขอ approved lab hostname จากผู้สอนและเทียบ dig กับ getent บันทึกสิ่งที่ resolver ตอบและสิ่งที่ยังต้องตรวจโดยใช้ aliases ในรายงาน ผล ICMP ต้องไม่ใช้ตัดสินว่า TCP เสียโดยลำพัง

## วัน 17

ทำสำเนา YAML sandbox เปลี่ยน indentation ให้เกิด syntax failure บันทึก error และกู้จาก fixture ให้ generate ผ่าน เลือกคำสั่งเองโดยคง --root-dir ทุกครั้ง

ร่าง change plan ของ network จริง ระบุ VM/interface alias, intended change, validation, SSH session ใหม่, timeout และ console rollback ให้ผู้สอน review ก่อนปฏิบัติ หากไม่มีอนุมัติให้ apply/recovery จริงเป็น NOT_RUN ส่งหลักฐานแบบส่วนตัวและคืนสภาพตามบทเรียน
