# Contributing

เขียนภาษาไทยโดยคง English technical terminology ใช้ข้อมูลสังเคราะห์ที่สร้างเอง ยึด [Roadmap](TRAINING_ROADMAP.md) และรูปแบบ 11 หัวข้อใน [M00](modules/M00-lab-setup/README.md)

- ระบุหน้าที่, syntax, options, ผลคาดหมายและวิธียืนยันผลของคำสั่ง ระบุสิทธิ์ที่ต้องใช้และวิธีกู้คืนตาม [Lab safety](docs/lab-safety.md)
- กำหนดผลที่ต้องส่งใน independent exercise ให้ผู้เรียนเลือกคำสั่ง และจัดคำใบ้จากอาการไปยังหลักฐาน
- ตรวจ relative links และ Bash syntax พร้อมระบุ environment ที่ใช้ทดสอบและรายการที่ยังรอทดสอบ
- เก็บข้อมูลผู้เรียนและสื่อผู้สอนไว้ในช่องทางจำกัดสิทธิ์ ตรวจ diff ก่อนส่ง review
- เอกสารใช้ [CC BY 4.0](LICENSE) ส่วน software และ executable scripts ใช้ [MIT](LICENSE-CODE) ส่งเฉพาะงานที่มีสิทธิ์เผยแพร่ตาม license ที่เกี่ยวข้อง

ใช้ [PR template](.github/pull_request_template.md) สำหรับ workflow ที่เจ้าของอนุมัติ

## License scope

เอกสารอธิบาย บทเรียน โจทย์ และ templates ใช้ CC BY 4.0 ส่วน scripts, software, code examples และ configuration examples รวมถึงตัวอย่างใน Markdown ใช้ MIT ตาม LICENSE-CODE ส่วนสื่อภายนอกให้ดูสิทธิ์ของแหล่งต้นทาง
