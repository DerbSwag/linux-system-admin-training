# M03 User and Group Management

## 1. Learning objectives

อ่าน UID/GID และ group membership ได้ สร้างและปรับบัญชีสังเคราะห์ภายใต้การอนุมัติของผู้สอน ใช้ sudo เฉพาะงานที่จำเป็น สร้าง shared directory แล้วพิสูจน์สมาชิกกลุ่มเขียนได้และบัญชีนอกกลุ่มถูกปฏิเสธ พร้อมวินิจฉัย session membership ที่ยังไม่อัปเดต

## 2. Prerequisites

ผ่าน [M02](../M02-filesystem-permissions/README.md) ใช้ Ubuntu training VM เฉพาะตน ผู้สอนอนุมัติ account/group changes และการใช้ sudo ก่อนเริ่ม มี console recovery และ recovery point ตาม [Safety](../../docs/lab-safety.md) ทุก block เป็น **Ubuntu Bash** บัญชีที่ใช้มีเฉพาะ lt02a, lt02b, lt02c และกลุ่ม lt02team

ผู้เรียนยังใช้บัญชีเดิมเป็นหลัก การสาธิต sudo ใช้สิทธิ์ที่ผู้สอนจัดไว้ตามขอบเขต lab ให้ผู้สอนเป็นผู้รันส่วนที่ต้องสิทธิ์เพิ่มหากบัญชีผู้เรียนไม่มีสิทธิ์

## 3. Estimated learning time

วัน 8 ใช้ 150 นาที identity/NSS 30 · approved account lab 60 · membership 35 · evidence 25 วัน 9 ใช้ 150 นาที shared directory 55 · independent lab 45 · troubleshooting 30 · knowledge review 20

## 4. Theory

UID ระบุผู้ใช้และ GID ระบุกลุ่ม ชื่อถูกแปลงผ่านฐานข้อมูล identity ของระบบ getent ใช้ lookup ผ่าน NSS จึงเหมาะกว่าการสันนิษฐานว่าทุกบัญชีอยู่ใน /etc/passwd UID 0 คือ root ส่วนบัญชีอื่นควรมีสิทธิ์ตามหน้าที่ กลุ่มหลักต่างจาก supplementary groups บัญชีบริการมักมี shell ที่ปิด login และใช้กับ process ตามหน้าที่

adduser เป็นเครื่องมือระดับสูงของ Ubuntu ที่ช่วยสร้าง home และตั้งค่าเริ่มต้น useradd เป็นเครื่องมือระดับต่ำที่ต้องระบุ options ตามต้องการ usermod -aG เพิ่ม supplementary group โดยรักษารายการเดิม หากใช้ -G โดยขาด -a อาจแทนรายการเดิมทั้งหมด

sudo รันคำสั่งด้วย identity ที่นโยบายอนุญาต -u เลือกผู้ใช้เป้าหมาย -l อ่านสิทธิ์ที่ตนได้รับ หลีกเลี่ยง shell root ถาวร บัญชีสังเคราะห์ใน lab นี้ไม่ต้องเพิ่มเข้ากลุ่ม sudo

Directory mode 2770 ให้ owner/group rwx ตัด other และใช้ setgid bit เพื่อให้รายการใหม่รับ group ของ directory Setgid ไม่ได้ทำให้ไฟล์เขียนร่วมกันเสมอ ต้องตรวจ file mode และ umask ของ process ที่สร้างไฟล์ด้วย Existing login session อาจมี group list เก่า แม้ id ตามชื่อบัญชีอ่านข้อมูลใหม่ได้แล้ว

## 5. Command reference

