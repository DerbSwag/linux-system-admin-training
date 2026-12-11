# M07 SSH and Basic Security

## 1. Learning objectives

ยืนยัน SSH server identity ก่อนเชื่อม ใช้ key authentication จาก Windows โดยรักษา private key ไว้ใน workstation ตรวจ sshd configuration ก่อน apply อธิบาย least privilege และ UFW rules แล้วกู้การเข้าถึงผ่าน console โดยไม่ปิดการป้องกันแบบเหมารวม

## 2. Prerequisites

ผ่าน [M06](../M06-networking/README.md) ใช้ Ubuntu training VM กับ Windows OpenSSH มีบัญชี training non-root และสิทธิ์ sudo ตามที่ผู้สอนจัดไว้ ผู้สอนอนุมัติ system changes พร้อม console ที่ใช้ได้จริง, snapshot/recovery checkpoint, backup SSH/UFW configuration และ management path ที่ยืนยันแล้ว อ่าน [Safety](../../docs/lab-safety.md)

แต่ละ block ระบุ **Windows PowerShell** หรือ **Ubuntu Bash** อ่าน label ก่อนรัน ห้ามส่ง private key, password, actual addresses หรือ raw authorized_keys ในรายงาน

## 3. Estimated learning time

วัน 18 ใช้ 150 นาที SSH trust 25 · fingerprint/key lab 65 · configuration validation 40 · evidence 20 วัน 19 ใช้ 150 นาที UFW/least privilege 30 · supervised access/recovery 55 · independent diagnosis 45 · review/cleanup 20

## 4. Theory

SSH client ติดต่อ server ผ่าน TCP แล้วใช้ host key ยืนยัน server ผู้ใช้ยืนยันตัวตนด้วยวิธีที่ server อนุญาต Public-key authentication ใช้ public key ฝั่ง server กับ private key ฝั่ง client Private key ที่มี passphrase ช่วยป้องกันการใช้ไฟล์คีย์ที่รั่ว แต่ยังต้องปกป้องไฟล์จริง

Host fingerprint กับ user key fingerprint เป็นคนละสิ่ง Host key ยืนยันเครื่อง ส่วน public user key ระบุคีย์ที่บัญชีอนุญาต authorized_keys เป็นรายการ public keys ของบัญชีนั้น Permissions ที่ไม่เหมาะสมอาจทำให้ sshd ปฏิเสธ key เมื่อใช้ StrictModes

sshd -t ตรวจ syntax/host-key sanity ส่วน -T แสดง effective configuration ถ้ามี Match rules ต้องใช้ connection context ที่ตรงด้วย -C ตาม man page ไฟล์ที่ผ่าน syntax ยังอาจล็อกผู้ใช้เพราะ policy ไม่ตรง OpenSSH อ่านค่าบางตัวแบบ first obtained value จึงต้องตรวจ effective config และ included files

UFW เป็นเครื่องมือจัดการ host firewall Rules มีลำดับ, source, destination, protocol และ port การอนุญาต service profile ไม่ยืนยันว่า profile ตรง listener จริง ต้องตรวจด้วย ss และ configuration สถานะ active ไม่ยืนยัน isolation ของ Proxmox หรือ routing

## 5. Command reference

| Syntax | หน้าที่/options/สิทธิ์ | ผลที่คาด |
|---|---|---|
| ssh-keygen -lf PUBLIC_KEY | -l fingerprint -f ไฟล์ public · non-root | SHA256 fingerprint โดยไม่อ่าน private key |
| ssh-keygen -t ed25519 -f PATH | สร้าง user keypair · Windows user | private/public files ใน workstation และ passphrase prompt |
| ssh -i KEY USER@HOST | เลือก private key · Windows user | เชื่อมตาม server trust และบัญชีที่อนุญาต |
| chmod 700 ~/.ssh · chmod 600 ~/.ssh/authorized_keys | จำกัด directory/file · owner | owner เข้าถึงได้และคนอื่นถูกตัด |
| sudo /usr/sbin/sshd -t -f FILE | validate config file · ผู้สอนอนุมัติ | exit 0 เมื่อผ่าน ใช้ FILE sandbox แยกจาก production config |
| sudo /usr/sbin/sshd -T | effective server config · read-only ที่อนุมัติ | ดูค่าที่มีผลจริงและพิจารณา Match rules |
| sudo ufw status verbose · sudo ufw status numbered | อ่าน policy/rule numbers · ผู้สอนอนุมัติ | active/inactive, defaults และ rules |
| sudo ufw app info OpenSSH | อ่าน profile · ผู้สอนอนุมัติ | เทียบ port/profile กับ SSH listener จริง |
| sudo ufw --dry-run allow from SOURCE to any port PORT proto tcp | จำลอง syntax ของ source-scoped rule · ผู้สอนอนุมัติ | proposed commands ไม่ยืนยัน connectivity |
| sudo ufw enable | เปิด firewall · ต้อง approval และ allow rule ที่ตรวจแล้ว | ทดสอบ session ใหม่ทันทีผ่าน approved path |

