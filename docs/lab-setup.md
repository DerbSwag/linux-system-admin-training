# Lab Setup

## เตรียมการกับผู้สอน

ใช้ Ubuntu Server 24.04 LTS บน Proxmox VE หนึ่ง VM ต่อคน สเปกตั้งต้น 2 vCPU, RAM 2 GB, disk 25 GB รอ runtime validation ผู้สอนยืนยัน VMID, training network, controlled egress, พื้นที่ snapshot และ console access ก่อนเริ่ม

ผู้สอนเตรียม ISO จากแหล่งทางการและตรวจ checksum เตรียม Windows OpenSSH, VS Code และ Remote - SSH extension รวมถึง package ที่ใช้ใน lab ตามนโยบายเครือข่าย

## รู้จัก terminal

- **Windows PowerShell 5.1** ใช้ใน Windows สำหรับรับไฟล์และเริ่ม SSH prompt มักขึ้น PS ตามด้วย path
- **Ubuntu Bash** ใช้ใน VM console หรือหลัง SSH เข้า Ubuntu สำเร็จ prompt มักมี user@host และเครื่องหมาย $ ให้ตรวจด้วย whoami และ pwd
- ปุ่มและเมนู **Proxmox VE** ให้ผู้สอนดำเนินการเฉพาะ VM ที่มอบหมาย

พิมพ์เฉพาะคำสั่งใน block โดยไม่พิมพ์ prompt หรือชื่อ shell นำหน้า อ่านแต่ละคำสั่งและคาดผลก่อนรัน

## เตรียม Ubuntu VM

1. ผู้สอนยืนยัน VM เป้าหมายและ boot ISO เปิด console
2. ใน installer เลือก Ubuntu Server 24.04 LTS สร้างบัญชี training แบบ non-root เลือก OpenSSH server และ training network ที่กำหนด ขั้นตอนยืนยันเขียนลงดิสก์ **อาจทำลายข้อมูล** ผู้สอนต้องตรวจว่าเป็นดิสก์ว่างของ VM นี้
3. หลัง reboot ใน Ubuntu console ใช้คำสั่งต่อไปนี้ คาดว่า ID เป็น ubuntu และ VERSION_ID เป็น 24.04 ส่วน whoami เป็นบัญชี training

```bash
cat /etc/os-release
whoami
pwd
```

## รับไฟล์หลักสูตร

เลือกวิธีเดียวตามที่ผู้สอนอนุมัติ ระหว่าง repository ยังว่างให้ใช้ชุด offline ที่ผู้สอนเตรียม ชุดไฟล์ต้องมี README.md และ scripts/lab-preflight.sh

### ชุด offline ที่ได้รับอนุมัติ

ผู้สอนแจก directory ชื่อ linux-system-admin-training ผ่าน USB หรือ private channel ที่อนุมัติ โดยตัด .git, หลักฐานผู้เรียน และ local environment files ออก เก็บไว้ใน Windows directory ใหม่ ตรวจชื่อไฟล์กับ inventory หรือ checksum ที่ผู้สอนให้ หากเป็น ZIP ให้แตกไป directory ใหม่ก่อน

### Git clone หลังเผยแพร่

ใช้เฉพาะเมื่อผู้สอนยืนยันว่า repository มี initial commit และ Windows มี Git อยู่แล้ว เปิด **Windows PowerShell** เลือก parent directory ที่ต้องการและยังไม่มี directory ชื่อ linux-system-admin-training

```powershell
$ErrorActionPreference = 'Stop'
$TrainingParent = Read-Host 'Enter an existing parent directory for training files'
Set-Location -LiteralPath $TrainingParent
if (Test-Path -LiteralPath 'linux-system-admin-training') { throw 'Destination already exists' }
git clone https://github.com/DerbSwag/linux-system-admin-training.git
if ($LASTEXITCODE -ne 0) { throw 'Clone failed' }
Set-Location -LiteralPath 'linux-system-admin-training'
Get-Item -LiteralPath 'README.md','scripts/lab-preflight.sh'
```

