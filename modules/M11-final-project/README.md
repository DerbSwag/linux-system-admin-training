# M11 Troubleshooting and Final Project

## 1. Learning objectives

รับผิดชอบ isolated Linux training server ได้ครบ workflow ตั้งแต่ inspection, evidence/hypotheses, approved service delivery, health checks และ verified backup/restore ไปจนถึง incident recovery และ handover อธิบายคำสั่งและสาธิตซ้ำภายใต้ changed condition โดยไม่อาศัยเฉลยผู้สอน

## 2. Prerequisites

เรียน [M00–M10 ตาม roadmap](../../TRAINING_ROADMAP.md) ใช้ Ubuntu VM ที่ผู้สอนยืนยัน identity/authorization จริง M10 loopback-only site และ nginx.service พร้อม หรือผู้สอนอนุมัติการเตรียมใหม่ก่อนวัน 28 ต้องมี console, snapshot/recovery checkpoint และ synthetic fixture copies ที่ตรวจแล้ว

อ่าน [Final project brief](../../assessments/final-project-brief.md), [Rubric](../../assessments/rubric.md), [Safety](../../docs/lab-safety.md) และ [AI policy](../../docs/ai-usage-policy.md) ก่อนเริ่ม ผู้สอนเก็บ scenario selection/answers แบบส่วนตัว รายงานและ handover ส่ง private channel ทุก command block เป็น **Ubuntu Bash** เว้นแต่บทเรียนที่อ้างระบุ Windows PowerShell

## 3. Estimated learning time

| วัน | กิจกรรม | เวลา |
|---|---|---|
| 28 | ticket/scope 20 · read-only investigation 65 · hypotheses/tests 40 · evidence review 25 | 150 นาที |
| 29 | approved service delivery 45 · health checks 30 · backup/restore 50 · handover draft 25 | 150 นาที |
| 30 | safety/incident briefing 15 · diagnosis/recovery 65 · changed-condition demonstration 40 · report/handover 30 | 150 นาที |

## 4. Theory

Incident คือเหตุการณ์ที่กระทบ service outcome ที่กำหนด เริ่มจาก reported symptoms แยกจาก observations ที่พิสูจน์เอง จำกัดขอบเขตก่อนเปลี่ยนข้อมูล ตั้ง hypothesis ที่ทดสอบได้แล้วเลือก read-only evidence เพื่อแยก service, filesystem/permissions, resolution, TCP และ HTTP

Root cause ต้องสอดคล้องกับหลักฐานและผลหลังแก้ Restart ทำให้ symptom หายอาจเป็น mitigation โดยยังไม่ยืนยัน root cause Recovery verification ต้องใช้ new request/session หลังแก้ ไม่ใช้ log เก่าหรือ established session แทน

Delivery ต้องระบุ desired state และ change approval ให้ผู้ใช้รายถัดไปทำซ้ำได้ Backup verification มี archive integrity, restored content และ metadata แต่ละส่วนตอบคำถามต่างกัน Handover ระบุ operation/recovery instructions ที่ตรวจจริง และงานค้างพร้อมสถานะ NOT_RUN/NOT_VERIFIED ตามหลักฐาน

โครงการนี้คงขอบเขตเว็บไซต์สังเคราะห์บน loopback ใช้ SSH เป็น management path ตาม M07 ไม่มีการเปิด public listener และ Docker เป็นทักษะจาก M10 ที่ใช้หลักฐานเดิมได้ ผู้สอนไม่ต้องเพิ่ม stack ใหม่เพื่อ final project

## 5. Command reference

เลือกคำสั่งตาม hypothesis ไม่จำเป็นต้องรันทุกคำสั่ง เก็บ output เท่าที่จำเป็นจาก VM ที่ได้รับมอบหมาย

| Syntax | สิ่งที่พิสูจน์/options/สิทธิ์ | ข้อจำกัด |
|---|---|---|
| id · pwd · ls -ld PATH | identity, working/parent directory · non-root | แปลร่วมกับ file permissions |
| stat -c '%a %U %G %n' FILE | mode/owner/group/path · non-root | ตรวจทั้ง source และ restored copy |
| systemctl status nginx.service --no-pager | unit state summary · non-root | active ไม่รับรอง response body |
| sudo journalctl -u nginx.service --since '10 minutes ago' --no-pager | unit/time-filtered evidence · approval | ไม่ส่ง journal ของทั้งระบบ |
| ss -lnt · ip route · getent hosts NAME | listener/routes/NSS · non-root | ใช้ approved endpoint และ aliases ในรายงาน |
| curl -i --connect-timeout 3 --max-time 5 URL | HTTP status/body · non-root | ใช้ loopback/approved endpoint เท่านั้น |
| bash SCRIPT SERVICE DIRECTORY THRESHOLD | M09 health check · non-root | service/disk coverage ต้องเสริม HTTP test |
| tar -tzf ARCHIVE · gzip -t ARCHIVE | ดูรายการ/ตรวจ stream · non-root | ตรวจ archive และ paths ก่อน extract |
| sha256sum -c MANIFEST | เทียบ bytes กับ expected manifest · non-root | ยังต้องตรวจ metadata และอ่านไฟล์ |
| sudo nginx -t | ตรวจ config ก่อน approved reload · approval | syntax ผ่านต้อง verify runtime ต่อ |

