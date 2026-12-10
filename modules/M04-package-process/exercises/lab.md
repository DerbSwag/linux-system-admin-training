# M04 Independent Lab

ใช้ [M04](../README.md) Ubuntu Bash บัญชี training การเปลี่ยน package ต้องได้รับอนุมัติ ใช้ process ที่สร้างเองเท่านั้น

## วัน 10 · Package ticket

เหตุการณ์สังเคราะห์คือ “โปรแกรม tree ใช้ไม่ได้หลังผู้เรียนคิดว่า apt update ติดตั้งให้แล้ว” ออกแบบ read-only checks เพื่อแยกว่า command ไม่อยู่ใน PATH, package ไม่ติดตั้ง หรือ index lookup มีปัญหา อธิบายว่าแต่ละคำสั่งพิสูจน์อะไรได้

ขอผู้สอนอนุมัติหนึ่ง package จาก approved list และอ่าน metadata, dependencies, installed state และ file list ตามกรณี หากไม่ได้รับอนุมัติให้รายงาน installation เป็น NOT_RUN และทำส่วนวิเคราะห์ต่อ ห้ามแก้ sources หรือเพิ่ม repository เพื่อให้โจทย์ผ่าน

## วัน 11 · Process ticket

สร้าง sleep อายุ 240 วินาทีของตนหนึ่งตัว เก็บ PID ใน shell เดิม แล้วพิสูจน์ owner, command, state และ resource usage อย่างน้อยสอง samples อธิบายว่าไม่มี CPU load สูงเพราะเหตุใด

ส่ง command plan สำหรับ TERM ที่ตรวจ identity อีกครั้งก่อนใช้ แล้วพิสูจน์การจบพร้อมแปลผล wait หาก PID หมดอายุให้สร้างใหม่ เก็บหลักฐานความผิดพลาดและสาเหตุโดยไม่ส่ง signal ไป PID เก่า เปรียบเทียบ jobs กับ ps ว่ามอง process จากขอบเขตใด

## Recovery และส่งงาน

จบเฉพาะ process ที่สร้างใน lab หลังยืนยันตัวตน อย่าคัดลอก kill block ที่ตรวจ sleep 300 จาก guided lab มาใช้กับ sleep 240 โดยไม่เข้าใจเงื่อนไข ให้เลือกคำสั่งและ guard ที่สอดคล้องกับงานตนเอง ส่งรายงานส่วนตัวตาม template และใช้ cleanup package ตามที่ผู้สอนอนุมัติ
