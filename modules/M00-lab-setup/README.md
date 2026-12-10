# M00 Lab Setup and Virtual Machines

## 1. Learning objectives

- อธิบายหน้าที่ของ Windows workstation, hypervisor, VM console, Ubuntu guest และ SSH
- ตรวจสเปกและผล preflight จาก VM จริง เชื่อมต่อหลังยืนยันตัวตนของ SSH host
- แสดงผลการกู้ snapshot ด้วยข้อมูลสังเคราะห์และบันทึกสิ่งที่ยังยืนยันไม่ได้

## 2. Prerequisites

VM หรือ slot ที่ผู้สอนจัดบน training Proxmox VE, สิทธิ์ console และ snapshot/restore ที่ได้รับมอบหมาย, Ubuntu Server 24.04 LTS ISO, Windows OpenSSH, VS Code และช่องทางส่งงานส่วนตัว อ่าน [Lab safety](../../docs/lab-safety.md) และทำ [Pre-test](../../assessments/pre-test.md)

## 3. Estimated learning time

วัน 1 ประมาณ 2–3 ชั่วโมงสำหรับ safety, VM installation และ preflight วัน 2 ประมาณ 2–3 ชั่วโมงสำหรับ SSH, editor, snapshot rehearsal และส่งหลักฐาน

## 4. Theory

Hypervisor จัดสรร CPU, RAM, disk และ NIC ให้ guest OS ดิสก์เสมือนมีขนาดต่างจาก filesystem ภายใน VM ได้ VM console ใช้เข้าถึง guest เมื่อ network หรือ SSH มีปัญหา SSH host key ใช้ยืนยันตัวตนเครื่องปลายทาง Snapshot เก็บสถานะ VM ณ เวลาหนึ่ง การย้อน snapshot นำสถานะเก่ากลับมาและอาจทิ้งการเปลี่ยนแปลงที่เกิดหลังจากนั้น

## 5. Command reference

| คำสั่ง | วิธีอ่านและผลที่คาด |
|---|---|
| `man 1 ssh` | เปิดคู่มือ SSH section 1 และอธิบายรูปแบบ destination จาก SYNOPSIS |
| `df -h /` | ดู filesystem ของ root ในหน่วยอ่านง่าย แล้วระบุ Size และ Avail |
| `bash scripts/lab-preflight.sh` | รันด้วย Bash จาก root ของไฟล์หลักสูตร อ่านสถานะรายรายการและดู exit status ด้วย `printf '%s\n' "$?"` ทันที |
| `ssh LAB_USER@LAB_HOST` | เลือกบัญชีและ host ของ VM ฝึกจาก Windows แล้วเทียบ fingerprint ก่อนตอบรับ |
| `nano notes.txt` | เปิดไฟล์ฝึก ใช้ Ctrl+O และ Enter เพื่อบันทึก แล้วใช้ Ctrl+X ออก |

อ่าน options เพิ่มเติมและฝึก Vim navigation จาก [Command reference](../../docs/linux-command-reference.md)

## 6. Guided exercises

ทำ [Lab setup](../../docs/lab-setup.md) ตาม terminal ที่ระบุ ตั้งแต่รับไฟล์ เข้า project root ตรวจ fingerprint และ checkpoint ของผู้สอนก่อน snapshot/restore

