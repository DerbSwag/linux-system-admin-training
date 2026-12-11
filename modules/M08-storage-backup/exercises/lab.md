# M08 Restore Proof

ใช้ Ubuntu Bash ตาม [M08](../README.md) เฉพาะ image 64 MiB และ paths ของ M08 ต้องมี verified archive และ content manifest ก่อนเริ่ม ห้ามเลือก block device จริงเป็น format target

## Independent recovery

ให้ผู้สอนอนุมัติ destructive rehearsal และยืนยัน snapshot/checkpoint หลังเก็บ backup แล้ว **อาจทำลายข้อมูล** เลือกไฟล์สังเคราะห์หนึ่งไฟล์ใน mount/data ที่ตรวจ mapping แล้ว ลบด้วย rm -i เฉพาะไฟล์นั้น เก็บหลักฐานว่าหายและหยุดแก้ source

เลือกวิธีกู้ด้วย tar ไป directory ว่างชื่อใหม่ ตรวจ archive integrity ก่อน extract จากนั้นใช้ content manifest และ metadata พิสูจน์ผล อย่าคัดลอกคำตอบหรือ manifest ที่สร้างใหม่จากไฟล์ที่เสียมาแทน expected manifest

ใช้สำเนา rsync-restore ที่ verify ไว้ในวัน 21 เป็นแหล่งกู้ด้วย rsync ไป directory ว่างชื่อใหม่ โดยทำ dry-run และรักษา source trailing slash ให้ตรงความตั้งใจ อธิบายว่าผลลัพธ์ที่ตรงกันพิสูจน์อะไรและยังไม่พิสูจน์อะไร คืน source เฉพาะเมื่อผู้สอนตรวจ restored copy แล้ว

## Storage incident

เมื่อ unmount แจ้ง busy ให้เก็บข้อมูลว่า terminal ใดอยู่ใน mount และเลือกการแก้ที่ไม่ force unmount หลังออกจาก directory ให้ตรวจ unmount และ mapping อีกครั้ง เก็บ backup/manifest จนตรวจรับและทำ cleanup ตามบทเรียน ส่งหลักฐานผ่าน private channel โดยตัดชื่อผู้ใช้และ path identifiers จริงออก
