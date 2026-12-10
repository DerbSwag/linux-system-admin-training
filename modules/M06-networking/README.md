# M06 Linux Networking

## 1. Learning objectives

อธิบาย address/prefix, interface, route และ DNS ได้ ตรวจ TCP listener กับ HTTP response โดยแยกแต่ละ layer เลือก read-only tests ก่อนแก้ค่า ตรวจ Netplan ใน sandbox และวางแผน apply/rollback ผ่าน console กับผู้สอนได้

## 2. Prerequisites

ผ่าน [M05](../M05-systemd-logging/README.md) ใช้ isolated Ubuntu VM ผู้สอนจัด ip, ping, ss, curl, dig, python3 และ netplan ไว้แล้ว หากขาดให้รายงานและขออนุมัติตาม M04 ผู้สอนให้เฉพาะ lab endpoints/resolver และ controlled egress ที่อนุญาต ไม่มีการสแกน subnet

ทุก command block เป็น **Ubuntu Bash** ก่อนเปลี่ยน network ของ VM ต้องมีผู้สอนอนุมัติ VMID, console ที่เข้าได้จริง, snapshot/recovery checkpoint และสำเนา configuration เดิมไว้แบบส่วนตัว อ่าน [Safety](../../docs/lab-safety.md)

## 3. Estimated learning time

วัน 15 ใช้ 150 นาที address/subnet/routes 40 · read-only discovery 50 · local listener 40 · evidence 20 วัน 16 ใช้ 150 นาที DNS/TCP/HTTP 40 · independent diagnosis 65 · hints/review 25 · evidence 20 วัน 17 ใช้ 150 นาที Netplan sandbox 45 · supervised change/recovery 60 · verification 25 · report 20

## 4. Theory

IPv4 มี 32 bits เขียนเป็นสี่ octets Prefix length เช่น /24 ระบุ bits ของ network เหลือ 8 bits สำหรับ host portion ปกติ subnet แบบนี้มี 256 addresses และ conventionally 254 host addressesเมื่อหัก network/broadcast กฎนี้ใช้กับทุก prefix ไม่ได้ เช่น /31 และ /32 IPv6 มี 128 bits และต้องพิจารณาเส้นทาง/นโยบาย IPv6 แยก

Interface ต้องมีสถานะและ address ที่เหมาะสม Route เลือกเส้นทางโดย longest-prefix match ก่อน default route Gateway ต้องเข้าถึงได้ตาม configuration ของ lab การ ping ไม่ผ่านอาจเกิดจาก ICMP policy ขณะที่ TCP ยังใช้ได้

DNS แปลงชื่อเป็นข้อมูล เช่น A/AAAA dig ตรวจ DNS โดยตรง ส่วนโปรแกรมทั่วไปอาจใช้ NSS, hosts file และ cache จึงเทียบ getent hosts กับ dig เมื่อผลต่างกัน TCP listener ที่ ss เห็นเพียงยืนยันว่ามี process ฟัง port ขอบเขตการเข้าถึงยังขึ้นกับ bind address, routes และ firewall HTTP status บอกผลชั้น application เช่น 404 อาจยืนยันว่าเชื่อม HTTP ได้ แต่ path ที่ร้องขอไม่มี

Netplan แปลง YAML เป็น configuration ของ renderer เช่น systemd-networkd ไฟล์หลายไฟล์อาจ merge กัน Syntax ถูกยังไม่รับประกัน address/routes ถูกตามนโยบาย ห้ามเดาชื่อ interface หรือแทนที่ไฟล์ที่ cloud-init/instructor จัดการโดยไม่ตรวจผู้ควบคุม configuration

## 5. Command reference

| Syntax | หน้าที่/options/สิทธิ์ | ผลที่คาด |
|---|---|---|
| ip -br addr · ip -br link | อ่าน address/link แบบย่อ · non-root | interface, state และ addresses ของ lab เก็บส่วนตัว |
| ip route · ip -6 route | อ่าน IPv4/IPv6 route · non-root | subnet/default routes อาจไม่มี default ใน isolated lab |
| ping -c 3 HOST | -c จำกัดสาม probes · non-root | replies/loss ตามนโยบาย ไม่ยืนยัน TCP |
| ss -lnt · ss -lntp | listening TCP, numeric, process · non-root | listener กับ bind address บาง process details ต้องสิทธิ์เพิ่ม |
| curl -I --connect-timeout 3 --max-time 5 URL | HEAD และจำกัด connect/total time · non-root | headers/status หรือ transport error บาง server ไม่รองรับ HEAD |
| dig HOST A · getent hosts HOST | DNS query เทียบ NSS lookup · non-root | อ่าน DNS status/answer เทียบ application resolution |
| python3 -m http.server 8086 --bind 127.0.0.1 --directory PATH | local synthetic HTTP server · non-root | ฟังเฉพาะ loopback TCP 8086 |
| netplan generate --root-dir PATH | แปลง YAML ภายใน root ที่ระบุ · sandbox non-root | syntax/dependency diagnostics และ generated files ใน sandbox |
| sudo netplan generate | validate/generate configuration จริง · ผู้สอนอนุมัติ | สำเร็จก่อนลองใช้ แต่ยังต้องตรวจ behavior |
| sudo netplan try --timeout 120 | ทดลอง configuration พร้อม confirmation deadline · ผู้สอนอนุมัติและมี console | ต้องยืนยันเมื่อ tests ผ่าน หรือรอ rollback พร้อมตรวจจริง |