SOURCE/PORT ในตารางคือ syntax เท่านั้น supervised lab ให้ผู้สอนระบุค่าจริงเป็น private input อ่าน man ssh, ssh-keygen, sshd, sshd_config และ ufw [Ubuntu OpenSSH](https://documentation.ubuntu.com/server/how-to/security/openssh-server/) · [Ubuntu firewall](https://ubuntu.com/server/docs/how-to/security/firewalls/)

## 6. Guided exercises

### วัน 18 · Fingerprint ก่อนสร้าง user key

ใน **Ubuntu Bash ผ่าน VM console** ที่ผู้สอนยืนยัน identity แล้ว

```bash
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

นำ fingerprint ไปเทียบกับ client ตอนเชื่อม โดยให้ key type ตรงกัน ถ้าหายหรือไม่ตรงหยุดตรวจ host key ที่ server ใช้จริงกับผู้สอน ห้ามลบ known_hosts เพื่อข้ามคำเตือนโดยไม่ยืนยันการเปลี่ยนเครื่อง

### Windows PowerShell · สร้างและส่งเฉพาะ public key

บันทึก key ใหม่เฉพาะ lab ห้าม overwrite key เดิม ใช้ passphrase ที่ไม่บันทึกลงคำสั่งหรือหลักฐาน หลังสร้างตรวจ public fingerprint

```powershell
$ErrorActionPreference = 'Stop'
$TrainingKey = Join-Path $env:USERPROFILE '.ssh/linux-training-m07'
$TrainingKeyDirectory = Split-Path -Parent $TrainingKey
if (-not (Test-Path -LiteralPath $TrainingKeyDirectory)) {
    New-Item -ItemType Directory -Path $TrainingKeyDirectory | Out-Null
}
if ((Test-Path -LiteralPath $TrainingKey) -or (Test-Path -LiteralPath ($TrainingKey + '.pub'))) {
    throw 'Training key already exists; inspect with instructor'
}
ssh-keygen -t ed25519 -f $TrainingKey
if ($LASTEXITCODE -ne 0) { throw 'Key generation failed' }
ssh-keygen -lf ($TrainingKey + '.pub')
if ($LASTEXITCODE -ne 0) { throw 'Public key inspection failed' }
```

ผู้สอนตรวจว่า VM home ยังไม่มี training-m07.pub ก่อนส่ง ใช้ password login เดิมที่อนุมัติและตรวจ host fingerprint ตาม checkpoint

```powershell
$TrainingKey = Join-Path $env:USERPROFILE '.ssh/linux-training-m07'
$TrainingHost = Read-Host 'Assigned training host'
$TrainingUser = Read-Host 'Assigned training user'
if ([string]::IsNullOrWhiteSpace($TrainingHost) -or [string]::IsNullOrWhiteSpace($TrainingUser)) { throw 'Host and user required' }
if (-not (Test-Path -LiteralPath ($TrainingKey + '.pub'))) { throw 'Public key missing' }
scp ($TrainingKey + '.pub') ($TrainingUser + '@' + $TrainingHost + ':training-m07.pub')
if ($LASTEXITCODE -ne 0) { throw 'Public key transfer failed' }
```

### Ubuntu Bash · อนุญาต key ในบัญชี training

ผู้สอนอนุมัติการเปลี่ยน authorized_keys และเก็บ backup เดิมแบบส่วนตัวก่อนเริ่ม ตรวจไฟล์ public ที่ได้รับว่ามี key เดียวและ fingerprint ตรง workstation จากนั้นเพิ่มแบบรักษารายการเดิม

```bash
ssh-keygen -lf "$HOME/training-m07.pub"
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
touch "$HOME/.ssh/authorized_keys"
chmod 600 "$HOME/.ssh/authorized_keys"
grep -qxF -f "$HOME/training-m07.pub" "$HOME/.ssh/authorized_keys"
key_lookup_rc=$?
case "$key_lookup_rc" in
    0) printf 'Public key already authorized\n' ;;
    1) cat "$HOME/training-m07.pub" >> "$HOME/.ssh/authorized_keys" ;;
    *) printf 'Key lookup failed; stop without appending\n' ;;
