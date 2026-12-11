# Training Roadmap

30 วันเรียน · 6 สัปดาห์ · สัปดาห์ละ 5 วัน · ประมาณ 2–3 ชั่วโมงต่อวัน มี M00–M11 ครบเป็น draft ครอบคลุมวันที่ 1–30 ตามตาราง สถานะ runtime validation และ beginner walkthrough ยังเป็น NOT_RUN

| วัน | สัปดาห์ | Module | งานฝึกและหลักฐาน |
|---|---|---|---|
| 1 | 1 | M00 Lab Setup and Virtual Machines | ทำ pre-test ตรวจ VM จาก console และจดผล preflight |
| 2 | 1 | M00 | ตรวจ host fingerprint ใช้ Windows SSH, VS Code และทดสอบ snapshot/restore ด้วยไฟล์จำลอง |
| 3 | 1 | M01 Linux Fundamentals | ใช้ shell, path, man pages และฝึก Nano กับ Vim บนไฟล์ทดสอบ |
| 4 | 1 | M01 | อ่านและกรอง log จำลองด้วย less, grep, pipe และ redirection |
| 5 | 1 | M01 | ทำโจทย์ log แบบอิสระและใช้ Git ฝึกอ่าน status, diff และ history ใน scratch repository |
| 6 | 2 | M02 Filesystem and Permissions | สำรวจ filesystem และเปรียบเทียบ symlink กับไฟล์จริง |
| 7 | 2 | M02 | ปรับ ownership และ permissions พร้อมพิสูจน์สิทธิ์ด้วยบัญชีจำลอง |
| 8 | 2 | M03 User and Group Management | จัดการผู้ใช้และกลุ่ม ตรวจด้วย id และ getent |
| 9 | 2 | M03 | ทดสอบ shared directory ด้วยบัญชีที่ได้รับและไม่ได้รับสิทธิ์ |
| 10 | 2 | M04 Package and Process Management | อ่าน package metadata และติดตั้งจากแหล่งที่ lab อนุญาต |
| 11 | 3 | M04 | ระบุ PID และ resource usage ก่อนหยุด process ของผู้เรียน |
| 12 | 3 | M05 Systemd and Logging | อ่าน unit state และทดสอบ service lifecycle |
| 13 | 3 | M05 | สร้าง service จำลองและกรอง journal ตาม unit และเวลา |
| 14 | 3 | M05 | วินิจฉัย service ที่เริ่มไม่ได้และยืนยัน recovery |
| 15 | 3 | M06 Linux Networking | อ่าน interface, address และ route ภายใน lab |
| 16 | 4 | M06 | แยกปัญหา DNS, TCP และ HTTP จากผลตรวจใน lab |
| 17 | 4 | M06 | แก้ network configuration ตามโจทย์และตรวจจาก console กับ Windows |
| 18 | 4 | M07 SSH and Basic Security | ทดลอง key authentication และตรวจ SSH host identity |
| 19 | 4 | M07 | จำกัดการเข้าถึงและทดสอบทั้งกรณีอนุญาตและปฏิเสธ |
| 20 | 4 | M08 Storage, Backup and Restore | ตรวจพื้นที่และฝึก mount บน loopback image ที่จำกัดขนาด |
| 21 | 5 | M08 | สำรองไฟล์สังเคราะห์และบันทึก checksum |
| 22 | 5 | M08 | Restore ไปยัง directory แยก ตรวจเนื้อหาและ permissions |
| 23 | 5 | M09 Bash Scripting and Automation | ทดลอง quoting, arguments และ exit status |
| 24 | 5 | M09 | เขียน health-check script และทดสอบผลปกติกับข้อผิดพลาด |
| 25 | 5 | M09 | ตั้งเวลาให้ script ทำงานและตรวจผลจาก logs |
| 26 | 6 | M10 Nginx and Docker Fundamentals | เปิด static site ตรวจ Nginx configuration, HTTP และ logs |
| 27 | 6 | M10 | รัน container จาก image ที่เตรียมไว้ ตรวจ lifecycle และ port บน loopback |
| 28 | 6 | M11 Troubleshooting and Final Project | รับ incident ticket ตั้งสมมติฐานและเก็บหลักฐาน |
| 29 | 6 | M11 | ส่งมอบ Nginx service ใน lab พร้อม health check และผล restore |
| 30 | 6 | M11 | สาธิตแก้โจทย์ที่เปลี่ยนเงื่อนไข ยืนยัน recovery และส่ง incident report กับ handover |

ทำ [Weekly review](templates/weekly-review.md) หลังวันที่ 5, 10, 15, 20, 25 และ 30 ใช้ [AI usage policy](docs/ai-usage-policy.md) และ [Learning method](docs/learning-method.md) ตั้งแต่ M00


## LINUX-TRAINING-002 · เนื้อหาที่เพิ่ม

