# M01 Linux Fundamentals

## 1. Learning objectives

ใช้ shell หาไฟล์ จัดการไฟล์ฝึก อ่านและสรุป log สังเคราะห์ด้วย pipeline อธิบาย exit status และเลือก options จาก man page ได้ แก้ข้อความด้วย Nano และ vi/Vim แล้วอ่าน Git diff ของงานตนเองได้

## 2. Prerequisites

ผ่าน [M00](../M00-lab-setup/README.md) ใช้บัญชี non-root บน Ubuntu training VM ที่ผู้สอนอนุมัติ มีไฟล์หลักสูตรใน home ตาม [Lab setup](../../docs/lab-setup.md) ผู้สอนเตรียม Git สำหรับ scratch repository ไว้ก่อนวัน 5 อ่าน [Safety](../../docs/lab-safety.md) และ [AI policy](../../docs/ai-usage-policy.md)

ทุก block ในบทเรียนนี้เป็น **Ubuntu Bash** ให้ใช้ VM console หรือ terminal หลัง SSH สำเร็จ เปิดไฟล์โจทย์ใน [Exercises](exercises/lab.md) คู่กัน

## 3. Estimated learning time

| วัน | กิจกรรม | เวลา |
|---|---|---|
| 3 | terminal/path/man 30 นาที · file lab 60 · editors 30 · อธิบายผล 30 | 150 นาที |
| 4 | text tools 30 · guided log lab 60 · independent log analysis 45 · evidence 15 | 150 นาที |
| 5 | Git 40 · independent path/pipeline lab 50 · troubleshooting 35 · ส่งงาน/weekly review 25 | 150 นาที |

## 4. Theory

Terminal รับและแสดงข้อความ Shell แปลคำสั่ง ส่วน Bash เป็น shell ที่ใช้ในหลักสูตร Working directory คือจุดเริ่มต้นของ relative path ส่วน absolute path เริ่มด้วย / เสมอ เช่น /etc/os-release สัญลักษณ์ . คือ directory ปัจจุบัน .. คือ parent และ ~ คือ home ของบัญชีที่กำลังใช้ Linux แยกตัวพิมพ์ใหญ่เล็ก และชื่อไฟล์ที่มีช่องว่างต้อง quote

Root directory / ครอบ filesystem ส่วน /home ใช้เก็บงานผู้ใช้ /etc เก็บ configuration /var เก็บข้อมูลที่เปลี่ยน เช่น logs และ /usr มีโปรแกรมกับข้อมูลระบบ ตัวอย่างนี้อ่านไฟล์ระบบและเขียนเฉพาะ home directory ฝึก

Pipe ส่ง stdout ของคำสั่งซ้ายให้ stdin ของคำสั่งขวา เครื่องหมาย > เขียนทับไฟล์ ส่วน >> ต่อท้าย และ 2> เลือก stderr Exit status 0 โดยทั่วไปหมายถึงสำเร็จ แต่ grep ใช้ 1 เมื่อไม่มีบรรทัดตรง และ 2 เมื่อเกิด error ค่า $? เปลี่ยนตามคำสั่งล่าสุด และ pipeline ปกติให้ status ของคำสั่งท้าย จึงต้องพิจารณาทุกขั้นก่อนเชื่อผลรวม

## 5. Command reference

ทุกคำสั่งในตารางใช้บัญชีปกติ options เพิ่มเติมหาใน man ตามชื่อคำสั่ง ส่วน cd, help, jobs เป็น shell builtins ใช้ help