esac
```

คาดว่า permissions ตรงและมี key ที่อนุมัติแล้ว อย่าแสดง authorized_keys ทั้งไฟล์ในหลักฐาน จาก **Windows PowerShell** เปิด session ใหม่โดยคง session เดิมกับ console ไว้

```powershell
$TrainingKey = Join-Path $env:USERPROFILE '.ssh/linux-training-m07'
$TrainingHost = Read-Host 'Assigned training host'
$TrainingUser = Read-Host 'Assigned training user'
if ([string]::IsNullOrWhiteSpace($TrainingHost) -or [string]::IsNullOrWhiteSpace($TrainingUser)) { throw 'Host and user required' }
ssh -o IdentitiesOnly=yes -o PreferredAuthentications=publickey -o PasswordAuthentication=no -i $TrainingKey ($TrainingUser + '@' + $TrainingHost)
if ($LASTEXITCODE -ne 0) { throw 'Key-only SSH test failed' }
```

Passphrase prompt ของ private key ต่างจาก server account password เมื่อเข้าได้ใช้ whoami และ exit เก็บผลยืนยันว่าทดสอบ key-only จริงก่อนเปลี่ยน server policy

### Ubuntu Bash · Sandbox config validation

```bash
mkdir "$HOME/linux-training/M07"
cp -i "$HOME/linux-system-admin-training/modules/M07-ssh-security/exercises/sshd-training.conf" "$HOME/linux-training/M07/"
sudo /usr/sbin/sshd -t -f "$HOME/linux-training/M07/sshd-training.conf"
config_rc=$?
printf 'sandbox sshd validation exit=%s\n' "$config_rc"
sudo /usr/sbin/sshd -T -f "$HOME/linux-training/M07/sshd-training.conf" | grep -E '^(port|listenaddress|permitrootlogin|passwordauthentication|pubkeyauthentication) '
```

คาดว่า syntax ผ่านและค่าออกตรง fixture ขั้นนี้ยังไม่เริ่ม daemon หรือเปลี่ยน listener ของจริง หาก host key หรือ runtime directory ขาด ให้ผู้สอนตรวจระบบ baseline ก่อน ไม่ปิด validation เพื่อข้าม error

### วัน 19 · Supervised SSH policy และ UFW

**อาจทำให้เข้า VM ไม่ได้** ผู้สอนดำเนินการจาก console หลังยืนยัน VM, backup, recovery checkpoint และ key-only session ใหม่สำเร็จแล้ว

1. ตรวจ active ssh.service/ssh.socket และ effective sshd config ผู้สอนเลือก drop-in file ของ lab ที่ยังไม่มีและตรวจ precedence ตั้ง PermitRootLogin no และ password/keyboard-interactive policy ตามเป้าหมายที่อนุมัติ ไม่เปลี่ยน Port/ListenAddress ใน lab นี้
2. รัน sudo /usr/sbin/sshd -t กับ configuration จริงก่อน reload ถ้า error ให้คืนไฟล์เดิมก่อน เมื่อผ่านผู้สอน reload ssh.service ที่ active แล้วทดสอบ Windows session ใหม่ หาก unit ไม่ active ให้ผู้สอนตรวจ socket activation และเลือก lifecycle ตาม state จริง
3. ตรวจ sudo ufw status verbose, sudo ufw status numbered, sudo ufw app info OpenSSH และ ss -lnt ก่อนแก้ บันทึก rules เดิมแบบส่วนตัว ตรวจ management source และ port จริง
4. ผู้สอนอนุมัติ source-scoped allow rule ก่อน enable ตัวอย่าง Ubuntu Bash ต่อไปอ่านค่าจากผู้สอนและทำเฉพาะ dry-run ตรวจผลกับผู้สอนก่อนดำเนินการจริง

```bash
read -r -p 'Approved management source address or CIDR: ' management_source
read -r -p 'Confirmed SSH listening TCP port: ' management_port
if test -n "$management_source" && [[ $management_port =~ ^[0-9]+$ ]] &&
   (( management_port >= 1 && management_port <= 65535 )); then
    sudo ufw --dry-run allow from "$management_source" to any port "$management_port" proto tcp
