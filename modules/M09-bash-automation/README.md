# M09 Bash Scripting and Automation

## 1. Learning objectives

เขียนและอธิบาย Bash script ที่ใช้ variables, quoting, arguments, conditions, loops และ functions ได้ Validate input และแยก error จาก warning สร้าง read-only system information กับ health check ตรวจ output/exit codes และตั้ง user cron พร้อมหลักฐานการรันและ cleanup เฉพาะงานฝึก

## 2. Prerequisites

ผ่าน [M08](../M08-storage-backup/README.md) ใช้บัญชี non-root บน Ubuntu training VM ที่อนุมัติ ผู้สอนจัด Bash, coreutils, awk, systemd และ cron ไว้ตาม [M04](../M04-package-process/README.md) หากไม่มี cron ให้รายงาน schedule เป็น NOT_RUN และขออนุมัติก่อนติดตั้ง

ทุก executable block ใน module นี้เป็น **Ubuntu Bash** ส่วน cron block วางใน crontab editor ตามขั้นตอน ห้ามรันเป็น shell command อ่าน [Safety](../../docs/lab-safety.md) และ [AI policy](../../docs/ai-usage-policy.md) ก่อนฝึก มี synthetic service จาก M05 ที่ผู้สอนยืนยัน หรือใช้ผล not-found เป็น failure test โดยไม่แก้ service จริง

## 3. Estimated learning time

| วัน | กิจกรรม | เวลา |
|---|---|---|
| 23 | script/quoting 35 · system-info lab 55 · arguments/functions 40 · evidence 20 | 150 นาที |
| 24 | health-check walkthrough 40 · normal/warn/failure tests 55 · independent lab 35 · report 20 | 150 นาที |
| 25 | cron model 25 · user schedule/evidence 55 · troubleshooting 40 · cleanup/review 30 | 150 นาที |

## 4. Theory

Shebang เลือก interpreter เมื่อเรียกไฟล์โดยตรง ส่วน bash file.sh เลือก Bash โดยไม่ต้องมี executable bit Variable assignment ใช้ name=value ไม่มีช่องว่าง ใช้ "$name" เพื่อรักษาค่าเป็น argument เดียว ส่วน single quotes เก็บข้อความตามตัวอักษร $1 เป็น positional parameter แรก $# เป็นจำนวน arguments และ "$@" รักษาขอบเขต arguments ทั้งหมด

เงื่อนไข test, [[ ]] และ arithmetic (( )) ใช้กับข้อมูลต่างชนิด ต้อง validate ก่อนคำนวณ Loop ใช้ทำงานกับรายการที่มีขอบเขต Function รวมขั้นตอนที่มีความหมายและต้องตาม exit status ให้ชัด $? เป็นผลของคำสั่งล่าสุด จึงเก็บทันที stderr กับ stdout ใช้แยก diagnostic จากผลปกติ

ตัวอย่างนี้ตรวจ command exit status ก่อน parse output แล้วให้ผล PASS, WARN, FAIL หรือ NOT_VERIFIED Failure ที่ยืนยันได้มีลำดับก่อน unknown และ warning แต่ทุก check ยังมี output ของตนเอง การใช้ set -e เพียงอย่างเดียวไม่แทน error handling โดยเฉพาะ pipelines และคำสั่งที่ตั้งใจให้ nonzero

Cron ใช้ environment จำกัดและไม่อ่าน interactive shell profile จึงระบุ Bash และ path ชัดเจน งานเป็นของผู้เรียน ไม่ใช้ root crontab Logging ใช้ stdout/stderr จาก script แล้ว wrapper เขียนเฉพาะไฟล์ฝึกที่จำกัดขนาด ไม่ส่ง telemetry และไม่พยายามซ่อม service อัตโนมัติ

## 5. Command reference