| Syntax | หน้าที่/options | ผลที่ควรอ่าน |
|---|---|---|
| pwd · ls -la · cd .. | path ปัจจุบัน · -l รายการละเอียด -a รวม hidden · เปลี่ยนไป parent | path กับรายการไฟล์สอดคล้องกัน |
| mkdir work · touch work/a.txt | สร้าง directory · สร้างไฟล์ว่างหรือเปลี่ยน timestamp | ls เห็นสิ่งที่สร้าง touch ไม่ลบเนื้อหาไฟล์เดิม |
| cp -i source target · mv -i old new | คัดลอก/ย้าย -i ถามก่อน overwrite | ตรวจเนื้อหาปลายทางและชื่อเดิม |
| rm -i file | **อาจทำลายข้อมูล** ลบไฟล์เป้าหมายหลังถาม | ชื่อเป้าหมายหาย ใช้เฉพาะสำเนาใน lab |
| cat file · less file | แสดงทั้งหมด · เปิด pager | less ใช้ /ค้นหา n ค้นต่อ q ออก |
| head -n 3 file · tail -n 3 file | อ่านสามบรรทัดแรก/ท้าย | จำนวนอาจน้อยกว่าสามหากไฟล์สั้น |
| grep -n 'ERROR' file | -n แสดงเลขบรรทัดที่ตรง | แยก matching lines จาก exit status |
| find . -type f -name '*.log' | ค้น regular files ชื่อท้าย .log | quote pattern เพื่อให้ find เป็นผู้ตีความ |
| sort file · uniq -c · wc -l | เรียง · นับบรรทัดซ้ำที่ติดกัน · นับ newline | sort ก่อน uniq เมื่ออยากนับค่าทั้งไฟล์ |
| printf 'text\n' > file | เขียนข้อความพร้อม newline | **อาจทำลายข้อมูล** ตรวจ path ก่อนใช้ > |
| man 1 grep · help cd | อ่าน manual section 1 / builtin help | อธิบาย SYNOPSIS และ options ที่เลือก |
| nano notes.txt · vi notes.txt | แก้ไฟล์ฝึก | Nano Ctrl+O Enter บันทึก Ctrl+X ออก · vi ใช้ i พิมพ์ Esc กลับ Normal :wq บันทึกออก :q! ทิ้งการแก้ |
| git status --short · git diff -- notes.txt | ดู working tree / diff ของไฟล์ | อธิบายบรรทัดที่เปลี่ยนก่อน stage |
| git add -- notes.txt · git diff --staged | stage ไฟล์ที่ระบุ / อ่าน staged diff | stage คือ snapshot ของเนื้อหาที่เลือก |
| git log -n 3 --oneline | อ่านประวัติสาม commit ล่าสุดแบบย่อ | อ่านข้อความและลำดับ commit |

