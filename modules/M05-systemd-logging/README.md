# M05 Systemd and Logging

## 1. Learning objectives

อ่าน lifecycle ของ service แยก running จาก enabled ได้ ติดตั้ง synthetic unit ด้วยการอนุมัติของผู้สอน ค้น journal ตาม unit/เวลา สร้างอาการ fail ที่จำกัดขอบเขต แล้วพิสูจน์ recovery ด้วยทั้ง state และ log ใหม่

## 2. Prerequisites

ผ่าน [M04](../M04-package-process/README.md) ใช้ Ubuntu Server 24.04 LTS training VM ที่มี systemd และ console ผู้สอนอนุมัติการติดตั้ง unit/script ใหม่ใน paths ของ M05 ตรวจ [Lab safety](../../docs/lab-safety.md) และ recovery point ก่อนเริ่ม ทุก command block เป็น **Ubuntu Bash** ใช้บัญชีผู้เรียนและ sudo เฉพาะบรรทัดที่ระบุ

ไฟล์ fixture อยู่ใน directory exercises ของ module ในชุดหลักสูตรที่ผู้สอนแจก มี demo.service และ demo.sh ตรวจเนื้อหาก่อนคัดลอก

## 3. Estimated learning time

| วัน | กิจกรรม | เวลา |
|---|---|---|
| 12 | architecture/state 30 · guided install/lifecycle 75 · journal 25 · evidence 20 | 150 นาที |
| 13 | journal/time filtering 35 · controlled failure 50 · independent investigation 45 · evidence 20 | 150 นาที |
| 14 | recovery challenge 55 · verification 40 · knowledge review 30 · cleanup 25 | 150 นาที |

## 4. Theory

systemd เป็น service manager ของระบบ Unit มีหลายชนิด เช่น service, socket, timer และ target โดย target รวม dependencies ที่เกี่ยวข้อง Service unit ระบุโปรแกรม identity และเงื่อนไข lifecycle ของโปรแกรม

start เริ่มงานตอนนี้ stop หยุด restart หยุดแล้วเริ่มใหม่ ส่วน enable สร้างความเชื่อมโยงให้เริ่มตาม target ในอนาคต Enable เพียงอย่างเดียวยังไม่ start daemon-reload ให้ manager อ่าน unit definitions ใหม่ ส่วน reload ของ service ให้โปรแกรมอ่าน configuration ตามที่ unit รองรับ

journal รวมข้อความจาก systemd และ stdout/stderr ของ unit ตำแหน่งเก็บและ retention ขึ้นกับ configuration จึงไม่สมมติว่า logs ทุกครั้งจะอยู่ข้าม reboot systemctl status เป็นภาพสรุปและอาจแสดงไม่ครบ journalctl ใช้ระบุช่วงเวลาและ unit เพื่อหาหลักฐานก่อน restart

Fixture ใช้ dedicated synthetic account/group lt05svc ที่ผู้สอนสร้างแบบ system account ไม่มี home และใช้ nologin shell สำหรับ demo นี้ script อ่าน marker ที่ผู้สอนสร้างใน directory เฉพาะงาน ไม่รับ traffic และไม่แก้ข้อมูลระบบ ไม่มี Restart loop ให้ซ่อนอาการ fail

## 5. Command reference

| Syntax | หน้าที่/options/สิทธิ์ | ผลที่คาด |
|---|---|---|
| systemctl status UNIT --no-pager | สรุป state โดยไม่เปิด pager · read-only | active/inactive/failed และ log บางส่วน failed อาจ exit nonzero |
| systemctl is-active UNIT · systemctl is-enabled UNIT | ตรวจ running และ boot enable แยกกัน · read-only | active กับ enabled เป็นคนละคุณสมบัติ |
| sudo systemctl start/stop/restart UNIT | เปลี่ยน lifecycle · อนุมัติผู้สอน | state เปลี่ยนเฉพาะ synthetic unit |
| sudo systemctl enable/disable UNIT | จัด startup links · อนุมัติผู้สอน | enabled/disabled ใช้ is-enabled ตรวจ |
| sudo systemctl daemon-reload | อ่าน unit definitions ใหม่ · อนุมัติผู้สอน | คำสั่งสำเร็จแล้วต้องตรวจ unit เพิ่ม |
| systemd-analyze verify FILE | ตรวจ unit syntax/dependencies · read-only | exit 0 เมื่อไม่มี validation errors |
| sudo journalctl -u UNIT -n 20 --no-pager | -u เลือก unit -n จำกัดจำนวน · ผู้สอนอนุมัติสิทธิ์อ่าน | เห็นข้อความล่าสุด เฉพาะ unit ฝึก |
| sudo journalctl -u UNIT --since '10 minutes ago' | จำกัดเวลา · read-only | เปรียบเทียบเวลา incident กับ log |
| sudo systemctl reset-failed UNIT | เคลียร์ failed state/counters · อนุมัติผู้สอน | ไม่ได้แก้สาเหตุ และยังต้อง start/verify |

