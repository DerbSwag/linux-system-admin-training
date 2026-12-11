# Linux System Administrator Training

หลักสูตรสำหรับ IT interns ที่เริ่มใช้ Linux ฝึกตั้งค่า VM ดูแลไฟล์ ผู้ใช้ process และ service แล้วใช้ logs วินิจฉัยและกู้คืน ก่อนเริ่ม Bash automation, Nginx และ Docker

เรียน 30 วันใน 6 สัปดาห์ วันละประมาณ 2–3 ชั่วโมง เส้นทางหลักใช้ Windows, SSH และ VS Code กับ Ubuntu Server 24.04 LTS บน Proxmox VE หนึ่ง VM ต่อผู้เรียน สเปกตั้งต้น 2 vCPU, RAM 2 GB, ดิสก์ 25 GB และ isolated training network ที่ควบคุม egress รอยืนยันด้วยการทดสอบ VM จริง

## เริ่มเรียน

1. อ่าน [Lab safety](docs/lab-safety.md) และทำ [Pre-test](assessments/pre-test.md)
2. อ่าน [วิธีเรียน](docs/learning-method.md) และเริ่ม [M00 Lab Setup](modules/M00-lab-setup/README.md)
3. ใช้ [Training roadmap](TRAINING_ROADMAP.md), [Skills checklist](SKILLS_CHECKLIST.md) และ [Command reference](docs/linux-command-reference.md) ติดตามความก้าวหน้า
4. อ่าน [วิธีประเมินและส่งหลักฐาน](assessments/README.md) แล้วส่งงานผ่านช่องทางส่วนตัวที่ผู้สอนกำหนด

## สถานะหลักสูตร

ชุดนี้มีคู่มือ lab, บทเรียน M00, Bash preflight แบบอ่านอย่างเดียว, เกณฑ์การประเมิน และแบบฟอร์มส่งงาน Roadmap ระบุแผนตั้งแต่ M00 ถึง M11 โดย M00–M11 ครบเป็น draft สำหรับวันที่ 1–30 รอทดสอบบน Ubuntu VM และ beginner walkthrough

## บทเรียน Days 1–30

| วัน | บทเรียน | งานฝึก |
|---|---|---|
| 1–2 | [M00 Lab Setup](modules/M00-lab-setup/README.md) | VM, SSH, safety และ snapshot rehearsal |
| 3–5 | [M01 Linux Fundamentals](modules/M01-linux-fundamentals/README.md) | path, text tools, synthetic log analysis, editors และ Git scratch repo |
| 6–7 | [M02 Filesystem and Permissions](modules/M02-filesystem-permissions/README.md) | links, modes, umask และ allowed/denied access |
| 8–9 | [M03 User and Group Management](modules/M03-user-management/README.md) | บัญชีสังเคราะห์และ shared directory ภายใต้การอนุมัติ |
| 10–11 | [M04 Package and Process Management](modules/M04-package-process/README.md) | approved package และ process ที่สร้างเอง |
| 12–14 | [M05 Systemd and Logging](modules/M05-systemd-logging/README.md) | synthetic service, journal และ recovery |
| 15–17 | [M06 Linux Networking](modules/M06-networking/README.md) | layered troubleshooting และ Netplan sandbox/console recovery |
| 18–19 | [M07 SSH and Basic Security](modules/M07-ssh-security/README.md) | host trust, key-only login, SSH/UFW validation และ recovery |
| 20–22 | [M08 Storage, Backup and Restore](modules/M08-storage-backup/README.md) | bounded loopback image และ verified restore |
| 23–25 | [M09 Bash Scripting and Automation](modules/M09-bash-automation/README.md) | read-only scripts, error handling, health checks และ user cron |
| 26–27 | [M10 Nginx and Docker Fundamentals](modules/M10-web-docker/README.md) | synthetic website, config/recovery และ bounded loopback container |
| 28–30 | [M11 Troubleshooting and Final Project](modules/M11-final-project/README.md) | incident investigation, delivery, verified restore และ handover |

ใช้ Ubuntu Bash ตาม label ในบทเรียน เก็บหลักฐานแบบส่วนตัว ทุก module มีโจทย์อิสระ คำใบ้สามระดับและ recovery instructions ดูสถานะการตรวจใน [Roadmap](TRAINING_ROADMAP.md)

## Final project

ใช้ [Final project brief](assessments/final-project-brief.md) และ [Rubric](assessments/rubric.md) เดิม รวม 100 คะแนน ผ่านที่ 70/100 พร้อม Safety PASS ส่งหลักฐานส่วนตัวและเก็บ instructor-only answers แยกจาก repository สถานะ static/simulated/runtime บันทึกใน Roadmap

## สิทธิ์การใช้งาน

เอกสารใช้ [CC BY 4.0](LICENSE) ส่วน software และ executable scripts ใช้ [MIT](LICENSE-CODE) ดู [แนวทางร่วมแก้ไข](CONTRIBUTING.md) และ [ช่องทางรายงานปัญหาความปลอดภัย](SECURITY.md)

## License scope

เอกสารอธิบาย บทเรียน โจทย์ และ templates ใช้ CC BY 4.0 ส่วน scripts, software, code examples และ configuration examples รวมถึงตัวอย่างใน Markdown ใช้ MIT ตาม LICENSE-CODE ส่วนสื่อภายนอกให้ดูสิทธิ์ของแหล่งต้นทาง
