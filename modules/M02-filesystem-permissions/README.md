# M02 Filesystem and Permissions

## 1. Learning objectives

อธิบาย filesystem hierarchy, hidden files, symbolic/hard links และ owner/group/mode ได้ เลือก chmod แบบ numeric และ symbolic แล้วพิสูจน์ทั้ง allowed และ denied access ด้วยบัญชี non-root อธิบาย umask และผลของ directory permissions ได้

## 2. Prerequisites

ผ่าน [M01](../M01-linux-fundamentals/README.md) ใช้ Ubuntu training VM และบัญชีปกติ อ่าน [Lab safety](../../docs/lab-safety.md) ผู้สอนอนุมัติก่อนการสาธิต chown ที่ใช้ sudo ทุก block เป็น **Ubuntu Bash** งานเขียนจำกัดที่ ~/linux-training/M02

## 3. Estimated learning time

วัน 6 ใช้ 150 นาทีสำหรับ hierarchy/types 30, guided links 60, independent links 40 และหลักฐาน 20 วัน 7 ใช้ 150 นาทีสำหรับ permissions/umask 30, allowed/denied lab 60, troubleshooting 40 และประเมิน 20

## 4. Theory

/home เป็นที่เก็บงานผู้ใช้ /etc เป็น configuration /var เป็นข้อมูลเปลี่ยนแปลง /tmp เป็นพื้นที่ชั่วคราวที่ไม่ควรใช้เก็บหลักฐานถาวร และ /usr เป็นโปรแกรม/ข้อมูลระบบ เรียน hierarchy ด้วยการอ่าน หลีกเลี่ยงการแก้ข้อมูลระบบ

Regular file เก็บข้อมูล ส่วน directory เก็บรายการชื่อและอ้างอิงไฟล์ Hidden file คือชื่อขึ้นต้นด้วยจุดและแสดงด้วย ls -a Hard link เป็นอีกชื่อของ inode เดียวกันภายใน filesystem เดียว ส่วน symbolic link เก็บ path ไปยังเป้าหมายและเป็น dangling link ได้เมื่อ path เป้าหมายหาย

Permissions มีสามชุด owner/group/other สำหรับไฟล์ r อ่านเนื้อหา w แก้เนื้อหา x เรียกโปรแกรม ส่วน directory r อ่านรายชื่อ w เพิ่ม/ลบชื่อ และ x traverse เข้าถึงรายการด้วยชื่อได้ การลบชื่อขึ้นกับสิทธิ์ของ directory และข้อจำกัดเพิ่มเติม เช่น sticky bit

Mode ตรวจ owner ก่อน แล้ว group และ other ตาม identity ของ process การมีสิทธิ์จาก other ไม่ชดเชย owner bits ที่ถูกปฏิเสธ Root อาจข้ามข้อจำกัดได้ จึงใช้ non-root ทดสอบ Numeric r=4, w=2, x=1 ดังนั้น 640 คือ owner rw, group r, other ว่าง Symbolic u/g/o เลือกชุด และ +/- เพิ่มหรือลดสิทธิ์

umask เป็น mask ที่ตัด bits จาก mode ตั้งต้น โปรแกรมทั่วไปขอไฟล์ 666 และ directory 777 เช่น mask 027 ให้ไฟล์ 640 และ directory 750 ไฟล์ใหม่ทั่วไปจึงไม่ได้ x เพียงเพราะ mask อนุญาต umask ไม่เปลี่ยนไฟล์เดิม

## 5. Command reference