การสร้างบัญชีใช้ useradd --system สำหรับ system UID, --no-create-home ไม่สร้าง home, --user-group สร้างกลุ่มชื่อเดียวกัน และ --shell กำหนด nologin ผู้สอนอนุมัติและตรวจผลก่อนติดตั้ง unit

อ่าน man systemctl, journalctl และ systemd.service ของ guest เทียบกับ [systemd service documentation](https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html) โดยเอกสารเว็บอาจใหม่กว่า version ใน VM

## 6. Guided exercises

ก่อนรันให้เขียนผลที่คาดและตัวชี้วัดที่จะพิสูจน์ ตรวจ names กับผู้สอน หาก path ใดมีอยู่แล้วหรือ unit name ถูกใช้ให้หยุดเพื่อดูงานเดิม ห้าม overwrite

### วัน 12 · ติดตั้ง fixture ที่ตรวจแล้ว

```bash
getent passwd lt05svc
getent group lt05svc
systemctl status linux-training-M05.service --no-pager
ls -ld /usr/local/libexec/linux-training-M05 /var/lib/linux-training-M05 /etc/systemd/system/linux-training-M05.service
```

คาดว่า account/group, unit และ paths ฝึกยังไม่มี หากมีอยู่ก่อนให้หยุดตรวจ collision เมื่อผู้สอนยืนยันและอนุมัติจึงสร้างบัญชีเฉพาะ fixture นี้และคัดลอกไฟล์ ไม่แก้ unit ของงานอื่น

```bash
cd "$HOME/linux-system-admin-training/modules/M05-systemd-logging"
cat exercises/demo.sh exercises/demo.service
sudo useradd --system --no-create-home --user-group --shell /usr/sbin/nologin lt05svc
getent passwd lt05svc
getent group lt05svc
sudo install -d -m 0755 /usr/local/libexec/linux-training-M05 /var/lib/linux-training-M05
sudo install -m 0755 exercises/demo.sh /usr/local/libexec/linux-training-M05/demo.sh
systemd-analyze verify exercises/demo.service
```

ถ้า verify ไม่สำเร็จให้หยุดก่อนขั้นถัดไป ตรวจ ExecStart, identity และ syntax กับผู้สอน เมื่อผ่านแล้ว

```bash
sudo install -m 0644 exercises/demo.service /etc/systemd/system/linux-training-M05.service
sudo systemctl daemon-reload
sudo systemctl start linux-training-M05.service
systemctl status linux-training-M05.service --no-pager
sudo journalctl -u linux-training-M05.service -n 10 --no-pager
sudo systemctl enable linux-training-M05.service
systemctl is-enabled linux-training-M05.service
```

คาดว่า active/running และ journal มี synthetic start/heartbeat Enable ไม่ต้อง reboot เพื่อทดสอบในวันแรก ลอง stop แล้ว is-active จากนั้น start อีกครั้งเทียบ timestamps เปิด enabled flag กลับเป็น disabled เมื่อผู้สอนกำหนด

### วัน 13 · Controlled failure

**อาจหยุดบริการฝึก** ผู้สอนยืนยัน recovery point และว่า marker ยังไม่มี รันเฉพาะ service ของ M05

```bash
sudo touch /var/lib/linux-training-M05/fail-request
sudo systemctl restart linux-training-M05.service
systemctl status linux-training-M05.service --no-pager
sudo journalctl -u linux-training-M05.service --since '10 minutes ago' --no-pager
```

คาดว่า script จบด้วย code 42 และ journal มีข้อความ synthetic failure สำหรับ Type=simple คำสั่ง restart อาจสำเร็จก่อน script ล้มเหลว ให้รอครู่หนึ่งและตรวจ state กับ journal จึงจะยืนยันอาการได้ เก็บหลักฐานก่อนแก้