คาดว่า clone จบและแสดงสองไฟล์ หากขึ้น empty repository ให้ใช้ offline distribution จากผู้สอน

## ตรวจ SSH fingerprint และส่งไฟล์ไป VM

1. ผู้สอนยืนยัน VM identity ใน console แล้วแสดง public host key fingerprint ด้วย **Ubuntu Bash** คำสั่งนี้อ่าน public key และควรแสดง SHA256 fingerprint

```bash
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

หากไฟล์นี้ไม่มี ให้ผู้สอนเลือก public host key ที่ SSH server ใช้จริงจาก console คีย์ชนิดที่แสดงตอน connect ต้องตรงกับชนิดที่นำมาเทียบ

2. เปิด **Windows PowerShell** ให้ผู้สอนระบุ training hostname และบัญชีจริงใน private channel ก่อนพิมพ์ค่าที่ prompt แล้วเทียบ fingerprint ที่ SSH แสดงกับ console ก่อนยอมรับ

```powershell
$TrainingHost = Read-Host 'Enter the assigned training host'
$TrainingUser = Read-Host 'Enter the assigned training user'
if ([string]::IsNullOrWhiteSpace($TrainingHost) -or [string]::IsNullOrWhiteSpace($TrainingUser)) { throw 'Host and user are required' }
$TrainingDestination = $TrainingUser + '@' + $TrainingHost
ssh $TrainingDestination
if ($LASTEXITCODE -ne 0) { throw 'SSH session failed; inspect the message with the instructor' }
```

เมื่อเข้า Ubuntu ใช้ whoami และ pwd ตรวจบัญชี จากนั้นพิมพ์ exit กลับ PowerShell หาก fingerprint เปลี่ยนหรือไม่ตรง ให้หยุดและตรวจ console กับผู้สอน

3. ส่ง directory หลักสูตรด้วย **Windows PowerShell** ก่อนส่ง ผู้สอนยืนยันว่าปลายทางใน home ของ VM ยังไม่มี directory ชื่อนี้และชุดไฟล์ผ่านตรวจแล้ว

```powershell
$ErrorActionPreference = 'Stop'
$TrainingSource = Read-Host 'Enter the full path to the approved linux-system-admin-training directory'
$TrainingSource = (Resolve-Path -LiteralPath $TrainingSource).Path
if ((Split-Path -Leaf $TrainingSource) -ne 'linux-system-admin-training') { throw 'Unexpected directory name' }
if (-not (Test-Path -LiteralPath (Join-Path $TrainingSource 'scripts/lab-preflight.sh'))) { throw 'Training files are missing' }
$TrainingHost = Read-Host 'Enter the assigned training host'
$TrainingUser = Read-Host 'Enter the assigned training user'
if ([string]::IsNullOrWhiteSpace($TrainingHost) -or [string]::IsNullOrWhiteSpace($TrainingUser)) { throw 'Host and user are required' }
scp -r $TrainingSource ($TrainingUser + '@' + $TrainingHost + ':~/')
if ($LASTEXITCODE -ne 0) { throw 'Transfer failed' }
```

## เข้า repository root และรัน preflight

หลังเข้า Ubuntu console หรือ SSH ใช้ **Ubuntu Bash** directory ที่ได้ต้องเป็น home ของบัญชี training ตามด้วย linux-system-admin-training

```bash
cd "$HOME/linux-system-admin-training" &&
pwd &&
ls README.md scripts/lab-preflight.sh &&
bash scripts/lab-preflight.sh
preflight_rc=$?
printf 'exit=%s\n' "$preflight_rc"
```

อ่านผลและ [ความหมาย exit code](../scripts/README.md) กับผู้สอน หากไม่มี directory ให้ตรวจตำแหน่งที่ส่งไฟล์ หาก syntax error หรือเห็นตัวอักษร CR ให้ขอชุด UTF-8/LF ใหม่จากผู้สอน Exit 0 ยังต้องตรวจ network isolation, egress และ SSH จาก Windows แยก

## VS Code และ editors

ใน Windows VS Code เลือก Remote-SSH: Connect to Host แล้วเลือก VM ที่ตรวจแล้ว เปิด home directory ของผู้เรียน ตรวจชื่อ remote host ที่ status bar หาก server download ถูก policy ปฏิเสธ ให้ผู้สอนจัดวิธีรับ server ที่อนุมัติ

ใช้ Nano และอย่างน้อยหนึ่งคำสั่งจาก vi หรือ Vim ตาม [Command reference](linux-command-reference.md) รัน editor ใน Ubuntu บนไฟล์ฝึกเท่านั้น หากคำสั่ง vim ไม่มีแต่ vi มี ให้ใช้ vi ตามคู่มือ

## Instructor-managed snapshot checkpoints

ผู้สอนดำเนินการ Proxmox ส่วนผู้เรียนเก็บหลักฐานและทำนายผล

1. **Checkpoint A** ตรวจ VMID, console, resources และผล preflight ก่อนเริ่ม recovery rehearsal ใน Ubuntu Bash สร้าง directory ใหม่และไฟล์ baseline คำสั่งจะหยุดหาก directory มีอยู่แล้ว

```bash
mkdir "$HOME/m00-snapshot-demo" &&
printf 'baseline\n' > "$HOME/m00-snapshot-demo/baseline.txt" &&
cat "$HOME/m00-snapshot-demo/baseline.txt"
```

2. **Checkpoint B** ผู้สอนตรวจ VM ที่เลือกใน Proxmox เปิด Snapshots และสร้าง snapshot สำหรับ M00 รอ task สำเร็จ บันทึกชื่อ snapshot แบบส่วนตัว จากนั้นผู้เรียนเพิ่ม marker ใน Ubuntu Bash

```bash
test -f "$HOME/m00-snapshot-demo/baseline.txt" &&
printf 'after snapshot\n' > "$HOME/m00-snapshot-demo/marker.txt" &&
ls "$HOME/m00-snapshot-demo"
```

3. **Checkpoint C · อาจทำลายข้อมูล** ผู้สอนตรวจ VMID และ snapshot อีกครั้ง ยืนยันว่าการเปลี่ยนแปลงหลัง snapshot สูญเสียได้ เก็บงานจำเป็นไว้นอก VM ปิด remote sessions และดำเนิน rollback ตามขั้นตอน Proxmox ที่ใช้ รอ task สำเร็จและเปิด console
4. **Checkpoint D** ผู้เรียนใช้ Ubuntu console ตรวจว่า baseline ยังอยู่ marker หาย แล้วเชื่อม Windows SSH ใหม่ ยืนยัน host fingerprint หากมีการถามซ้ำ

```bash
cat "$HOME/m00-snapshot-demo/baseline.txt"
if test -e "$HOME/m00-snapshot-demo/marker.txt"; then
    printf 'Recovery needs investigation: marker still exists\n'
else
    printf 'Expected recovery state: marker is absent\n'
fi
```

ผู้สอนตรวจผลพร้อมผู้เรียนก่อนปิดงาน เก็บไฟล์ฝึกและ snapshot ตามนโยบาย lab หาก task ล้มเหลวให้หยุดใช้ console ตรวจสาเหตุและกู้จาก recovery point ที่ผู้สอนอนุมัติ

[Proxmox VE Administration Guide](https://pve.proxmox.com/pve-docs/pve-admin-guide.pdf) · [Ubuntu Server documentation](https://documentation.ubuntu.com/server/) · [VS Code Remote SSH](https://code.visualstudio.com/docs/remote/ssh)
