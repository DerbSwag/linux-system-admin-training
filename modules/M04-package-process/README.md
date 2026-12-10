# M04 Package and Process Management

## 1. Learning objectives

แยก package index จาก installed package ได้ อ่าน metadata และ file list ของ package ใช้ apt ภายใต้การอนุมัติ ระบุ process ด้วย UID/PID และ command line ก่อนส่ง signal อธิบาย CPU/RAM, jobs, foreground/background และพิสูจน์ว่าไม่กระทบ process อื่น

## 2. Prerequisites

ผ่าน [M03](../M03-user-management/README.md) Ubuntu training VM มี controlled egress หรือ approved package source ผู้สอนอนุมัติ package operations และ package tree ก่อนเริ่ม หากยังไม่อนุมัติให้ทำเฉพาะ read-only discovery และบันทึก installation เป็น NOT_RUN ทุก block เป็น **Ubuntu Bash** ใช้บัญชี non-root โดยยกระดับเฉพาะ apt operations ที่ระบุ

อ่าน [Safety](../../docs/lab-safety.md) และตรวจว่ามีเวลา/console สำหรับ recovery โปรแกรมที่ใช้ฝึก process คือ sleep ของผู้เรียนเท่านั้น

## 3. Estimated learning time

วัน 10 ใช้ 150 นาที package/index 30 · discovery และ approved install 60 · independent package lab 40 · evidence 20 วัน 11 ใช้ 150 นาที process/signals 30 · guided jobs 45 · independent troubleshooting 45 · recovery/review 30

## 4. Theory

Package คือชุดไฟล์และ metadata ที่ติดตั้งและติดตามด้วย package manager apt ใช้ repository index เพื่อค้นหาและแก้ dependencies apt update เปลี่ยน index ส่วน apt install ติดตั้ง package และ dependency ตามแผนที่แสดง dpkg อ่านสถานะและไฟล์ของ package ในเครื่อง แยกจากการตรวจว่ามีรุ่นใหม่ใน repository

Process คือโปรแกรมที่กำลังทำงาน มี PID, owner, parent และสถานะ PID อาจถูกนำกลับมาใช้หลัง process จบ จึงต้องยืนยัน owner/command ก่อนส่ง signal ทุกครั้ง ps เป็น snapshot ส่วน top แสดงตัวอย่างการใช้ทรัพยากรต่อเนื่อง %CPU ขึ้นกับช่วงวัดและจำนวน CPU ที่ใช้ได้ %MEM กับ resident memory เป็นคนละมุมของข้อมูล หนึ่ง sample ยังไม่พอจะสรุป incident

Foreground job ครอบ terminal จนจบ ส่วน & เริ่ม background job ที่ยังผูกกับ shell jobs/bg/fg ใช้กับ job table ของ shell ปัจจุบัน Ctrl+Z ส่งสัญญาณหยุด foreground job ชั่วคราว แล้ว bg กลับไปรัน background ส่วน Ctrl+C ส่ง interrupt ให้ foreground process group

kill ส่ง signal ค่าเริ่มต้นคือ TERM ซึ่งเปิดโอกาสให้โปรแกรมจบอย่างเหมาะสม KILL บังคับจบทันทีและ process จัดการ cleanup ไม่ได้ ใช้เฉพาะเป้าหมายที่ยืนยันและจำเป็นใน lab การส่ง signal ไม่รับประกันว่าปัญหาต้นเหตุจะหาย

## 5. Command reference

| Syntax | หน้าที่/options/สิทธิ์ | ผลที่คาด |
|---|---|---|
| apt search '^tree$' · apt show tree | ค้นตาม pattern / อ่าน metadata · non-root | ชื่อรุ่น dependencies และคำอธิบายตาม index ในเครื่อง |
| apt list --installed tree | --installed จำกัด package ที่ติดตั้ง · non-root | มี installed entry เมื่อ package มีอยู่ |
| dpkg -s tree · dpkg -L tree | สถานะ / file list ในเครื่อง · non-root | Status และ paths ตาม package database |
| sudo apt update | refresh index · ผู้สอนอนุมัติ | อ่าน warnings/errors ทุก repository แม้ command คืน 0 |
| sudo apt install tree | เสนอแผนติดตั้งพร้อม dependencies · ผู้สอนอนุมัติ | อ่านรายการและพื้นที่ก่อนตอบรับ ไม่ใส่ -y |
| ps -p PID -o user,pid,ppid,stat,%cpu,%mem,args | เลือก PID และคอลัมน์ · non-root | owner, identity และสถานะของเป้าหมาย |
| pgrep -u UID -a -x sleep | จำกัด owner และชื่อเต็ม -a แสดง args · non-root | รายการ process สำหรับตรวจสอบ |
| top -p PID | จำกัดหน้าจอที่ PID · non-root | ดู samples ใช้ q ออก |
| sleep 300 & · jobs -l | เริ่ม job ฝึกและอ่าน job table · non-root | เห็น job/PID ใน shell นี้ |
| bg %+ · fg %+ | ต่อ job ปัจจุบันใน background / foreground · non-root | ใช้เฉพาะเมื่อ jobs ยืนยันว่าเป็น lab sleep |
| kill -TERM PID · wait PID | ส่ง TERM แล้วรอ child · เจ้าของ process | process จบ wait อาจได้ nonzero เพราะ signal |