| Syntax | จุดประสงค์/options/สิทธิ์ | ผลที่คาด |
|---|---|---|
| bash -n FILE | parse syntax โดยไม่รัน · non-root | exit 0 เมื่อ syntax ผ่าน |
| bash FILE ARGUMENTS | เลือก interpreter และส่ง arguments · non-root | output และ exit ตาม script |
| printf '%s\n' "$value" | แสดงค่าโดย quote · non-root | ข้อความคงช่องว่างเป็นค่าเดียว |
| test -d PATH · command -v TOOL | ตรวจ directory/command · non-root | exit 0 เมื่อมีตามเงื่อนไข |
| date -u · nproc · free -m | อ่านเวลา UTC/CPU/RAM · non-root | ข้อมูลเชิงทรัพยากร ไม่มี host identity |
| systemctl show --property=LoadState --property=ActiveState UNIT | อ่าน service state · non-root | โหลดและ active state แยกกัน |
| df --output=pcent PATH | อ่าน percent usage ของ filesystem · non-root | header และค่า % หนึ่ง filesystem |
| crontab -l · crontab -e | อ่าน/แก้ schedule ของตน · non-root | รักษางานเดิมไว้และเพิ่มเฉพาะ marker ฝึก |
| tail -n 10 FILE · stat -c %s FILE | อ่าน log ล่าสุด/bytes · non-root | หลักฐานเวลาและขนาด log |

อ่าน man bash, crontab, df และ help printf/test/read โดยเฉพาะ positional parameters, quoting และ cron environment

## 6. Guided exercises

ก่อนรันให้ทำนาย output/exit code อ่าน scripts จาก [exercises](exercises/lab.md) ทีละส่วนและอธิบายว่าแต่ละ check ป้องกันความผิดพลาดอะไร

### วัน 23 · System information และภาษา Bash

เริ่มใน directory ใหม่ หากมี M09 อยู่ก่อนให้หยุดตรวจงานเดิมก่อนเขียน ใช้ไฟล์ต้นฉบับที่ผู้สอนแจกตามตำแหน่ง M00

```bash
mkdir "$HOME/linux-training/M09"
mkdir "$HOME/linux-training/M09/bin" "$HOME/linux-training/M09/logs"
chmod 700 "$HOME/linux-training/M09/logs"
cp -i "$HOME/linux-system-admin-training/modules/M09-bash-automation/exercises/system-info.sh" "$HOME/linux-training/M09/bin/"
cp -i "$HOME/linux-system-admin-training/modules/M09-bash-automation/exercises/health-check.sh" "$HOME/linux-training/M09/bin/"
bash -n "$HOME/linux-training/M09/bin/system-info.sh"
bash "$HOME/linux-training/M09/bin/system-info.sh"
info_rc=$?
printf 'system info exit=%s\n' "$info_rc"
```

คาดว่า exit 0 และเห็น UTC timestamp, CPU count, total/available MiB Script อ่านอย่างเดียว ไม่พิมพ์ชื่อเครื่อง addresses หรือ credentials หากเครื่องมือ/ผลคำสั่งไม่พร้อมจะให้ NOT_VERIFIED และ exit 3

ทดลอง quoting, loop, function และ arguments แบบไม่เปลี่ยนระบบ

```bash
(
    describe_argument() {
        printf 'argument=<%s>\n' "$1"
    }
    set -- 'first observation' 'second observation'
    printf 'argument count=%s\n' "$#"
    for item in "$@"; do
        describe_argument "$item"
    done
)
```

คาดว่ามีสอง arguments แม้แต่ละค่ามีช่องว่าง เปลี่ยนข้อความเองแล้วอธิบายว่า subshell ช่วยคืน positional parameters ของ shell เดิมอย่างไร

### วัน 24 · Health checks

Script รับ service, absolute directory และ warning threshold 1–100 ตามลำดับ ใช้เฉพาะ service ของ lab ผู้สอนยืนยัน state ปัจจุบันก่อนแปลผล

```bash
bash -n "$HOME/linux-training/M09/bin/health-check.sh"
bash "$HOME/linux-training/M09/bin/health-check.sh" linux-training-M05.service "$HOME" 85
health_rc=$?
printf 'health exit=%s\n' "$health_rc"
```

| Exit | ความหมาย |
|---|---|
| 0 | ทุก check ผ่าน |
| 1 | พบ warning เช่น used percent ถึง threshold หรือ service transitional state |
| 2 | ยืนยัน service failure/inactive/not-found ได้ |
| 3 | อย่างน้อยหนึ่ง check ยืนยันไม่ได้ และไม่มี confirmed failure ที่สำคัญกว่า |
| 64 | arguments ไม่ถูกต้อง |