Syntax ที่มี PATH/FILE/NAME เป็นคำอธิบาย ให้นักเรียนเลือกค่าจริงของ lab เอง ใช้ man/help และอ้าง [M05](../M05-systemd-logging/README.md), [M06](../M06-networking/README.md), [M07](../M07-ssh-security/README.md), [M08](../M08-storage-backup/README.md), [M09](../M09-bash-automation/README.md), [M10](../M10-web-docker/README.md) สำหรับ options และ checkpoints

## 6. Guided exercises

Guided ส่วนนี้อธิบาย workflow และเกณฑ์หลักฐาน ผู้เรียนต้องเลือก diagnostic/recovery commands เองตาม ticket ไม่ใช้เป็นเฉลย scenario วันสอบ

### วัน 28 · Incident investigation

รับ [Student ticket](exercises/lab.md) แล้วทวน VM alias, expected service outcome, เวลาเริ่มอาการ และสิทธิ์ที่อนุญาตกับผู้สอน ผู้เรียนอ่าน baseline และใช้ read-only evidence ก่อน

1. เขียน reported symptoms และสิ่งที่วัดได้แยกกัน
2. ระบุขอบเขตต่อผู้ใช้/paths/services ที่ทราบ และสิ่งที่ยังไม่ยืนยัน
3. สร้าง hypothesis อย่างน้อยสองข้อ พร้อมคำสั่งที่จะแยกข้อเหล่านั้นได้
4. เก็บ exit/status/body/mode ตาม hypothesis แล้วอธิบายข้อสรุปและข้อจำกัด
5. เสนอ change/recovery plan ให้ผู้สอนก่อนทำ หากยังไม่มี approval ให้หยุดที่ investigation

คาดว่ารายงานมี timeline และเหตุผลเลือกคำสั่ง ไม่ใช่เพียง screenshot จำนวนมาก ห้ามสร้างอาการเพิ่มในระบบเพื่อทำให้เข้ากับข้อสันนิษฐาน

### วัน 29 · Service delivery

ผู้สอนอนุมัติ desired state และตรวจ console/checkpoint ก่อนเปลี่ยน configuration ใช้ paths ของ M10 ที่มอบหมาย หากยังมีงานเก่าห้าม overwrite จนเก็บ/ตรวจ backup และระบุผู้รับผิดชอบแล้ว

1. ส่งมอบเว็บไซต์สังเคราะห์ขนาดเล็ก รวมเนื้อหาไม่เกิน 1 MiB ใช้ [M10 fixture](../M10-web-docker/exercises/site/index.html) เป็นจุดเริ่มต้น เปลี่ยน release marker ด้วยตนเอง ให้ file/parent permissions เหมาะกับ web worker โดยไม่ใช้ world-writable permissions
2. Validate configuration ก่อน reload ตรวจ service state, loopback listener, HTTP status/body/release และ logs ของ request ใหม่
3. เขียนหรือปรับ health check ของตนจากแนวคิด M09 ให้ตรวจ service/disk พร้อม error handling และ test matrix เสริม HTTP check ที่แสดงว่า script ครอบคลุมหรือยังไม่ครอบคลุม application outcome
4. Backup เฉพาะ synthetic content/config ที่ผู้สอนอนุมัติใน directory ส่วนตัวใหม่ สร้าง content manifest ก่อน archive และ archive checksum หลังสร้างสำเร็จ
5. ตรวจ archive/stream และรายชื่อ paths แล้ว restore แบบ non-root ไป directory ว่างแยกจาก source ตรวจ checksum, modes, owner/group และเปิดอ่านจริง การ restore ด้วย non-root อาจมี owner ต่างจาก root-owned deployment ให้บันทึก expected ownership แล้วขออนุมัติหากต้อง redeploy
6. ส่ง handover draft ตาม brief พร้อม operation/recovery instructions และรายการที่ยังไม่ทดสอบ เก็บ source และ archive ไว้จนประเมินเสร็จ

คาดว่า archive checksum และ restored content/metadata ถูกยืนยันแยกกัน Backup บน VM เดียวกันใช้เป็นหลักฐานทักษะ แต่ต้องระบุว่ายังไม่ป้องกันการสูญเสีย VM ทั้งเครื่อง

### วัน 30 · Practical assessment