| Syntax | หน้าที่/options/สิทธิ์ | ผลที่คาด |
|---|---|---|
| ls -la · ls -li file | -a รวม hidden -i แสดง inode · ผู้ใช้ทั่วไป | อ่าน type, mode, owner, group และ inode |
| stat file | อ่าน metadata · ผู้ใช้ทั่วไป | เปรียบเทียบ inode, link count และ access mode |
| ln source hard.txt | สร้าง hard link · ผู้ใช้ทั่วไปใน workspace | inode เดียวกับ source และ link count เพิ่ม |
| ln -s source symbolic.txt | -s สร้าง symlink · ผู้ใช้ทั่วไป | symlink มี path เป้าหมายและ inode ต่าง |
| chmod 640 file · chmod u-w file | กำหนด mode/ตัด owner write · เจ้าของไฟล์ | mode ที่ ls แสดงเปลี่ยนตามต้องการ |
| chgrp GROUP file | เปลี่ยน group เป็นกลุ่มที่ตนเป็นสมาชิก · เจ้าของไฟล์ | group เปลี่ยน ตรวจด้วย id ก่อนเลือก |
| sudo chown OWNER:GROUP file | เปลี่ยน owner/group · ผู้สอนอนุมัติและใช้ sudo | owner/group ตรงชื่อที่กำหนด |
| umask · umask 027 | อ่าน/ตั้ง mask ของ shell ปัจจุบัน · ผู้ใช้ทั่วไป | มีผลต่อวัตถุที่สร้างหลังจากนั้น |
| test -r file · test -w file | ตรวจ access ตาม identity ปัจจุบัน · ผู้ใช้ทั่วไป | exit 0 เมื่ออนุญาต ต้องทดสอบ operation จริงประกอบ |

