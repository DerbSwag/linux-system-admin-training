# Git Fundamentals

ใช้กิจกรรมนี้ในวันที่ 5 ภายในเวลาของ M01 ฝึกบน scratch repository ที่ผู้สอนเตรียมไว้ด้วยข้อมูลสังเคราะห์ ใช้ Git จาก Windows หรือ VM ตามที่ผู้สอนเตรียม

| คำสั่ง | Syntax และความหมาย | ผลที่คาด |
|---|---|---|
| `git status --short` | `--short` แสดงสถานะ working tree และ staging area แบบย่อ | เห็นรหัสสถานะไฟล์เมื่อมีการเปลี่ยนแปลง |
| `git diff -- notes.txt` | `--` คั่น options จาก path แสดงการแก้ที่ยังไม่ได้ stage | เห็นบรรทัดที่เปลี่ยนในไฟล์ฝึกที่ tracked |
| `git add -- notes.txt` | Stage เฉพาะไฟล์ฝึกที่ตรวจ diff แล้ว | สถานะของไฟล์ปรากฏใน staging area |
| `git diff --staged -- notes.txt` | `--staged` อ่านสิ่งที่ stage แล้วเทียบกับ commit ล่าสุด | เห็น diff ที่เตรียมไว้ |
| `git log -n 3 --oneline` | `-n 3` จำกัดสาม commit และ `--oneline` แสดงแบบย่อ | เห็นประวัติและข้อความ commit ใน scratch repository ที่มีประวัติ |

ก่อนแก้ไฟล์ทำนายผลของ status หลังแก้และหลัง stage ตรวจ diff ทั้งสองตำแหน่งแล้วอธิบาย working tree, staging area และ commit history ใช้ `git help status` หรือ `git status -h` เพื่ออ่านตัวเลือก เก็บประวัติการฝึกไว้ใน scratch repository ในเครื่อง

[Git documentation](https://git-scm.com/docs)