ผู้สอนเลือกหนึ่ง scenario และ preparation/answers จาก private channel ผู้เรียนเริ่มด้วย safety/identity check แล้ววินิจฉัยเอง เสนอ root cause หรือระบุว่ายังมีเพียง hypothesis ขออนุมัติ recovery ก่อนแก้ และแสดง evidence ใหม่หลังคืน service

หลัง recovery ผู้สอนเปลี่ยนหนึ่งเงื่อนไข เช่น request path หรือ health threshold ภายในขอบเขตเดิม ผู้เรียนต้องทำนายผล เลือกคำสั่งใหม่ อธิบายผลและยืนยัน service outcome ซ้ำ ข้อเปลี่ยนจริงและเฉลยไม่เผยแพร่ใน repository ใช้ผลสาธิตกับ [rubric เดิม](../../assessments/rubric.md)

## 7. Independent exercises

ทำ ticket และ [Final project brief](../../assessments/final-project-brief.md) โดยเลือก commands เอง ส่ง incident report กับ handover ที่ทำซ้ำได้ ขอ progressive hints ในช่วงฝึกหลังบันทึกสิ่งที่ลองแล้ว ส่วน assessment ให้ทำตามกติกาผู้สอนและ AI policy

## 8. Troubleshooting scenarios

**หลักฐานหลายชิ้นดูขัดกัน**

1. ตรวจเวลาที่เก็บและ identity/endpoint ของแต่ละคำสั่ง
2. แยก unit state, TCP, HTTP status/body และ file metadata ว่าพูดถึง outcome เดียวกันหรือไม่
3. เลือก read-only test ใหม่หนึ่งรายการที่แยก hypotheses ได้ แล้วเขียนผลที่ทำให้ยอมรับหรือปฏิเสธแต่ละข้อก่อนรัน

**restore มีไฟล์แต่ยังส่งมอบไม่ได้**

1. ตรวจว่า expected manifest กับ archive มาจากรอบใด
2. ตรวจ content, paths, owner/mode และ service-readable traversal แยกกัน
3. ทดสอบจาก restored copy และ request ใหม่หลัง approved redeploy โดยไม่ extract ทับ source เพื่อซ่อนปัญหา

## 9. Validation checklist

- [ ] ยืนยัน VM/scope และ safety/checkpoint ก่อน changes
- [ ] แยก reported symptom, evidence และ hypothesis
- [ ] Deploy และยืนยัน loopback HTTP outcome พร้อม health test matrix
- [ ] Restore แยก directory ผ่าน checksum/metadata verification
- [ ] Recovery และ changed condition มีผลทดสอบใหม่
- [ ] Incident report/handover มีคำสั่ง เหตุผล ข้อจำกัด และ cleanup ที่ทำจริง

## 10. Knowledge assessment

1. หลักฐานใดทำให้ข้อสงสัยเป็น root cause ที่ยืนยันได้
2. เหตุใด restart สำเร็จจึงยังไม่ยืนยัน recovery ของผู้ใช้
3. จะอธิบายความต่างของ archive checksum, content checksum และ restored permissions อย่างไร
4. ถ้า service/disk health ผ่านแต่ HTTP ผิด จะปรับขอบเขตการตรวจอย่างไร
5. ผู้ดูแลคนถัดไปต้องรู้อะไรเพื่อกู้ระบบโดยไม่เดา

## 11. Evidence submission requirements

ส่งงานผ่าน private channel ตาม [Final project evidence](../../assessments/final-project-brief.md#evidence-and-handover) ใช้ [Incident report](../../templates/incident-report.md), [Lab report](../../templates/lab-report.md) และ [Weekly review](../../templates/weekly-review.md) วันที่ 30 ข้อสอบและเฉลยอยู่กับผู้สอน

**Cleanup/recovery** ให้ผู้สอนตรวจ evidence ก่อนลบหรือหยุดงาน ส่งต่อ approved desired state ให้ชัด ถ้าให้คงเว็บไว้เพื่อ review ให้บันทึกสถานะนั้น หยุดเฉพาะ training schedule/container และคืนเฉพาะ config/rules ของรอบตนตาม M09/M10 การลบ archive, restored copy หรือ content เป็น **อาจทำลายข้อมูล** ต้องเก็บหลักฐานและ recovery checkpoint แล้วตรวจ path ก่อน rm -i ทีละรายการ ห้ามล้างทั้ง VM หรือใช้ prune/crontab -r เพื่อ cleanup

หาก recovery ไม่สำเร็จ ให้คง console แจ้งผู้สอน เก็บ read-only evidence และใช้ rollback ที่อนุมัติ ตรวจใหม่ทั้ง SSH และ HTTP ก่อนจบงาน รายงานขั้นที่ยังไม่ได้ทำเป็น NOT_RUN และสิ่งที่ยังยืนยันไม่ได้เป็น NOT_VERIFIED
