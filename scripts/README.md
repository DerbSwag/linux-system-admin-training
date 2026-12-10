# Lab Preflight

จาก directory หลักสูตรใน Ubuntu training VM ให้รันด้วยบัญชีผู้ใช้ทั่วไป

```bash
bash scripts/lab-preflight.sh
printf 'exit=%s\n' "$?"
```

รองรับ Ubuntu 24.04 LTS guest VM ที่ใช้ systemd สำหรับหลักสูตรนี้ รันจาก guest console หรือ SSH Windows, macOS, WSL, container และ Linux distribution/version อื่นอยู่นอกขอบเขต สคริปต์ตรวจข้อมูล OS ใน guest ส่วนการยืนยัน VM และ hypervisor ใช้ข้อมูลจากผู้สอน

| สถานะ | ความหมาย |
|---|---|
| PASS | รายการที่ตรวจได้ตรงกับเงื่อนไข |
| WARN | พบเงื่อนไขที่ควรทบทวน เช่น RAM ว่างต่ำกว่า 256 MiB, root free space ต่ำกว่า 2 GB หรือไม่มี non-loopback interface ที่ตั้งเป็น up |
| FAIL | ตรวจพบว่าไม่ผ่านเงื่อนไขหรือเครื่องมือที่ต้องใช้ขาดหาย |
| NOT_VERIFIED | อ่านหลักฐานไม่พอ หรือต้องตรวจแยกจาก guest |

| Exit code | ความหมาย |
|---|---|
| 0 | การตรวจใน guest ที่สคริปต์ทำได้ครบและไม่มี FAIL อาจพบ WARN |
| 1 | พบ FAIL ในรายการตรวจของ guest |
| 2 | Platform, distribution, version หรือ guest environment อยู่นอกขอบเขต |
| 3 | อย่างน้อยหนึ่งรายการตรวจใน guest สรุปไม่ได้ และไม่มี FAIL ที่มีลำดับสำคัญกว่า |

ใช้ 2 logical CPUs, guest RAM ขั้นต่ำ 1800 MiB เผื่อส่วนที่ guest ใช้ไม่ได้จากการจัดสรร 2 GB และ 25 GB สำหรับ guest ที่เห็น disk เดียว กรณีหลายดิสก์ให้ตรวจดิสก์ของ VM ใน Proxmox โดยตรง Root filesystem capacity และ free space เป็นคนละค่ากับ virtual disk

สคริปต์ใช้คำสั่งอ่านอย่างเดียวและรายงานจำนวน interface โดยไม่แสดงชื่อ, IP, MAC หรือ routing table การพบ service หรือ socket active ต้องทดสอบ SSH จาก Windows เพิ่ม การจัดสรร Proxmox, snapshot recovery, network isolation, controlled egress และ SSH จาก Windows แสดง NOT_VERIFIED เสมอ ใช้ [Lab setup](../docs/lab-setup.md) ตรวจรายการเหล่านี้โดยตรง

หากผลผิดจากที่คาด ให้เปิด man page เช่น `man 8 lsblk`, `man 1 df` หรือ `man systemctl` ตรวจด้วยคำสั่งอ่านอย่างเดียวตาม [Command reference](../docs/linux-command-reference.md) แล้วคุยกับผู้สอนก่อนแก้ระบบ

สคริปต์อยู่ภายใต้ [MIT](../LICENSE-CODE) เอกสารนี้อยู่ภายใต้ [CC BY 4.0](../LICENSE)

## Remediation Implemented · LINUX-TRAINING-001C

- F01 เพิ่มวิธีรับไฟล์แบบ offline และ future clone แยก Windows PowerShell จาก Ubuntu Bash พร้อม fingerprint และ instructor snapshot checkpoints ใน Lab setup
- F02 ตรวจ command/parser exit status และ numeric counts ก่อนสรุป interface หากล้มเหลวรายงาน NOT_VERIFIED
- F03 ตรวจ exit status ของ free ก่อน parse RAM output
- F04 คู่มือใช้ Nano และ vi/Vim ให้ตรงกับ preflight
- F05 ใช้ .gitattributes รักษา LF สำหรับ text และ shell scripts
- F06 เอกสารอธิบายใช้ CC BY 4.0 ส่วน scripts, code examples และ configuration examples ใช้ MIT
- F07 ตัวอย่าง Bash printf ใช้ newline escape หนึ่ง backslash
- F08 Exit 0 ครอบคลุม guest checks ส่วน hypervisor, recovery, network isolation, egress และ SSH จาก Windows ต้องยืนยันแยก
- F09 ตรวจ Git author จาก local configuration ก่อน commit โดย metadata จะอยู่ใน public history

### Windows PowerShell syntax check

รันจาก Windows เพื่อ parse Bash script ด้วย Git Bash ที่ติดตั้งแล้ว การรัน preflight จริงใช้ Ubuntu Bash ใน VM

~~~powershell
Set-Location 'C:\Users\USER\Projects\linux-system-admin-training'
$GitBash = 'C:\Program Files\Git\bin\bash.exe'
if (-not (Test-Path -LiteralPath $GitBash -PathType Leaf)) { throw 'Git Bash is unavailable' }
& $GitBash --noprofile --norc -n scripts/lab-preflight.sh
if ($LASTEXITCODE -ne 0) { throw 'Bash syntax check failed' }
Write-Host 'Bash syntax check passed'
~~~