หาก M05 ยัง active และ disk ต่ำกว่า 85 ควรได้ 0 ถ้า cleanup M05 แล้ว not-found เป็น 2 ตามจริง ห้ามเปิด/หยุด service ของระบบอื่นเพื่อทำ test

ทดสอบ invalid argument, missing synthetic unit และ warning threshold โดยเลือกค่าที่ต่ำกว่าหรือเท่ากับ usage ที่สังเกตได้ แต่ไม่ต่ำกว่า 1 เก็บ exit หลังแต่ละคำสั่ง ห้ามเติม disk เพื่อให้เกิด warning หาก usage เป็น 0 ให้ใช้ synthetic command-output simulation กับผู้สอนแทน

```bash
bash "$HOME/linux-training/M09/bin/health-check.sh" linux-training-M05.service "$HOME" invalid
invalid_rc=$?
printf 'invalid-input exit=%s\n' "$invalid_rc"
bash "$HOME/linux-training/M09/bin/health-check.sh" linux-training-missing.service "$HOME" 85
missing_rc=$?
printf 'missing-service exit=%s\n' "$missing_rc"
```

คาดว่า invalid ได้ 64 ส่วน missing ได้ 2 เมื่อ systemd ยืนยัน not-found ได้ หาก query ไม่สำเร็จต้องเป็น 3 บันทึกเหตุผลแทนการฝืนให้ตรงตัวเลข ห้ามใส่ชื่อ service ที่ยังไม่ตรวจ

### วัน 25 · Cron ของผู้เรียน

ตรวจ systemctl is-active cron.service และ command -v crontab ถ้าไม่พร้อมให้หยุดขอผู้สอน ห้ามติดตั้งหรือเปิด daemon เอง ให้ผู้สอนทวน crontab -l กับผู้เรียน เก็บสำเนางานเดิมส่วนตัวก่อนแก้ หากยังไม่มี crontab ให้บันทึกว่าเดิมว่าง แต่ permission/อ่านผิดพลาดต้องหยุด ไม่ตีความเป็นว่าง

สร้าง wrapper ใหม่ด้วย editor ที่ ~/linux-training/M09/bin/cron-health.sh ตามเนื้อหาต่อไปนี้ **Ubuntu Bash file content** ไม่ต้องใช้ sudo และแทน service เฉพาะเมื่อผู้สอนอนุมัติ service อื่นของ lab

```bash
#!/bin/bash
umask 077
log="$HOME/linux-training/M09/logs/health.log"
if ! test -d "$HOME/linux-training/M09/logs"; then
    exit 3
fi
if test -e "$log"; then
    if ! bytes=$(stat -c %s "$log") || [[ ! $bytes =~ ^[0-9]+$ ]]; then
        exit 3
    fi
    if (( bytes >= 65536 )); then
        exit 3
    fi
fi
/bin/bash "$HOME/linux-training/M09/bin/health-check.sh" linux-training-M05.service "$HOME" 85 >> "$log" 2>&1
run_rc=$?
printf 'scheduler exit=%s\n' "$run_rc" >> "$log"
exit "$run_rc"
```

Wrapper หยุดเขียนเมื่อ log ถึง 64 KiB แต่ sample สุดท้ายอาจเกินเล็กน้อยตาม output ของ check ที่จำกัดไว้ จึงไม่ปล่อย log โตไม่สิ้นสุด ตรวจ syntax และรันด้วยมือก่อน

```bash
bash -n "$HOME/linux-training/M09/bin/cron-health.sh"
bash "$HOME/linux-training/M09/bin/cron-health.sh"
wrapper_rc=$?
printf 'wrapper exit=%s\n' "$wrapper_rc"
tail -n 10 "$HOME/linux-training/M09/logs/health.log"
crontab -e
```

ใน **crontab editor** เพิ่มสามบรรทัดนี้เมื่อ marker ยังไม่มี อย่าวางแทนทั้งไฟล์ ใช้ cron syntax แบบ minute/hour/day/month/weekday ไม่พิมพ์ใน Bash prompt และอย่าใส่ date format ที่มี % ลงใน entry