เพิ่ม M01–M04 ตามวันที่ 3–11 ทุก module ใช้รูปแบบ 11 หัวข้อ มี guided/independent labs, คำใบ้สามระดับและ cleanup/recovery โดย M01 มี synthetic log fixture ส่วน M02 ตรวจ allowed/denied access ด้วย non-root, M03 ใช้ synthetic accounts และ M04 จำกัดที่ approved packages กับ learner-owned processes README เพิ่ม navigation ตามเนื้อหาที่มีจริง

## Validation status · LINUX-TRAINING-002

Ubuntu runtime validation เป็น NOT_RUN ต้องใช้ VM ที่เจ้าของยืนยันก่อนทดสอบ สถานะ draft ของทุกบทเรียนยังรอการ walkthrough กับผู้เริ่มต้น การตรวจ static ครอบคลุม Markdown, relative links, UTF-8/LF, Bash syntax, module sections, days/time, fixture safety, rubric และ scope ผล static ผ่าน inventory 35 ไฟล์ (เพิ่ม 9 แก้ 2), Markdown 29 ไฟล์, relative links/anchors 80 รายการ, UTF-8/LF ทุกไฟล์ และ Bash syntax ของ 25 code blocks กับ preflight เดิม ทุก module มีครบ 11 หัวข้อและจัดเวลา 150 นาทีต่อวัน Rubric เดิมรวม 100 คะแนนไม่เปลี่ยน Synthetic fixture ผ่าน schema และ sensitive-data review ไม่พบ patterns ที่ตรวจ Git diff และ safety/cleanup ผ่านการ review

ShellCheck เป็น NOT_RUN เพราะไม่พบเครื่องมือ Simulated validation เป็น NOT_RUN ส่วน Windows Git Bash ใช้ตรวจ syntax เท่านั้น Ubuntu runtime และ beginner walkthrough เป็น NOT_RUN รอ VM authorization และต้องตรวจ expected outputs กับเวลาที่ใช้จริงก่อนถือว่า runtime-ready


## LINUX-TRAINING-003 · เนื้อหาที่เพิ่ม

เพิ่ม M05–M08 สำหรับวันที่ 12–22 วันละประมาณ 150 นาที ทุก module มี 11 หัวข้อ guided/independent exercises, progressive hints และ cleanup/recovery M05 มี synthetic systemd unit/script, M06 มี sandbox Netplan YAML, M07 มี validation-only sshd config และ M08 ใช้ regular loopback image ขนาด 64 MiB พร้อม archive/content verification แยกกัน README เพิ่ม navigation ตามเนื้อหาที่มีจริง

ก่อนเปลี่ยนระบบต้องให้ผู้สอนอนุมัติ Networking/SSH ต้องมี console และ recovery checkpoint Storage format จำกัดเฉพาะ regular image ที่ตรวจ type/size แล้ว Instructor solutions และหลักฐานผู้เรียนอยู่ใน private channels

## Validation status · LINUX-TRAINING-003

Ubuntu runtime, service/Netplan/sshd semantic validation และ beginner walkthrough เป็น NOT_RUN รอ VM identity และ authorization ผล Windows Bash syntax ไม่ยืนยัน Linux runtime readiness ผล static ผ่าน inventory 47 ไฟล์ (เพิ่ม 12 แก้ 2 จาก baseline M01–M04), Markdown 37 ไฟล์ และ relative links/anchors 105 รายการ ทุกไฟล์เป็น UTF-8 ไม่มี BOM และใช้ LF Bash syntax ผ่าน 49 fenced blocks กับ shell scripts 2 ไฟล์ ส่วน PowerShell AST syntax ผ่าน 3 blocks YAML fixture ผ่าน parser/schema ด้วย PyYAML ที่มีอยู่ Unit และ sshd fixtures ผ่านการตรวจโครงสร้างใน source ทุก module ครบ 11 หัวข้อ ครอบคลุมวัน 12–22 วันละ 150 นาที และ rubric เดิมรวม 100 คะแนน

Safety/recovery และ diff review ครอบคลุม synthetic service, Netplan sandbox, console checkpoints, key privacy, UFW source scope และ bounded image/restore checks Sensitive-data scan ไม่พบ patterns ที่ตรวจและ IPv4 literal มีเฉพาะ loopback ไม่มี instructor-only answers ในไฟล์ใหม่ ShellCheck และ simulated validation เป็น NOT_RUN ไม่มีการติดตั้งเครื่องมือหรือแก้ infrastructure การทดสอบ service, Netplan, sshd, UFW, mount/restore จริง และเวลาเรียนจริงยังรอ Ubuntu VM ที่อนุมัติ


## LINUX-TRAINING-004 · เนื้อหาที่เพิ่ม

เพิ่ม M09–M11 ครอบคลุมวันที่ 23–30 วันละ 150 นาที พร้อม guided/independent labs, progressive hints และ cleanup M09 มี read-only system-info/health-check scripts, argument validation, exit codes และ user cron ที่มี bounded logging M10 มี synthetic site และ loopback Nginx config พร้อม controlled recovery, approved Docker image/digest, resource/log limits และ privilege warning M11 รวม investigation, service delivery, checksum-verified restore, changed-condition assessment และ private handover

