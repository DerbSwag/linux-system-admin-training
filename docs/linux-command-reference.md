# Linux Command Reference

ทดลองคำสั่งบน VM lab ที่ได้รับมอบหมายเท่านั้น ค่า `LAB_USER` และ `LAB_HOST` เป็นช่องสำหรับแทนค่าจากผู้สอน อ่านคู่มือและคาดการณ์ผลก่อนรัน

| คำสั่ง | Syntax และ options | ผลที่คาดและวิธีตรวจ |
|---|---|---|
| `man -k filesystem` | `-k` ค้นชื่อและคำอธิบายในฐานข้อมูลคู่มือ | เห็นรายการหน้าและ section หากไม่มีรายการให้ลองคำค้นที่เฉพาะขึ้นหรือเปิดชื่อคำสั่งโดยตรง |
| `man 1 ssh` | `1` เลือก section คำสั่งผู้ใช้ | อ่าน SYNOPSIS และ OPTIONS ใช้ `q` กลับ shell |
| `pwd` / `ls -l` | `pwd` แสดง working directory และ `ls -l` แสดงรายการแบบยาว | เห็น path, owner, permissions และชื่อไฟล์ใน directory ที่ตั้งใจ |
| `cat /etc/os-release` | อ่านไฟล์ข้อมูล OS | ตรวจ `ID` และ `VERSION_ID` จาก console |
| `nproc` / `free -m` | นับ CPU ที่ process ใช้ได้ และแสดง RAM เป็น MiB | อ่าน total กับ available แยกกัน |
| `lsblk -o TYPE,SIZE` | `-o` เลือกคอลัมน์ชนิดและขนาด | แยกขนาด disk จาก partition และ volume |
| `df -h /` | `-h` แสดงหน่วยอ่านง่าย และ `/` เลือก filesystem ของ root | อ่าน Size และ Avail เทียบกับดิสก์ที่จัดไว้ |
| `ip -br link` | `-br` สรุปรายการ และ `link` เลือกข้อมูล interface | เห็น interface และ link state ตรวจเฉพาะใน lab และ redact ก่อนส่ง |
| `systemctl is-active ssh.service ssh.socket` | ตรวจ activity ของ service และ socket | อ่านผลราย unit บน Ubuntu SSH อาจพร้อมรับผ่าน socket ขณะที่ service ยัง inactive |
| `ssh -V` / `ssh LAB_USER@LAB_HOST` | `-V` แสดง client version ส่วนรูปแบบ user@host ใช้เลือกเป้าหมาย | ตรวจ host fingerprint ก่อนยืนยัน จากนั้นใช้ `whoami` ตรวจบัญชี |
| `nano notes.txt` | เปิดไฟล์ฝึก ใช้ Ctrl+O, Enter เพื่อบันทึก และ Ctrl+X เพื่อออก | เปิดไฟล์ซ้ำและยืนยันข้อความที่บันทึก |
| `vi notes.txt` | ใช้ `h j k l` เคลื่อน, `i` พิมพ์, Esc กลับ Normal mode, `:wq` บันทึกและออก | อ่านไฟล์ซ้ำ ใช้ `:q!` เมื่อตั้งใจทิ้งการแก้ไขที่ยังไม่บันทึก |

ฝึก Nano และ Vim ด้วยไฟล์ข้อความสังเคราะห์ใน home directory ระหว่าง M00 หรือวันที่ 3 ตามเวลาที่ผู้สอนจัด คู่มืออ้างอิงเพิ่มเติมอยู่ใน [Ubuntu Server documentation](https://documentation.ubuntu.com/server/)

ต้องมี Nano และอย่างน้อยหนึ่งคำสั่งจาก vi หรือ Vim หากมีเฉพาะ Vim ให้เรียก vim notes.txt ปุ่มที่สอนเป็น basic vi-compatible navigation
