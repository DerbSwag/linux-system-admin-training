# M10 Independent Web Operations

ใช้ Ubuntu Bash ตาม [M10](../README.md) ทุก privileged change ต้องอนุมัติและมี console/checkpoint ใช้ synthetic site กับ approved local image เท่านั้น

## วัน 26

เปลี่ยนข้อความ release ในสำเนาเว็บไซต์ใน workspace ของตนเอง ให้ผู้สอนอนุมัติ deployment ไป M10 document root ตรวจ metadata, nginx -t, HTTP status/body และ log timestamps หลังเปลี่ยน

เก็บ incident หลักฐานว่าการหายของไฟล์กับ service ที่หยุดให้ผลต่างกันอย่างไร กรณี service-stop ทำเฉพาะเมื่อผู้สอนยืนยัน VM ไม่มี service users อื่นและอนุมัติแผน ห้ามหยุด service เพื่อทดลองโดยลำพัง เลือกคำสั่งที่ไม่แก้ข้อมูลก่อนเสนอ recovery

## วัน 27

ตรวจ approved image digest และอธิบายทุก option ของ run command ก่อนใช้ ให้ผู้สอนเลือก changed condition หนึ่งอย่าง เช่นหยุดเฉพาะ container ฝึก เปรียบเทียบ running state, listener, HTTP และ bounded logs จากนั้น start instance เดิมที่ยืนยัน ID/labelแล้วและทดสอบ response ใหม่

ก่อน cleanup อธิบายว่าข้อมูลใดจะหายเมื่อ rm container และหลักฐานใดยืนยันว่า instance/port ถูกถอดแล้ว เก็บผลส่วนตัวและรักษา image/containers อื่นไว้ ไม่มี socket mounts, privileged mode หรือ public publishing