| Syntax | หน้าที่/options/สิทธิ์ | ผลที่คาด |
|---|---|---|
| whoami · id · groups | อ่าน identity ของ process ปัจจุบัน · non-root | UID, primary และ supplementary groups |
| id lt02a · getent passwd lt02a | อ่านบัญชีเป้าหมายผ่าน NSS · non-root | UID/GID, home และ shell ที่สร้างจริง |
| getent group lt02team | อ่านกลุ่มตามชื่อ · non-root | group entry และ supplementary members |
| sudo -l | อ่าน sudo policy ของตน | รายการสิทธิ์หรือข้อความปฏิเสธตามนโยบาย |
| sudo adduser --disabled-password --gecos '' lt02a | สร้างบัญชีและ home โดยยังปิด password login · อนุมัติก่อน | getent เห็นบัญชีและ home ถูกสร้าง |
| sudo useradd -M -s /usr/sbin/nologin lt02c | -M ไม่สร้าง home -s กำหนด shell · อนุมัติก่อน | บัญชีสำหรับทดสอบคำสั่ง ไม่เปิด interactive login |
| sudo groupadd lt02team | สร้างกลุ่ม lab · อนุมัติก่อน | getent group คืน entry |
| sudo usermod -aG lt02team lt02a | เพิ่มกลุ่มโดยรักษากลุ่มอื่น · อนุมัติก่อน | id lt02a แสดงกลุ่มใหม่ |
| sudo passwd -S lt02a | -S อ่านสถานะ password · ผู้สอนอนุมัติ | สถานะ locked/password โดยไม่แสดง password hash |
| sudo passwd lt02a | ตั้ง password แบบ interactive · ผู้สอนอนุมัติเฉพาะการสาธิต | prompt ไม่ echo ตัวอักษร เก็บข้อมูลลับใน VM |
| sudo passwd -l lt02a | -l ล็อก password · อนุมัติก่อน | password login ถูกล็อก ไม่ใช่การปิดทุกวิธี authentication |
| sudo -u lt02a -- id | -- จบ options รัน id ด้วยผู้ใช้เป้าหมาย · อนุมัติก่อน | เห็น identity ของบัญชีสังเคราะห์ |
| sudo install -d -o root -g lt02team -m 2770 PATH | สร้าง directory พร้อม owner/group/mode · อนุมัติก่อน | directory มี setgid และกลุ่ม lab |

