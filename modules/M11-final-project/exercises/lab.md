# M11 Student Incident Ticket

## Ticket · TRAINING-WEB-001

คุณได้รับมอบหมายดูแล isolated training server ที่ให้บริการเว็บไซต์สังเคราะห์ผ่าน loopback HTTP และจัดการผ่าน approved SSH path ผู้ใช้ฝึกแจ้งว่า “หลัง maintenance ของ lab ได้ผลเปิดเว็บไม่ตรงกับ release ที่คาด บางคำร้องไม่สำเร็จ” ข้อความนี้เป็น reported symptom ให้ตรวจเองก่อนสรุป

ผู้สอนระบุ VM alias, approved endpoint/path, release marker ที่ต้องการ, incident time window และ change boundary ผ่าน private channel Scenario preparation และคำตอบไม่อยู่ใน ticket นี้

## วัน 28 · Investigation deliverable

สรุปอาการ ขอบเขตและสิ่งที่ยังไม่ทราบ เก็บ read-only evidence ตั้ง hypotheses อย่างน้อยสองข้อ อธิบายคำสั่งและผลที่แยกแต่ละข้อได้ แล้วเสนอแผน recovery พร้อม validation/rollback เพื่อขออนุมัติ ห้ามเริ่มแก้ configuration ก่อนผู้สอนอนุมัติ

## วัน 29 · Delivery deliverable

ทำตาม [Project brief](../../../assessments/final-project-brief.md) ส่ง website release, health-check test matrix, archive/content verification และ restored metadata ที่ยืนยันได้ เขียน handover draft ให้ผู้ดูแลอีกคนทำซ้ำได้

## วัน 30 · Assessment deliverable

รับ scenario ที่ผู้สอนเลือกในขอบเขตเดิม วินิจฉัยและทำ approved recovery แสดง service outcome หลังแก้ และสาธิตซ้ำเมื่อผู้สอนเปลี่ยนหนึ่งเงื่อนไข ส่ง incident report, handover และข้อจำกัดที่ยังมีจริง

ใช้ Ubuntu Bash ตาม [M11](../README.md) พร้อม safety/checkpoints และ cleanup ของบทเรียน ห้ามส่ง credentials, raw private network details หรือ instructor-only answers ลง public repository