### วัน 14 · Recover และตรวจซ้ำ

อธิบายก่อนว่าเหตุใด reset-failed อย่างเดียวไม่แก้ปัญหา ผู้สอนยืนยัน marker เป้าหมาย **อาจทำลายข้อมูล** ลบเฉพาะ fail-request ของ fixture

```bash
sudo rm -i /var/lib/linux-training-M05/fail-request
sudo systemctl reset-failed linux-training-M05.service
sudo systemctl start linux-training-M05.service
systemctl is-active linux-training-M05.service
sudo journalctl -u linux-training-M05.service --since '5 minutes ago' --no-pager
```

คาดว่า active และมี start กับ heartbeat ใหม่หลังแก้ รออย่างน้อย 15 วินาทีแล้วตรวจอีกครั้ง อาการ failed เก่าอาจยังอยู่ใน journal ให้แยกด้วยเวลา

## 7. Independent exercises

ทำ [Service incident](exercises/lab.md) เลือก filters และคำสั่งตรวจเอง แสดงเหตุผลและยืนยันผลหลัง recovery ตามมุมของ service

## 8. Troubleshooting scenarios

**Unit file เปลี่ยนแต่ behavior เดิม**

1. เปรียบเทียบไฟล์ที่แก้กับ unit name ที่เริ่ม
2. ตรวจ manager อ่าน definition ล่าสุดแล้วหรือยัง และดู systemctl cat เฉพาะ unit ฝึก
3. ตรวจ syntax แล้ว daemon-reload ก่อนเลือก lifecycle action โดยเก็บ journal ก่อนเปลี่ยน

**เริ่มแล้วล้มเหลวทันที**

1. อ่าน exit status และ timestamp จาก status
2. ค้น journal ในช่วงเดียวกัน แยก missing executable, identity และ synthetic marker
3. ตรวจ ExecStart และ marker permissions ด้วย read-only commands ก่อนแก้ root cause เฉพาะ fixture

## 9. Validation checklist

- [ ] แยก enabled จาก active และอธิบาย daemon-reload
- [ ] ตรวจ unit ก่อนติดตั้งและได้รับอนุมัติแล้ว
- [ ] ใช้ journal อธิบายสาเหตุพร้อมเวลา
- [ ] เก็บหลักฐาน failure ก่อน recovery
- [ ] ตรวจ active และ heartbeat ใหม่หลัง recovery มากกว่าหนึ่งครั้ง

## 10. Knowledge assessment

1. enable แล้ว service ยัง inactive ได้อย่างไร
2. restart สำเร็จแล้ว Type=simple process ยังล้มเหลวภายหลังได้หรือไม่
3. reset-failed ลบสาเหตุใน application หรือไม่
4. จะพิสูจน์ว่า log ที่อ่านเป็นรอบ recovery ล่าสุดอย่างไร
5. เหตุใดควรอ่าน installed man page เทียบ version ก่อนใช้ option จากเว็บ

## 11. Evidence submission requirements

ส่ง [Incident report](../../templates/incident-report.md) ส่วนตัวพร้อม predicted/actual state, timestamps, exit code และ journal เฉพาะ synthetic unit ตัด host identifiers ออก ห้ามส่ง journal ทั้งระบบ

**Cleanup · อาจทำลายข้อมูล** ผู้สอนตรวจ unit/path ว่าเป็น fixture ของรอบนี้ก่อน disable --now linux-training-M05.service แล้วลบเฉพาะ unit file, script และ marker ที่เหลือด้วย rm -i ใช้ rmdir กับสอง directory ฝึกเมื่อว่าง จากนั้น daemon-reload และ reset-failed เฉพาะ unit นี้ หลังหยุด unit และลบไฟล์ที่ใช้ account นี้แล้ว ผู้สอนตรวจ UID และยืนยันว่าไม่มีงานอื่นใช้ lt05svc ก่อน userdel lt05svc และ groupdel lt05svc หาก group ถูกลบพร้อม user แล้ว getent จะไม่พบกลุ่ม คาดว่า status เป็น not-found หลัง cleanup บางคำสั่งอาจ nonzero เพราะ unit ถูกถอดแล้ว บันทึกตามจริง หากทำผิดให้ผู้สอนกู้เฉพาะ fixture จากชุดต้นฉบับและตรวจ syntax ใหม่