```cron
# BEGIN LINUX-TRAINING-M09
* * * * * /bin/bash "$HOME/linux-training/M09/bin/cron-health.sh" >/dev/null 2>&1
# END LINUX-TRAINING-M09
```

ตรวจ crontab -l ว่างานเดิมยังครบ รอประมาณ 2–3 นาทีแล้วดู timestamp ใหม่และ scheduler exit อย่างน้อยสองครั้ง เปรียบเทียบกับ manual run เริ่มต้น ระยะทดสอบไม่เกิน 5 นาที จากนั้นลบเฉพาะ entry และ markers ฝึกผ่าน crontab -e ห้ามใช้ crontab -r รอหนึ่งรอบที่อาจกำลังทำงานแล้วสังเกตต่ออีก 2 นาทีว่าไม่มี timestamp ใหม่ เก็บหลักฐานเปรียบเทียบ schedule เดิมกับหลัง cleanup แบบส่วนตัว

## 7. Independent exercises

ทำ [Automation lab](exercises/lab.md) โดยเขียน script ของตนเองก่อนเทียบ reference และอธิบายทุก branch ส่ง test matrix ไม่ใช้ AI เขียน assessment แทน

## 8. Troubleshooting scenarios

**manual ผ่านแต่ cron ไม่มีหลักฐาน**

1. เทียบเวลาที่รอกับ schedule และดู user crontab ที่ติดตั้งจริง
2. ตรวจ interpreter, absolute path, permissions และขนาด log เทียบ environment ที่จำกัด
3. รัน wrapper ด้วยบัญชีเดิมแบบ manual ตรวจ exit และ cron service/journal ช่วงเวลาเฉพาะที่ผู้สอนอนุญาต โดยไม่เพิ่มสิทธิ์เป็น root

**health check ดูผ่านทั้งที่ query มีปัญหา**

1. ตรวจว่าอ่าน exit ของคำสั่งใดและเก็บทันทีหรือไม่
2. แยก command execution status จากค่าที่ parse และ state ที่ยืนยันได้
3. จำลอง command nonzero พร้อม output ดูเหมือนดี แล้วตรวจว่า script ให้ NOT_VERIFIED แทน PASS ก่อนแก้ logic

## 9. Validation checklist

- [ ] อธิบาย shebang, quoting, arguments, loops และ function ได้
- [ ] Validate input ก่อนคำนวณ/ส่งให้ commands
- [ ] ทดสอบ PASS/WARN/FAIL/NOT_VERIFIED/invalid และอธิบาย precedence
- [ ] Script ไม่แก้ service, package หรือ filesystem และไม่ส่งข้อมูลออก
- [ ] Cron รันภายใต้ผู้เรียน มี bounded log และ cleanup รักษางานเดิม

## 10. Knowledge assessment

1. "$@" ต่างจากการไม่ quote arguments อย่างไร
2. ทำไมคำสั่งล้มเหลวแต่ output มีตัวเลขจึงไม่ควรใช้ตัวเลขนั้นเป็น PASS
3. Exit 2 กับ 3 ใน health check ต่างกันอย่างไร
4. ทำไม cron จึงต้องกำหนด interpreter/path และแยก % ออกจาก entry
5. จะพิสูจน์ว่า log มาจาก scheduler หลัง manual run และหยุดหลัง cleanup อย่างไร

## 11. Evidence submission requirements

ส่ง [Lab report](../../templates/lab-report.md) ส่วนตัวพร้อม script ที่เขียนเอง เหตุผลเลือก options/threshold และ test matrix ของ arguments, service state, disk percent, output และ exit code แยก simulated จาก actual VM results

**Cleanup/recovery** ลบเฉพาะ marker/entry ของ M09 ใน user crontab แล้วเทียบกับสำเนาเดิม ไม่ overwrite ทั้งไฟล์หากมีงานอื่นเปลี่ยนระหว่างเรียน เก็บ logs/script จนผู้สอนตรวจรับ การลบ log หลังตรวจรับเป็น **อาจทำลายข้อมูล** ใช้ rm -i เฉพาะ health.log ใต้ M09 การแก้ script พังให้คืนสำเนาที่ syntax ผ่านและทดสอบ manual ก่อนติดตั้ง schedule ใหม่
