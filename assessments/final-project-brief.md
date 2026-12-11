# Final Project Brief

## Mission and environment

ดูแล isolated Ubuntu Server 24.04 LTS training VM ที่ให้บริการเว็บไซต์สังเคราะห์ตาม [M11](../modules/M11-final-project/README.md) ใช้เครื่องที่ผู้สอนยืนยันเท่านั้น เก็บ site บน loopback และ approved SSH management path เนื้อหาทั้งหมดไม่เกิน 1 MiB ไม่มีข้อมูลบริษัท credentials หรือ production access

โครงการรวมทักษะ M00–M10 โดยใช้สิ่งที่มีอยู่ ไม่เพิ่ม platform ใหม่ ผู้สอนยืนยัน package/source, VM console และ recovery checkpoints ก่อน privileged changes หาก environment ยังไม่พร้อมต้องรายงาน NOT_RUN ตามจริง

## Schedule and expected delivery

| วัน | งาน | หลักฐานที่ต้องส่ง |
|---|---|---|
| 28 | รับ incident ticket, กำหนด scope, เก็บ read-only evidence และตั้ง hypotheses | Timeline, observation/hypothesis แยกกัน และ diagnostic/change plan |
| 29 | Approved website delivery, health checks, backup และ restore ไปที่ว่างแยก | Service/HTTP/release evidence, script/test matrix, archive/content checksums และ modes/ownership |
| 30 | Instructor-selected diagnosis/recovery และ changed-condition demonstration | Incident report, new verification evidence และ handover ฉบับส่งมอบ |

ใช้ประมาณ 150 นาทีต่อวัน ผู้สอนแจ้ง scenario/expected release และเงื่อนไขที่เปลี่ยนแบบส่วนตัว การตอบ assessment ต้องทำเองตาม [AI usage policy](../docs/ai-usage-policy.md)

## Evidence and handover

ส่งผ่าน private submission channel ที่ผู้สอนกำหนด ใช้ learner/VM/endpoint aliases และตัดข้อมูลระบุตัวตนออก หลักฐานต้องระบุเวลา คำสั่งพร้อม options ผลคาด ผลจริง exit/status และคำอธิบายด้วยตนเอง ครอบคลุมรายการต่อไปนี้

- **Inspection and access** ยืนยัน VM/resources, non-root identity, file/parent permissions, service state และ SSH host/key verification จาก session ใหม่
- **Networking and web** อธิบาย interface/route/resolution/TCP/HTTP ของ approved endpoints ด้วยหลักฐานที่ตรง scope ตรวจ Nginx config ก่อน reload แล้วตรวจ status/body/release และ log timestamps ใหม่
- **Automation** ส่ง Bash script ที่ทำเอง ตรวจ syntax และ argument validation พร้อม normal/warning/failure/query-error cases แยก manual, simulated และ cron evidence ที่เคยฝึก หากใช้ cron ต้องพิสูจน์ cleanup เฉพาะ schedule ของตน
- **Backup and restore** สร้าง expected content manifest ก่อน backup, archive checksum หลัง backup สำเร็จ ตรวจ stream/paths ก่อน extract ไป directory ว่าง แล้วพิสูจน์ content, modes, owner/group และการเปิดอ่านจริง
- **Incident and recovery** เลือก hypothesis จาก evidence ขออนุมัติก่อนเปลี่ยน ระบุ root cause ที่ยืนยันได้หรือข้อจำกัด ตรวจ outcome หลัง recovery และทำซ้ำเมื่อผู้สอนเปลี่ยนหนึ่งเงื่อนไข
- **Handover document** สร้างเอกสารส่วนตัวโดยมี service purpose/desired state, approved paths และ dependencies แบบ aliases, start/stop/validate/health commands พร้อมผลที่คาด, backup location alias และวิธี verified restore, incident/recovery timeline, cleanup/current state, known gaps และผู้รับผิดชอบรับช่วง

Docker evidence จาก M10 ใช้ยืนยัน image/container fundamentals ตาม rubric ได้ โดยไม่ต้องเพิ่ม container เข้า final website หากหลักฐานยังไม่ได้ทำให้ระบุช่องว่างและผู้สอนจัดการประเมินตาม rubric ห้ามสร้างหลักฐานย้อนหลัง

ใช้ [Lab report](../templates/lab-report.md), [Incident report](../templates/incident-report.md) และ [Weekly review](../templates/weekly-review.md) ประกอบ handover ผู้สอนตรวจพฤติกรรมลงมือจริงและอาจให้ทำซ้ำ ไม่มี requirement ให้ส่ง raw logs จำนวนมากหรือเฉลยใน public repository

## Scoring

ใช้ [approved rubric](rubric.md) ของหลักสูตร รวมคะแนนจากหลักฐานที่ผู้สอนตรวจได้ทั้งระหว่างเรียนและ final project ไม่มีคะแนนเพิ่มแยกอีกชุด

| หมวด | คะแนน |
|---|---:|
| Linux Fundamentals | 20 |
| System Administration | 20 |
| Networking and Security | 15 |
| Troubleshooting | 25 |
| Automation and Deployment | 10 |
| Documentation | 10 |
| **รวม** | **100** |

ผ่านเมื่อได้อย่างน้อย **70/100 และ Safety PASS** เกณฑ์ Safety ใช้ข้อที่ระบุใน rubric เดิม ผู้สอนต้องเห็นการยืนยันเป้าหมาย การใช้ข้อมูลสังเคราะห์ การขออนุมัติ/recovery checkpoint และพฤติกรรมหยุดเมื่อขอบเขตไม่ตรง การได้คะแนนถึง 70 ยังต้องผ่าน Safety ด้วย ถ้า evidence ไม่พอให้ระบุ NOT_VERIFIED หรือ NOT_RUN และประเมินเฉพาะสิ่งที่สาธิตได้

## Boundaries and recovery

ใช้เฉพาะ training VM, synthetic content/accounts, bounded storage และ loopback web ไม่มี public listeners, privileged containers, Docker socket mounts หรือการแก้ network/security เพื่อข้ามข้อจำกัด ก่อน destructive scenario ต้องมี instructor-approved snapshot/checkpoint และ console recovery พร้อมผู้รับผิดชอบ

หลังสอบส่งต่อ desired state ตามที่ผู้สอนอนุมัติ ตรวจว่า training schedules/containers ที่ต้องถอดถูก cleanup และงานเดิมยังอยู่ เก็บ backups/evidence จนตรวจรับ หากเป้าหมายไม่ตรงหรือ recovery ไม่ผ่านให้หยุด แจ้งผู้สอน และคงหลักฐานไว้ก่อน rollback ที่อนุมัติ