1. **วัน 1** ทำตาม [Lab setup](../../docs/lab-setup.md) จาก console คาดผล preflight ก่อนรัน ตรวจ OS และอธิบายความต่างระหว่าง virtual disk กับ root filesystem จดผลที่ต้องให้ผู้สอนตรวจ
2. **วัน 2** ยืนยัน SSH host fingerprint จากแหล่งที่เชื่อถือได้ เชื่อมจาก Windows เปิด workspace ฝึกด้วย VS Code และใช้ Nano หรือ vi/Vim ตามเครื่องมือที่มี สร้างไฟล์ข้อความสังเคราะห์ใน home directory ตั้งชื่อไฟล์เอง
3. ให้ผู้สอนยืนยัน snapshot ที่จะใช้ เก็บ baseline ซึ่งมีไฟล์ทดสอบ แล้วเพิ่ม marker ใหม่ **อาจทำลายข้อมูล** การ rollback ทิ้งการเปลี่ยนแปลงหลัง snapshot ให้ตรวจ VM, snapshot และยืนยันว่า marker กับข้อมูลอื่นที่เปลี่ยนเป็นข้อมูลสังเคราะห์ที่ยอมให้สูญเสียได้ก่อนทำใน lab ตรวจจาก console ว่าไฟล์ baseline ยังอยู่และ marker หาย แล้วเชื่อม SSH ซ้ำ

## 7. Independent exercises

ให้อธิบายว่า VM ของตนตรงกับสเปกตั้งต้นข้อใดด้วยคำสั่งที่เลือกเองอย่างน้อยสองคำสั่ง จากนั้นทำซ้ำการตรวจ SSH และอ่านไฟล์สังเคราะห์อีกชื่อหนึ่ง เขียนผลที่คาดก่อนทดสอบ ระบุสิ่งที่พิสูจน์ได้จาก guest กับสิ่งที่ต้องขอหลักฐานจากผู้สอน

## 8. Troubleshooting scenarios

**โจทย์ A · Windows SSH ใช้ไม่ได้ แต่ console ยังเข้าได้**

1. เทียบอาการ timeout กับ authentication error
2. ตรวจว่าปัญหาเกี่ยวกับปลายทาง การเชื่อมต่อ หรือบัญชี
3. ใช้สถานะ service/socket และข้อความจาก SSH client เลือกการตรวจถัดไป

**โจทย์ B · Preflight รายงานพื้นที่ต่างจากค่าที่เห็นใน Proxmox**

1. ดูว่าแต่ละตัวเลขกล่าวถึง disk หรือ filesystem
2. ตรวจ root mount และขนาด virtual disk แยกกัน
3. ใช้คู่มือเลือกคอลัมน์ที่แยก capacity จาก available space

## 9. Validation checklist

- [ ] ตรวจเป้าหมายและขอบเขต network กับผู้สอนแล้ว
- [ ] console และ SSH ใช้ได้ พร้อมบันทึกการยืนยัน host identity
- [ ] อ่านสถานะ preflight ได้และบันทึกรายการที่ต้องตรวจเพิ่ม
- [ ] ตรวจไฟล์ baseline และ marker หลัง rollback แล้ว
- [ ] หลักฐานใช้ข้อมูลสังเคราะห์และพร้อมส่งแบบส่วนตัว

## 10. Knowledge assessment

1. หาก SSH เชื่อมไม่ได้ จะใช้ console แยกปัญหาอย่างไร และควรเก็บหลักฐานใดก่อนแก้ค่า
2. เหตุใดพื้นที่ root filesystem จึงอาจต่างจาก virtual disk และจะเลือกคำสั่งไหนตรวจแต่ละค่า
3. หาก preflight เห็น interface พร้อมใช้งาน ต้องขอหลักฐานอะไรเพิ่มเพื่อยืนยัน network isolation
4. อธิบายสิ่งที่จะเกิดกับไฟล์ที่สร้างหลัง snapshot และแสดงขั้นตอนตรวจหลัง rollback

## 11. Evidence submission requirements

ส่ง [Lab report](../../templates/lab-report.md) พร้อมคำสั่งที่ใช้ ผลคาดการณ์ ผลจริง exit status และคำอธิบายด้วยภาษาตนเอง แนบหลักฐานก่อนและหลัง rollback เฉพาะบรรทัดจำเป็น ระบุสถานะที่ยังยืนยันไม่ได้และใช้ช่องทางส่วนตัวตาม [Assessment guide](../../assessments/README.md)
