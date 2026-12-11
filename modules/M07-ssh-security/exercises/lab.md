# M07 Access Recovery Plan

ใช้ [M07](../README.md) โดยระบุ terminal ตามบทเรียน ขออนุมัติผู้สอนก่อนเปลี่ยน account files, SSH policy หรือ UFW และต้องมี console/checkpoint

เขียน trust diagram แยก host key, user public key และ private key แล้วสาธิต key-only login โดยไม่ใช้ password fallback ส่งเพียงผลการตรวจและ alias

ในสำเนา sandbox config เพิ่ม directive ที่สะกดผิด เก็บ validation error และ exit code คืน fixture ให้ -t ผ่าน ห้ามแก้ไฟล์จริงเพื่อสร้าง syntax failure

ร่างตาราง allow/deny สำหรับ management source และ canary ที่ผู้สอนอนุญาต ระบุ listener port, current policy, proposed rule, config validation, session ใหม่และ console rollback ให้ผู้สอน review ก่อน apply หากไม่มี approval ให้รายงานขั้นนี้ NOT_RUN

หลัง test ที่อนุมัติ อธิบายสาเหตุโดยใช้ effective config และ log timestamps แทนการสันนิษฐานจาก session เดิม คืนเฉพาะการเปลี่ยนของ lab ตามบทเรียนและส่งหลักฐานส่วนตัว ห้ามส่ง verbose log ทั้งชุดที่มีข้อมูลผู้ใช้หรือ network