อ่าน man ip, ss, ping, curl, dig, netplan และ netplan-generate ตามเวอร์ชัน guest [Netplan generate](https://netplan.readthedocs.io/en/stable/netplan-generate/) · [Netplan try และข้อจำกัด rollback](https://netplan.readthedocs.io/en/stable/netplan-try/)

## 6. Guided exercises

ทำนายสิ่งที่แต่ละ layer พิสูจน์ได้ก่อนตรวจ หลีกเลี่ยงการส่ง raw addresses และ routing table ใน public evidence

### วัน 15 · Inventory และ local HTTP

```bash
ip -br link
ip -br addr
ip route
ip -6 route
ss -lnt
```

คาดว่าพบ loopback กับ training interface ตรวจ prefix ของ address กับ route ของ subnet แล้วอธิบายว่า default route จำเป็นต่อปลายทางที่เลือกหรือไม่ ให้ผู้สอนยืนยันชื่อ interface และ endpoint aliases

สร้าง directory ใหม่ หากชื่อมีอยู่แล้วให้หยุดทบทวนก่อนเขียนไฟล์ ตรวจ 8086 ว่ายังว่างจาก ss แล้วเปิด server ใน terminal A

```bash
mkdir "$HOME/linux-training/M06"
mkdir "$HOME/linux-training/M06/http"
printf 'synthetic M06 response\n' > "$HOME/linux-training/M06/http/index.html"
python3 -m http.server 8086 --bind 127.0.0.1 --directory "$HOME/linux-training/M06/http"
```

จาก Ubuntu terminal B ตรวจ

```bash
ss -lnt
curl --connect-timeout 3 --max-time 5 http://127.0.0.1:8086/
curl -I --connect-timeout 3 --max-time 5 http://127.0.0.1:8086/missing
http_rc=$?
printf 'curl exit=%s\n' "$http_rc"
```

คาดว่า / ได้ synthetic body และ /missing ได้ HTTP 404 แต่ curl ที่ไม่ใช้ --fail อาจ exit 0 เพราะทำ HTTP transaction ได้ อธิบาย bind loopback ว่า Windows ติดต่อ port นี้บน VM address โดยตรงไม่ได้

### วัน 16 · Controlled endpoint tests

ผู้สอนระบุ hostname ของ synthetic service ที่อนุญาตใน private channel ก่อน input ทุกครั้ง ห้ามใช้ชื่อ production

```bash
read -r -p 'Approved lab hostname: ' lab_host
if test -n "$lab_host"; then
    getent hosts "$lab_host"
    dig "$lab_host" A
    ping -c 3 "$lab_host"
else
    printf 'No endpoint selected; stop\n'
fi
```

อ่าน DNS status เช่น NOERROR/NXDOMAIN และ answer แยกจาก exit code ของ dig หาก ping ถูกปฏิเสธให้เทียบกับ TCP/HTTP endpoint ที่ผู้สอนอนุญาตด้วย curl ที่มี timeout รายงานว่า layer ใดผ่านแล้วและ layer ใดยังไม่ยืนยัน

### วัน 17 · Netplan sandbox ก่อน configuration จริง

สร้าง YAML root ใต้ workspace โดยไม่ใช้ sudo ไฟล์ตัวอย่างใช้ชื่อ interface สังเคราะห์และ DHCP การ generate นี้ไม่ apply บน VM

```bash
cd "$HOME/linux-training/M06"
mkdir -p netplan-root/etc/netplan
cp -i "$HOME/linux-system-admin-training/modules/M06-networking/exercises/10-training-demo.yaml" netplan-root/etc/netplan/
chmod 600 netplan-root/etc/netplan/10-training-demo.yaml
netplan generate --root-dir "$HOME/linux-training/M06/netplan-root"
netplan_rc=$?
printf 'sandbox generate exit=%s\n' "$netplan_rc"
```

หาก version/permissions ไม่รองรับ sandbox ให้หยุดและตรวจคู่มือกับผู้สอน ห้ามตัด --root-dir ออกเพื่อให้คำสั่งผ่าน ทดลอง indentation ผิดเฉพาะสำเนา sandbox แล้วพิสูจน์ nonzero จากนั้นคืน fixture และตรวจผ่านอีกครั้ง

**Supervised network change · อาจทำให้ขาดการเชื่อมต่อ**

1. ผู้สอนตรวจ VMID, console, snapshot และ backup ของไฟล์จริง รวมถึง source ที่จัดการ config อยู่ บันทึก address/routes เดิมแบบส่วนตัว
2. ผู้สอนกำหนดการเปลี่ยนเล็กหนึ่งอย่างบน training interface เช่นค่า DHCP/DNS ที่ lab อนุมัติ ผู้เรียนอธิบาย desired state ก่อนแก้ ไม่นำชื่อ labdemo0 จาก sandbox ไปแทน interface จริง
3. ผ่าน console ให้ผู้สอนตรวจ diff และรัน sudo netplan generate ก่อน หาก error หยุดและคืนไฟล์เดิม
4. เมื่อผ่านจึงใช้ sudo netplan try --timeout 120 จาก console เปิดการทดสอบ SSH ใหม่จาก Windows พร้อมตรวจ address, route, DNS และ approved HTTP endpoint หากทุกอย่างตรงจึงยืนยันในเวลาที่กำหนด
5. ถ้าไม่ผ่านให้ปล่อย timeout แต่ต้องตรวจว่าค่าถูกย้อนจริง Netplan try มีข้อจำกัดในการย้อนบางกรณี ให้ผู้สอนคืนไฟล์ที่ backup และ validate/generate/apply จาก console ตามแผน recovery ที่เตรียมไว้ ก่อน reconnect ห้าม reboot จนตรวจ configuration บนดิสก์ตรงกับ baseline หรือ desired state ที่ยืนยันแล้ว

## 7. Independent exercises

ทำ [Layered diagnosis](exercises/lab.md) และเขียน recovery plan ก่อนการเปลี่ยน network จริง หากยังไม่มีอนุมัติให้รายงานขั้น supervised apply เป็น NOT_RUN และทำ sandbox ต่อ

## 8. Troubleshooting scenarios

**ชื่อใช้ไม่ได้แต่ endpoint แบบ address ใช้ได้**

1. เทียบ transport กับ resolution โดยรักษา port/protocol ให้เหมือนกัน
2. อ่าน dig status/answer เทียบกับ getent และ resolver ที่ผู้สอนระบุ
3. ตรวจ network/DNS configuration ที่เกี่ยวข้องแบบอ่านอย่างเดียว และเสนอการแก้กับผู้สอนก่อนใช้

**Netplan ผ่าน syntax แต่ SSH ใหม่เข้าไม่ได้**

1. ใช้ console ตรวจ identity และ address หลังเปลี่ยน
2. เทียบ subnet, route, DNS และ firewall กับ checkpoint เดิม
3. ตรวจผล rollback และไฟล์บนดิสก์ คืน backup จาก console แล้ว validate ก่อน apply ตามแผนผู้สอน

## 9. Validation checklist

- [ ] แปล prefix และเลือก route ของ approved endpoint ได้
- [ ] แยก DNS, ICMP, TCP และ HTTP พร้อมข้อจำกัด
- [ ] ทดสอบ local HTTP ทั้ง response ปกติและ missing path
- [ ] Sandbox YAML ผ่านและสร้าง failure ได้เฉพาะสำเนา
- [ ] มี console/checkpoint ก่อน supervised change และทดสอบ connection ใหม่หลัง recovery

## 10. Knowledge assessment

1. /24 เหลือ host bits กี่ bits และทำไมสูตร host count จึงใช้กับ /31 แบบเดียวกันไม่ได้
2. Ping ไม่ผ่านแต่ HTTP ใช้ได้สรุปอย่างไร
3. HTTP 404 ต่างจาก connection refused และ DNS failure อย่างไร
4. เหตุใด syntax validation จึงยังไม่ยืนยัน network readiness
5. ทำไมต้องตรวจทั้ง current state กับไฟล์บนดิสก์หลัง netplan try timeout

## 11. Evidence submission requirements

ส่ง [Lab report](../../templates/lab-report.md) ส่วนตัวโดยใช้ endpoint aliases ระบุ prediction, observed layer, status/exit code และวิธียืนยันผล ห้ามแนบ actual addresses/routes หรือ resolver details แบบสาธารณะ

**Cleanup/recovery** กด Ctrl+C ใน terminal A ของ server ฝึก ตรวจ ss ว่า 8086 หายและ curl ใหม่เชื่อมไม่ได้ ปิดเฉพาะ process ที่สร้างใน lab คืน sandbox YAML จาก fixture และเก็บงานเพื่อ review ผู้สอนยืนยัน config จริงหลัง recovery ก่อนปิด console การลบสำเนา sandbox เป็น **อาจทำลายข้อมูล** ตรวจ absolute path ว่าอยู่ใต้ M06 แล้วลบเฉพาะไฟล์ฝึกหลังตรวจรับ