PID และ UID ในตารางเป็น syntax ให้อ่านและเลือกค่าจริงจาก process ฝึกตาม guided lab ก่อนใช้ อ่าน man apt, apt-cache, dpkg, ps, pgrep, top, kill และ help jobs/bg/fg/wait [Ubuntu package management](https://ubuntu.com/server/docs/how-to/software/package-management/)

## 6. Guided exercises

### วัน 10 · Package discovery

จดว่า tree ติดตั้งอยู่ก่อนหรือไม่ รวม version ถ้ามี เก็บ exit status ของ dpkg -s ทันที หาก package ไม่มี nonzero เป็นผลที่ต้องอธิบาย

```bash
apt search '^tree$'
apt show tree
apt list --installed tree
dpkg -s tree
package_rc=$?
printf 'package status exit=%s\n' "$package_rc"
```

หลังผู้สอนอนุมัติ source, egress และ package แล้ว ใช้ Ubuntu Bash อ่านแผนก่อนยืนยัน หากเสนอถอด package ที่ไม่เกี่ยวข้องให้หยุดขอผู้สอนตรวจ

```bash
sudo apt update
update_rc=$?
printf 'update exit=%s\n' "$update_rc"
```

อ่าน warnings ว่า index ของทุก source อัปเดตได้หรือไม่ หากมีปัญหาให้หยุดก่อน install ผู้สอนยืนยันผลแล้วจึงรัน

```bash
sudo apt install tree
install_rc=$?
printf 'install exit=%s\n' "$install_rc"
dpkg -s tree
dpkg -L tree
tree --version
```

คาดว่า dpkg แสดง installed และ tree แสดง version ตาม source ที่อนุมัติ ใช้ tree -L 2 กับ directory ฝึก โดย -L จำกัดความลึก อย่าอ่านทั้งระบบเพื่อส่งหลักฐาน

### วัน 11 · Owned process และ TERM

เปิด SSH session ใหม่สำหรับ process lab ตรวจ jobs -l ให้ไม่มีงานเดิมก่อนเริ่ม ใช้ terminal เดิมจนจบ block ไม่คัดลอก PID จากรายงานเก่า

```bash
jobs -l
sleep 300 &
lab_pid=$!
printf 'lab pid=%s\n' "$lab_pid"
ps -p "$lab_pid" -o user,pid,ppid,stat,%cpu,%mem,args
pgrep -u "$(id -u)" -a -x sleep
top -p "$lab_pid"
```

ใน top ใช้ q กลับ shell คาดว่า sleep ใช้ CPU ต่ำและยังมี PID ในช่วง 300 วินาที หากหมดเวลาแล้วให้เริ่ม lab ใหม่และเก็บ PID ใหม่

**อาจสูญเสียงานของ process** ก่อนส่ง signal ตรวจ owner และ args ให้เป็น sleep 300 ที่เพิ่งสร้าง โค้ดต่อไปตรวจซ้ำและหยุดหากเป้าหมายไม่ตรง ใช้เฉพาะ terminal ที่ยังมี lab_pid จากขั้นก่อน

```bash
if test -z "${lab_pid:-}"; then
    printf 'No lab PID in this shell; restart the guided process lab\n'
elif test "$(ps -p "$lab_pid" -o uid= | tr -d ' ')" != "$(id -u)"; then
    printf 'Owner mismatch or process ended; stop and inspect\n'
elif test "$(ps -p "$lab_pid" -o args=)" != 'sleep 300'; then
    printf 'Command mismatch; stop and inspect\n'
else
    kill -TERM "$lab_pid"
    signal_rc=$?
    wait "$lab_pid"
    wait_rc=$?
    printf 'signal exit=%s; wait exit=%s\n' "$signal_rc" "$wait_rc"
    ps -p "$lab_pid" -o user,pid,stat,args
fi
```

คาดว่า kill สำเร็จ process จบ และ wait ของ process ที่จบด้วย TERM ได้ nonzero โดย Bash มักได้ 143 การไม่พบ PID หลังจบทำให้ ps nonzero ได้เช่นกัน การตรวจซ้ำลดความผิดพลาดแต่ยังมีช่วงระหว่างตรวจและส่ง signal จึงใช้เฉพาะ process ฝึกที่เพิ่งสร้าง

### Foreground/background rehearsal

ใช้ session สำหรับ lab ที่ไม่มี jobs เดิม รัน Ubuntu Bash

```bash
sleep 120
```

ขณะยังรันกด Ctrl+Z แล้วอ่าน jobs -l ทำนาย state จากนั้นใช้ bg %+ เฉพาะเมื่อ current job เป็น sleep ของ lab ตรวจ jobs อีกครั้งแล้วใช้ fg %+ กลับ foreground และกด Ctrl+C เพื่อจบ ห้ามใช้ job number จาก terminal อื่น

## 7. Independent exercises

ทำ [Package incident และ process challenge](exercises/lab.md) ส่ง command plan ก่อนใช้ sudo และหลักฐานว่า process ที่เกี่ยวข้องเป็นของตนเอง

## 8. Troubleshooting scenarios

**apt update มี warning แต่ exit status เป็น 0**

1. อ่านบรรทัด warning และแยกจากผล dpkg ในเครื่อง
2. ตรวจว่า index ที่ใช้มาจากการ update ครั้งล่าสุดครบหรือใช้ cached index
3. ให้ผู้สอนตรวจ approved source/egress จากหลักฐานที่ redact แล้ว โดยยังไม่เพิ่ม repository หรือปิดการตรวจความปลอดภัย

**pgrep ไม่พบ PID ที่จดไว้**

1. ดูเวลาที่เริ่ม sleep และ terminal ที่ใช้อยู่
2. ตรวจ owner filter, ชื่อ process และดูว่า job จบแล้วหรือยัง
3. ตรวจ jobs ใน shell เดิมและ ps จาก PID ปัจจุบัน เริ่ม process ฝึกใหม่แทนการส่ง signal ไป PID เก่า

## 9. Validation checklist

- [ ] แยก package index กับ installed state และอ่าน dependencies ก่อน install
- [ ] ได้อนุมัติ package operations และบันทึกสถานะก่อนทำ
- [ ] ตรวจ owner/PID/command ก่อน TERM และยืนยันผลหลังจบ
- [ ] อธิบาย CPU/RAM samples และข้อจำกัด
- [ ] ใช้ jobs, bg, fg ใน shell ของตนและจบเฉพาะ process lab

## 10. Knowledge assessment

1. apt update ติดตั้ง package รุ่นใหม่หรือไม่
2. apt show ต่างจาก dpkg -s อย่างไร
3. ทำไม exit 0 อย่างเดียวจึงยังไม่พอจะยืนยันว่า index ทุก source สดใหม่
4. ทำไมจึงใช้ pgrep เป็นเครื่องมือค้นหาแต่ยังต้องยืนยันก่อน kill
5. TERM ต่างจาก KILL อย่างไร และ wait nonzero ใน lab นี้หมายถึงอะไร

## 11. Evidence submission requirements

ส่ง [Lab report](../../templates/lab-report.md) และ [Incident report](../../templates/incident-report.md) ส่วนตัว ระบุ approved source ด้วย alias, package status ก่อน/หลัง, process owner/command, ผลคาด/จริง และ exit codes ตัด hostname และ network details ออก

**Cleanup/recovery** ตรวจ jobs -l และ ps ของ process lab ที่ยังอยู่ ยืนยัน owner/command ใหม่ก่อน TERM ห้ามใช้ killall หรือส่ง signal ตามชื่อกว้าง ๆ หากเป้าหมายไม่ตรงให้หยุด คง package ที่มีอยู่ก่อนเรียนไว้ หากติดตั้ง tree ใหม่และต้องคืน baseline ให้ผู้สอน review แผน sudo apt -s remove tree ก่อนอนุมัติ remove โดย -s จำลองแผนและยังไม่ถอด package ไม่ใช้ autoremove แบบเหมารวม หาก install ล้มเหลวให้เก็บ error และขอผู้สอนตรวจ package state ก่อน retry