หากมีเฉพาะ vim ให้เรียก vim แทน vi อ่าน [Git fundamentals](../../docs/git-fundamentals.md) และ [GNU Coreutils manual](https://www.gnu.org/software/coreutils/manual/coreutils.html)

## 6. Guided exercises

ก่อนแต่ละ block เขียนคำทำนายสองประโยคว่าคำสั่งอ่าน/เปลี่ยนอะไรและควรเห็นอะไร รันทีละบรรทัดแล้วอธิบายผลด้วยภาษาของตนเอง

### วัน 3 · workspace และ path

directory ฝึกต้องยังไม่มี หาก mkdir แจ้งว่ามีอยู่แล้วให้ผู้สอนช่วยตรวจงานเดิมก่อน ห้ามลบเพื่อเริ่มใหม่อัตโนมัติ

```bash
mkdir -p "$HOME/linux-training"
mkdir "$HOME/linux-training/M01"
cd "$HOME/linux-training/M01"
pwd
mkdir work
touch work/draft.txt
ls -la work
cp -i work/draft.txt work/copy.txt
mv -i work/copy.txt work/renamed.txt
find . -type f
```

คาดว่าไฟล์เริ่มว่างและชื่อ copy.txt ถูกเปลี่ยน ฝึกเดินจาก work ไป M01 ด้วย .. แล้วกลับด้วย absolute path เปิด work/draft.txt ด้วย Nano เขียนบันทึกสามบรรทัด เปิดซ้ำด้วย vi/Vim แก้หนึ่งบรรทัดและอ่านด้วย cat

### วัน 4 · อ่านข้อมูลและ pipeline

จาก directory M01 คัดลอก fixture ต้นฉบับที่ผู้สอนแจกไว้ คำสั่งนี้ใช้ตำแหน่งหลักสูตรตาม M00 หากต่างให้ตรวจ path กับผู้สอนก่อน

```bash
cp -i "$HOME/linux-system-admin-training/modules/M01-linux-fundamentals/exercises/operations.log" ./operations.log
head -n 3 operations.log
tail -n 2 operations.log
less operations.log
grep -n 'ERROR' operations.log
grep 'ERROR' operations.log | sort | uniq -c
grep 'level=TRACE' operations.log
grep_rc=$?
printf 'grep exit=%s\n' "$grep_rc"
```

คาดว่า grep สุดท้ายไม่แสดง matching line และได้ 1 เพราะ fixture ไม่มี TRACE คำสั่ง sort | uniq -c นับทั้งบรรทัด เมื่อ timestamps ต่างกันข้อความที่คล้ายกันยังเป็นคนละบรรทัด อธิบายข้อจำกัดนี้ก่อนทำ independent lab

### วัน 5 · Git ใน scratch repository

ผู้สอนเตรียม Git และยืนยัน directory ฝึก Git identity ใช้ alias สังเคราะห์เฉพาะ scratch repo เก็บ repository นี้ไว้ใน VM ใช้ข้อมูลสังเคราะห์ทั้งหมด

```bash
cd "$HOME/linux-training/M01"
mkdir git-practice
cd git-practice
git init
git config --local user.name 'Training Learner'
git config --local user.email 'learner@example.invalid'
printf 'First observation\n' > notes.txt
git status --short
git add -- notes.txt
git diff --staged
git commit -m "docs: record synthetic observation"
printf 'Second observation\n' >> notes.txt
git diff -- notes.txt
git log -n 3 --oneline
```

อธิบายความต่างระหว่าง working tree, staging area และ commit Git diff ก่อน track ไฟล์ใหม่อาจว่าง ให้ดู status และ staged diff ประกอบ

## 7. Independent exercises

ทำโจทย์ [Log analysis และ path challenge](exercises/lab.md) โดยเลือกคำสั่งเอง ส่ง pipeline พร้อมเหตุผลทีละส่วนและข้อจำกัดของผลวิเคราะห์

## 8. Troubleshooting scenarios

**ไฟล์อยู่แต่คำสั่งเปิดไม่ได้**

1. ระบุ working directory และข้อความ error ที่แท้จริง
2. ตรวจ case, ช่องว่าง และความต่าง absolute/relative path
3. ใช้ pwd กับ ls ของ parent แล้วเขียน path เป้าหมายใหม่ก่อนเปลี่ยนข้อมูล

**จำนวนที่นับจาก log ดูผิด**

1. อธิบายว่ากำลังนับบรรทัดหรือเหตุการณ์ชนิดใด
2. ตรวจว่า pattern ตรงบางส่วนหรือทั้งค่า และข้อมูลที่ส่งเข้า uniq เรียงแล้วหรือยัง
3. แยก pipeline ทีละคำสั่งแล้วเทียบกับตัวอย่างไม่กี่บรรทัด พร้อมอ่าน man grep และ uniq

## 9. Validation checklist

- [ ] เดิน path แบบ absolute และ relative ได้และอธิบาย working directory
- [ ] ใช้ editor สองแบบและอ่านไฟล์ยืนยันผล
- [ ] แยก grep no-match จาก error และอธิบาย pipeline status
- [ ] วิเคราะห์ fixture โดยไม่เปลี่ยนต้นฉบับ
- [ ] อธิบาย Git status/diff/staged diff ด้วยตนเอง

## 10. Knowledge assessment

1. ถ้าอยู่ใน work แล้วใช้ relative path เดิมจาก parent จะเกิดอะไรขึ้น
2. เหตุใด uniq อย่างเดียวจึงอาจนับค่าที่ซ้ำทั้งหมดไม่ได้
3. > และ >> มีผลต่อไฟล์เดิมอย่างไร
4. $? ที่อ่านหลัง printf ยังเป็น status ของ grep หรือไม่
5. Git status แสดงไฟล์ใหม่ แต่ git diff ว่างได้อย่างไร

## 11. Evidence submission requirements

ส่ง [Lab report](../../templates/lab-report.md) ส่วนตัวพร้อมคำทำนาย คำสั่ง ผลจริงและเหตุผลเลือก options อ้าง man page ที่ใช้ แนบรายงาน log และ Git diff ที่ redact แล้ว ทำ [Weekly review](../../templates/weekly-review.md) วันที่ 5 เก็บงานต้นฉบับไว้จนผู้สอนตรวจ

**Cleanup · อาจทำลายข้อมูล** จาก M01 ลอง rm -i กับ work/renamed.txt ที่เป็นสำเนาเท่านั้น ตรวจ pwd และ ls ก่อนแล้วอ่านยืนยันชื่อที่ลบ เก็บ fixture และรายงานไว้ หากลบสำเนาผิดให้คัดลอกจากชุดผู้สอนใหม่ งานที่ยังไม่ได้ commit อาจกู้จาก Git ไม่ได้