อ่าน man chmod, chown, chgrp, ln, stat และ help umask อ้างอิง [GNU file permissions](https://www.gnu.org/software/coreutils/manual/coreutils.html#File-permissions)

## 6. Guided exercises

### วัน 6 · Types และ links

ทำนายจำนวนชื่อและ inode ก่อนรัน mkdir ต้องสำเร็จใน directory ใหม่ หากมีงานเดิมให้หยุดตรวจ

```bash
mkdir "$HOME/linux-training/M02"
cd "$HOME/linux-training/M02"
printf 'synthetic handover\n' > notes.txt
touch .hidden-note
ln notes.txt hard.txt
ln -s notes.txt symbolic.txt
ls -lai
stat notes.txt hard.txt symbolic.txt
```

คาดว่า notes.txt และ hard.txt มี inode เดียวกัน แต่ symbolic.txt ต่าง ลองเขียนข้อความเพิ่มผ่าน hard.txt ด้วย >> แล้วอ่านทั้งสามชื่อ เหตุใดจึงเห็นข้อมูลเปลี่ยนเหมือนกัน

**อาจทำลายข้อมูล** หลังตรวจ pwd และ ls ให้ลบเฉพาะชื่อ notes.txt ของ fixture นี้ คาดผลก่อนยืนยัน

```bash
rm -i notes.txt
cat hard.txt
cat symbolic.txt
```

คาดว่า hard.txt ยังอ่านได้ ส่วน symlink หาเป้าหมายไม่เจอ กู้ชื่อที่ symlink อ้างด้วย ln จาก hard.txt แล้วอ่าน symbolic.txt ซ้ำ

### วัน 7 · Allowed และ denied access

ตรวจ whoami ให้เป็นบัญชีผู้เรียนก่อนใช้ lab นี้ ทำนายว่า cat และ append จะสำเร็จหรือไม่

```bash
cd "$HOME/linux-training/M02"
chmod 600 notes.txt
cat notes.txt
chmod u-r notes.txt
cat notes.txt
read_rc=$?
printf 'read exit=%s\n' "$read_rc"
chmod u+r notes.txt
chmod u-w notes.txt
printf 'blocked attempt\n' >> notes.txt
write_rc=$?
printf 'write exit=%s\n' "$write_rc"
chmod u+w notes.txt
cat notes.txt
```

คาดว่าขณะตัด u-r การอ่านถูกปฏิเสธ และขณะตัด u-w การ append ถูกปฏิเสธ หลังคืน bits ให้อ่านได้ ข้อความ blocked attempt ต้องไม่เพิ่มเข้าไฟล์ ห้ามรันด้วย sudo เพื่อให้ผ่าน

ทดลอง mask ใน subshell เพื่อคืน mask อัตโนมัติเมื่อจบ block

```bash
(
    umask 027
    touch mask-file.txt
    mkdir mask-dir
    ls -ld mask-file.txt mask-dir
)
umask
```

คาดว่าไฟล์ใหม่เป็น 640 และ directory 750 หากมี default ACL หรือไฟล์เดิม ให้บันทึกความต่างและปรึกษาผู้สอน

ใช้ chgrp กับ primary group ของตนเอง แล้วให้ผู้สอนอนุมัติสาธิต chown บนไฟล์ฝึกนี้เท่านั้น การตั้ง owner เป็นตัวเองในตัวอย่างเน้น syntax และการยืนยัน metadata

```bash
chgrp "$(id -gn)" notes.txt
ls -l notes.txt
```

หลังผู้สอนอนุมัติ ใช้ Ubuntu Bash

```bash
sudo chown "$(id -un):$(id -gn)" "$HOME/linux-training/M02/notes.txt"
ls -l "$HOME/linux-training/M02/notes.txt"
```

## 7. Independent exercises

ทำ [Access matrix และ directory challenge](exercises/lab.md) ส่งผลจริงของ operation ทั้งที่อนุญาตและปฏิเสธ ระบุ identity และ parent permissions

## 8. Troubleshooting scenarios

**อ่านไฟล์ได้แต่เปิด path ใน subdirectory ไม่ได้**

1. เก็บข้อความ error และ path ที่ใช้
2. ตรวจ permission ของ directory ทุกระดับร่วมกับ file mode
3. เทียบ directory x กับ file r แล้วคืนเฉพาะ bit ที่ขาดใน workspace

**symlink ใช้ไม่ได้หลังย้ายชื่อ**

1. ตรวจชนิดไฟล์จาก ls -l และอ่าน path ที่แสดงหลังลูกศร
2. ตรวจว่า target path เป็น relative ต่อที่อยู่ symlink หรือ absolute
3. เปรียบเทียบ inode ของ hard link กับต้นฉบับ แล้วกู้ target path ภายใน lab

## 9. Validation checklist

- [ ] อ่าน type/owner/group/mode และแปลง numeric กับ symbolic ได้
- [ ] อธิบาย link count และผลหลังชื่อเป้าหมายหาย
- [ ] แสดง allowed/denied จริงโดยไม่ใช้ root ข้ามข้อจำกัด
- [ ] อธิบาย umask ต่อไฟล์ใหม่และตรวจ mask หลัง subshell
- [ ] คืนสิทธิ์และชื่อไฟล์หลังทดสอบได้

## 10. Knowledge assessment

1. Directory x ต่างจาก file x อย่างไร
2. ทำไมไฟล์ read-only จึงอาจถูกลบชื่อได้
3. umask 027 เปลี่ยนไฟล์เก่าหรือไม่
4. chmod ผ่าน hard link กระทบชื่ออื่นของ inode เดียวกันหรือไม่
5. เมื่อ cat ไม่สำเร็จ จะพิสูจน์อย่างไรว่าปัญหาอยู่ที่ file หรือ parent directory

## 11. Evidence submission requirements

ส่ง [Lab report](../../templates/lab-report.md) ส่วนตัว พร้อม access matrix, identity, modes, predicted/actual results และ exit codes อธิบายเหตุผลเอง

**Cleanup/recovery** คืน notes.txt เป็น 600 และ owner/group ของผู้เรียน คืน directory ที่ตัด x เป็น 700 หากทำผ่าน shell เดิมไม่ได้ให้ใช้ absolute path จาก home หยุดขอผู้สอนเมื่อ owner ไม่ตรง เก็บข้อมูลเพื่อ review การลบด้วย rm -i ใช้เฉพาะ fixture ใน M02 หลังตรวจรับและตรวจชื่อทีละไฟล์