อ่าน man adduser, useradd, usermod, passwd, sudo และ install ตรวจ options กับ Ubuntu 24.04 ใน guest ก่อนใช้ [Ubuntu usermod manual](https://manpages.ubuntu.com/manpages/noble/en/man8/usermod.8.html)

## 6. Guided exercises

### วัน 8 · ตรวจ collision ก่อนสร้างบัญชี

ผู้สอนตรวจว่า names และ directory ต่อไปนี้ยังไม่ใช้กับงานอื่น หากพบแม้หนึ่งรายการให้หยุด ไม่ปรับหรือยึดบัญชีเดิมมาใช้ ทุก lookup เมื่อไม่พบอาจ exit nonzero ซึ่งคาดหมายได้

```bash
getent passwd lt02a lt02b lt02c
getent group lt02team
ls -ld /srv/linux-training-M03
```

หลังผู้สอนอนุมัติและบันทึกการตรวจแล้วจึงสร้าง

```bash
sudo groupadd lt02team
sudo adduser --disabled-password --gecos '' lt02a
sudo adduser --disabled-password --gecos '' lt02b
sudo useradd -M -s /usr/sbin/nologin lt02c
sudo usermod -aG lt02team lt02a
sudo usermod -aG lt02team lt02b
id lt02a
id lt02b
id lt02c
getent group lt02team
sudo passwd -S lt02a
```

คาดว่า a/b เป็นสมาชิก lt02team และ c ไม่เป็นสมาชิก UID/GID จริงอาจต่างกันตาม VM ให้บันทึก alias และค่าที่ได้เฉพาะส่วนจำเป็น การใช้ sudo -u รันคำสั่งต่อไปไม่ต้องเปิด password login ให้บัญชีเหล่านี้ lt02c ใช้ nologin เป็น shell แต่ผู้ดูแลที่นโยบายอนุญาตยังใช้ sudo -u รัน cat โดยตรงได้ จึงทดสอบ file access ได้โดยไม่เปิด interactive login

ให้ผู้สอนอธิบาย passwd จากคู่มือ หากอนุมัติสาธิตการตั้ง password ให้รัน sudo passwd lt02a แบบ interactive เท่านั้น ใช้ค่าที่สร้างสำหรับ lab และไม่พิมพ์ลงคำสั่ง รายงาน ภาพหน้าจอ หรือ AI จากนั้นให้ผู้สอนล็อกคืนด้วย sudo passwd -l lt02a และตรวจ -S

### วัน 9 · Shared directory และ access tests

ตรวจ names และผล id ก่อนทำนายผล ขั้นตอนนี้ใช้สิทธิ์ที่ผู้สอนอนุมัติ เขียนเฉพาะ directory ฝึก

```bash
sudo install -d -o root -g lt02team -m 2770 /srv/linux-training-M03
ls -ld /srv/linux-training-M03
sudo -u lt02a -- sh -c 'umask 0007; printf "synthetic handover\n" > /srv/linux-training-M03/handover.txt'
sudo -u lt02a -- id
ls -l /srv/linux-training-M03/handover.txt
sudo -u lt02b -- cat /srv/linux-training-M03/handover.txt
sudo -u lt02b -- sh -c 'printf "reviewed by synthetic peer\n" >> /srv/linux-training-M03/handover.txt'
sudo -u lt02c -- cat /srv/linux-training-M03/handover.txt
denied_rc=$?
printf 'outside-group read exit=%s\n' "$denied_rc"
```

คาดว่า directory 2770 และไฟล์ใหม่ 660 group lt02team สมาชิก b อ่าน/append ได้ ส่วน c ถูกปฏิเสธ ตรวจเนื้อหาด้วย a อีกครั้ง การใช้ sh -c ให้ redirection ทำด้วย identity เป้าหมาย หากเขียนเครื่องหมาย > นอก sudo shell การเขียนจะเกิดจาก shell ของผู้เรียนแทน

## 7. Independent exercises

ทำ [Shared handover challenge](exercises/lab.md) โดยบันทึก matrix ของ a/b/c และอธิบายว่าสิทธิ์มาจาก group หรือ file mode ห้ามเพิ่ม c เข้ากลุ่มเพื่อให้การทดสอบ denied ผ่าน

## 8. Troubleshooting scenarios

**เพิ่ม group แล้ว session เดิมยังถูกปฏิเสธ**

1. เปรียบเทียบ id ที่ไม่มีชื่อกับ id ตามชื่อบัญชี
2. ตรวจว่า shell ที่ทดสอบเริ่มก่อนหรือหลังเปลี่ยน membership
3. เริ่ม session ทดสอบใหม่ที่ผู้สอนอนุมัติ หรือใช้ sudo -u กับบัญชีสังเคราะห์แล้วเทียบ id พร้อมตรวจ parent directory

**สมาชิกอ่านได้แต่ append ไม่ได้**

1. เก็บ error และ identity ที่รัน operation
2. ตรวจทั้ง directory group, file group และ file write bit
3. พิจารณา setgid กับ umask ของคำสั่งที่สร้างไฟล์ แล้วแก้เฉพาะไฟล์ฝึกที่ระบุ

## 9. Validation checklist

- [ ] ตรวจ name collision และรับอนุมัติ account changes แล้ว
- [ ] อ่าน UID/GID และแยก primary/supplementary groups ได้
- [ ] สมาชิกอ่าน/เขียนได้และบัญชีนอกกลุ่มถูกปฏิเสธจริง
- [ ] อธิบาย 2770, umask 0007 และ redirection identity
- [ ] ใช้ password อย่างปลอดภัยและคงบัญชีฝึกตามขอบเขตที่กำหนด

## 10. Knowledge assessment

1. id และ id ตามชื่อบัญชีอาจสะท้อน membership ต่างกันอย่างไร
2. usermod -G ต่างจาก -aG อย่างไรและมีผลต่อกลุ่มเดิมอย่างไร
3. setgid directory รับประกัน group write ของไฟล์ใหม่หรือไม่
4. ทำไม password lock จึงยังต้องตรวจ authentication methods อื่น
5. จะหาหลักฐานใดก่อนใช้ sudo แก้ permission failure

## 11. Evidence submission requirements

ส่ง [Lab report](../../templates/lab-report.md) ผ่าน private channel เก็บ identity, mode, กลุ่ม, operation, ผลคาด/ผลจริง และ exit status เฉพาะจำเป็น รายงานอธิบายเหตุผลโดยไม่บันทึก password หรือ hashes

**Cleanup · อาจทำลายข้อมูล** ให้ผู้สอนตรวจบัญชีและ UID ว่าเป็นชุดที่สร้างใน lab นี้ เก็บหลักฐานและ snapshot/recovery point ก่อนลบ ผู้สอนลบเฉพาะไฟล์ใน /srv/linux-training-M03 ที่สร้างตามรายงานด้วย rm -i แล้วใช้ rmdir เมื่อว่าง จากนั้นใช้ userdel -r กับ lt02a/lt02b, userdel กับ lt02c และ groupdel lt02team เมื่อไม่มีงานอื่นใช้ อธิบายว่า -r ลบ home/mail spool ด้วยและอาจมีไฟล์บัญชีเหลือที่อื่น หาก identity ไม่ตรงให้หยุด หากตั้งค่าสิทธิ์ผิดให้คืน directory 2770 และไฟล์ handover.txt เป็น 660 group lt02team ภายใต้การตรวจของผู้สอน