เพิ่ม student-facing final-project brief ใช้ rubric เดิม 100 คะแนน ผ่าน 70/100 พร้อม Safety PASS Update README navigation และ Skills checklist ให้ตรงกับเนื้อหาจริง หลักสูตร M00–M11 ครบ 30 วันเป็น draft โดยไม่มีการเพิ่ม platform นอกขอบเขต

## Validation status · LINUX-TRAINING-004

Static validation ผ่าน inventory 58 ไฟล์ (เพิ่ม 11 แก้ 3 จาก baseline M05–M08), Markdown 44 ไฟล์ และ relative links/anchors 152 รายการ ทุกไฟล์เป็น UTF-8 ไม่มี BOM และ LF ตรวจ Bash syntax ผ่าน 64 fenced blocks กับ shell scripts 4 ไฟล์ และ PowerShell AST syntax ผ่าน 7 blocks ตรวจครบ M00–M11 ทั้ง 12 modules มี 11 หัวข้อตามมาตรฐานและ roadmap วันที่ 1–30 รูปแบบ rubric/final brief ตรงกันที่ 100 คะแนนและผ่าน 70/100 พร้อม Safety PASS

Non-destructive simulated validation ผ่าน 27 กรณีใน Windows Git Bash โดยใช้ exported functions แทน date/systemctl/df/nproc/free/awk/command ตามกรณี ครอบคลุม health-check 22 cases และ system-info 5 cases รวม normal, threshold boundary, failure, malformed output, command nonzero ที่ยังพิมพ์ตัวเลข, missing tool, invalid arguments และ exit precedence ไม่ได้ query service หรือเปลี่ยน schedule จริง

Sensitive-data/synthetic fixture, read-only script scope, loopback Nginx config, Docker privilege/resource limits, recovery และ diff review ผ่านตรวจ ShellCheck เป็น NOT_RUN เพราะไม่มีเครื่องมือ Cron entry ตรวจได้เฉพาะรูปแบบ static ยังไม่ได้ติดตั้ง schedule Ubuntu runtime, Nginx/Docker deployment, cron scheduling และ beginner walkthrough เป็น NOT_RUN รอ VM authorization ผล Windows Bash syntax/simulated command outputs ไม่ยืนยัน service recovery บน Ubuntu


## LINUX-TRAINING-005B · Remediation Implemented

M07 แก้การ append ที่อาจรวม key สองบรรทัด โดย validate Ed25519 public input, ยืนยัน fingerprint กับผู้สอน, ตรวจ duplicate ผ่าน SHA-256 fingerprint ที่ OpenSSH อ่าน และเตรียม bytes เดิมพร้อม newline separator ใน temporary file ก่อนแทน authorized_keys รักษา owner โดยรับเฉพาะไฟล์ของผู้รัน คง group เดิมและใช้ modes 700/600 ข้อมูลเดิมไม่ถูกเขียนทับเมื่อ validation/staging/publish ล้มเหลว ไม่มี private-key copy

M08 ย้าย conflict checks ก่อนสร้าง archive/manifest ตรวจ legacy artifacts และ verified-set ที่มีอยู่แล้ว สร้าง evidence สามไฟล์ใน staging directory และ publish เป็น backup/verified-set หลังสร้างและตรวจสำเร็จครบ Restore paths ใช้ expected-content.sha256 เดิมในชุดนั้น ไม่มีการ regenerate expected checksums ระหว่าง verify ชุดเดิมไม่ถูกทับเมื่อ retry หรือ operation fail

Regression ด้วย disposable synthetic files ผ่าน 26 กรณี ครอบคลุม missing/empty/no-newline authorized_keys, duplicate/repeat/restricted keys, comment handling, invalid/private-shaped input, staging/write failures และ backup normal/conflict/repeat/operation failures พร้อม checksum-verified restore Existing read-only health-check/system-info simulations ผ่านซ้ำ 27 กรณี รวม 53 checks การทดสอบเกิดใน Windows Git Bash และใช้ public key bytes สังเคราะห์ ไม่มี private key ที่ใช้งานได้ ไม่มีการแตะ .ssh จริงหรือ VM

Ownership IDs ที่ host รายงานคงเดิมใน regression แต่ POSIX ownership/mode semantics, OpenSSH login และ backup บน mounted Ubuntu image ยังเป็น NOT_VERIFIED/NOT_RUN รอ Ubuntu VM ที่อนุมัติ Static validation ผ่าน 58 ไฟล์ UTF-8/LF, Markdown 44 ไฟล์, relative links/anchors 152 รายการ และ Bash syntax 65 blocks กับ shell scripts 4 ไฟล์ PowerShell AST syntax ผ่าน 7 blocks ตรวจครบ 12 modules × 11 หัวข้อ, 30 วัน, rubric เดิม 100 คะแนนและผ่าน 70/100 พร้อม Safety PASS ShellCheck เป็น NOT_RUN เพราะไม่มีเครื่องมือ ไม่มีการเพิ่ม module เปลี่ยน rubric หรือขยายตาราง 30 วัน