else
    printf 'Invalid or missing management input; stop\n'
fi
```

5. ผู้สอน review rule แล้วจึงเพิ่ม rule จริงโดยใช้ค่าเดียวกัน ก่อน sudo ufw enable ตรวจทั้ง IPv4/IPv6 และเส้นทางอื่นที่อนุญาต หาก UFW active อยู่แล้วให้รักษา rules เดิมและเพิ่มเฉพาะ rule ฝึกที่อนุมัติ ห้ามใช้ reset แบบเหมารวม
6. เปิด SSH session ใหม่จาก Windows และตรวจ source อีกด้านที่ผู้สอนจัดเป็น negative test เฉพาะ approved canary endpoint เก็บผล allow/deny หาก session ใหม่ล้มเหลวให้คง console และคืนเฉพาะ SSH/UFW changes ของ lab จาก backup ตรวจ config แล้วทดสอบใหม่ ก่อนปิด session เดิม

## 7. Independent exercises

ทำ [Access recovery plan](exercises/lab.md) ส่งผล key-only login และ allow/deny matrix แบบ redact หากยังไม่มี approval การ apply SSH/UFW จริงเป็น NOT_RUN

## 8. Troubleshooting scenarios

**Key-only login ถูกปฏิเสธ**

1. แยก passphrase prompt, account password fallback และ Permission denied
2. ตรวจ key fingerprint, account ที่เลือก, owner/mode ของ .ssh และ authorized_keys ผ่าน console
3. ตรวจ effective sshd config รวม Match และ journal ของ ssh เฉพาะช่วงเวลา incident เลือก client verbose output เฉพาะบรรทัดจำเป็นและ redact ก่อนส่ง

**หลังเปิด UFW session เดิมยังใช้ได้ แต่ session ใหม่ไม่ได้**

1. อย่าใช้ established connection เป็นหลักฐานว่า new connections ผ่าน
2. เทียบ source, protocol, port, rule order และ listener จริง
3. ใช้ console คืนเฉพาะ rule/config ที่เปลี่ยนแล้วตรวจ session ใหม่ทั้ง allowed/denied ก่อนจบงาน

## 9. Validation checklist

- [ ] ยืนยัน host fingerprint จาก console และแยกจาก user key
- [ ] Private key อยู่เฉพาะ Windows และส่งเพียง public key
- [ ] Key-only session ใหม่ผ่านก่อนเปลี่ยน authentication policy
- [ ] Syntax/effective config ผ่านและมี console/checkpoint
- [ ] ตรวจ new connection หลัง SSH/UFW change และทดสอบขอบเขต deny ตามที่อนุมัติ

## 10. Knowledge assessment

1. Host key fingerprint กับ user public key fingerprint ใช้ยืนยันอะไร
2. เหตุใด key test ที่ยัง fallback password จึงยังไม่ยืนยัน public-key authentication
3. sshd -t ผ่านยังล็อกบัญชีได้เพราะเหตุใด
4. Established session ยังใช้ได้ยืนยัน firewall rule สำหรับ new session หรือไม่
5. Least privilege มีผลต่อ account policy, file permissions และ source-scoped firewall อย่างไร

## 11. Evidence submission requirements

ส่ง [Lab report](../../templates/lab-report.md) และ [Incident report](../../templates/incident-report.md) ผ่านช่องทางส่วนตัว ใช้ aliases และผลทดสอบโดยไม่แนบ key material, credentials หรือ actual network details

**Cleanup/recovery · อาจทำลายข้อมูลหรือขาดการเชื่อมต่อ** ผู้สอนคืนเฉพาะ SSH drop-in/rules ที่เปลี่ยนในรอบนี้ตาม backup เดิม Validate ก่อน reload และตรวจ new session ผ่านก่อนปิด console หากต้อง revoke lab key ให้ลบเฉพาะ public-key entry ของรอบนี้หลังเทียบ fingerprint ห้ามลบ authorized_keys ทั้งไฟล์หรือคืน backup ทับ key อื่นที่เพิ่มระหว่างเรียน ลบ private/public key ใน Windows เฉพาะคู่ lab เมื่อ revoke แล้วและผู้สอนยืนยัน ส่วน sandbox config เก็บไว้ review
