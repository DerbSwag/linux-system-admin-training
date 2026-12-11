# M10 Nginx and Docker Fundamentals

## 1. Learning objectives

ส่งมอบ synthetic static site บน Nginx ตรวจ config ก่อน reload และแยก HTTP status จาก service state ได้ อ่าน access/error logs เพื่อกู้ controlled failure อธิบาย image/container lifecycle และรัน approved image ด้วย loopback-only port กับ resource limits พร้อมตรวจ cleanup

## 2. Prerequisites

ผ่าน [M09](../M09-bash-automation/README.md) ใช้ isolated Ubuntu training VM บัญชี non-root ผู้สอนอนุมัติทุก package/service/config/container change และมี console, backup กับ snapshot/recovery checkpoint ก่อน privileged หรือ destructive lab ทุก block เป็น **Ubuntu Bash**

**Package preparation checkpoint** ไม่สมมติว่ามี Nginx หรือ Docker ผู้เรียนตรวจ command/package ก่อน ผู้สอนอนุมัติ source/version และจัดการติดตั้งตาม [M04](../M04-package-process/README.md) กับเอกสารทางการ หากยังไม่พร้อมให้ส่วน deployment เป็น NOT_RUN ห้ามใช้ convenience script หรือ curl pipe เข้า shell

Nginx package อาจ auto-start default site ขณะติดตั้ง ผู้สอนต้องเตรียมวิธีป้องกัน default/public listener ใน isolated provisioning session ก่อนให้ผู้เรียนใช้ และยืนยันว่าทุก active server block bind เฉพาะ loopback ไม่ใช่แค่เพิ่ม fixture นี้ทับ default ที่ยังฟังทุก interface หากยังยืนยันไม่ได้ให้หยุด deployment

Docker lab ใช้ local rootful Engine ที่ผู้สอนจัดไว้และตรวจ server version อย่างน้อย 28.0.0 เนื่องจากรุ่นเก่ามีข้อจำกัดด้าน localhost port isolation ผู้สอนตรวจ bridge/NAT, direct-routing และ firewall policy รวมทั้ง negative connectivity test ก่อนรัน ถ้ามีเฉพาะ rootless/remote daemon ให้รอผู้สอนปรับแผน ไม่เดา socket path

ผู้สอนเตรียม approved small HTTP image ที่ฟัง container port 80 พร้อม immutable digest และ preload ไว้แล้ว ใช้ --pull=never จำกัด RAM/CPU/PIDs/logs ไม่มีการ mount host directories, Docker socket หรือใช้ privileged container

## 3. Estimated learning time

วัน 26 ใช้ 150 นาที HTTP/config 25 · Nginx deployment 55 · controlled failure/recovery 45 · evidence 25 วัน 27 ใช้ 150 นาที Docker/security 30 · bounded container lab 55 · independent diagnosis 40 · cleanup/review 25

## 4. Theory

HTTP request มี method/path/headers ส่วน response มี status/headers/body Status 200 ระบุผลสำเร็จที่ชั้น HTTP ส่วน 404 หมายถึง path ไม่พบ Service active ไม่ยืนยันว่า document root, permissions หรือ response body ถูกต้อง จึงต้องตรวจ content ร่วมกับสถานะ

Nginx main configuration รวม contexts เช่น events/http ส่วน server block อยู่ใน http context Ubuntu package โดยทั่วไป include sites-enabled ให้ผู้สอนตรวจ actual include tree ก่อนใช้ fixture Root กับ location กำหนดการหาไฟล์ Validate ทั้ง configuration ด้วย nginx -t ก่อน reload ทุกครั้ง Reload ที่ผ่านไม่ได้ลบ incident เก่าใน logs ต้องเทียบ timestamps กับ request ใหม่

Image เป็น template ของ filesystem/config สำหรับสร้าง container Container เป็น runtime instance มี writable layer และ lifecycle ของตน การลบ container ทำให้ข้อมูลใน layer นั้นหาย จึงใช้เฉพาะข้อมูลสังเคราะห์

Docker daemon access รวมถึง docker group membership อาจให้สิทธิ์เทียบเท่า root ของ host ใน lab ใช้ sudo ที่ผู้สอนอนุมัติ ไม่เพิ่มสมาชิกกลุ่มเพื่อข้าม permission error Container มี resource limits แต่ยังใช้ kernel/network/storage ของ VM จึงต้องเลือก image และเวลาทดสอบให้เหมาะกับ RAM 2 GB

## 5. Command reference

| Syntax | จุดประสงค์/options/สิทธิ์ | ผลที่คาด |
|---|---|---|
| command -v nginx · dpkg -s nginx | ตรวจโปรแกรม/package · non-root | installed state หรือ error ให้บันทึกตามจริง |
| sudo nginx -t | validate config และไฟล์ที่อ้าง · approval | syntax/config test ผ่านก่อน reload |
| sudo systemctl reload nginx.service | โหลด config ใหม่ · approval | ตรวจ state, HTTP และ logs ซ้ำ |
| curl -i --max-time 5 URL | แสดง headers/body และจำกัดเวลา · non-root | status/content ที่ตอบจริง |
| curl --fail --max-time 5 URL | ให้ HTTP 4xx/5xx เป็น nonzero · non-root | exit 22 สำหรับ HTTP error ที่ curl ได้รับ |
| sudo tail -n 10 LOG | จำกัด log ที่อ่าน · approval | request/error ของ fixture ตามเวลา |
| sudo docker --host unix:///var/run/docker.sock version | ตรวจ local client/server · approval | server version และ daemon access |
| docker image inspect / container inspect | อ่าน image/container config · ใช้ approved local Docker prefix | digest, state, labels, port mapping |
| docker run -d --pull=never ... | สร้าง instance แบบ detached ไม่ download · approval | container ID และ lifecycle ที่ตรวจได้ |
| docker logs --tail 10 NAME · docker stats --no-stream NAME | logs/sample resources · approval | เฉพาะ container ฝึก |
| docker stop -t 10 NAME · docker rm NAME | หยุดแล้วลบ instance · approval | **อาจทำลายข้อมูลใน container layer** |

คำสั่ง Docker แบบย่อในตารางต้องใช้ local prefix ตาม guided lab อ่าน man nginx, curl, systemctl และ docker COMMAND --help [Nginx guide](https://nginx.org/en/docs/beginners_guide.html) · [Docker Ubuntu installation](https://docs.docker.com/engine/install/ubuntu/) · [Docker privileges](https://docs.docker.com/engine/install/linux-postinstall/) · [Port publishing limits](https://docs.docker.com/engine/network/port-publishing/)

## 6. Guided exercises

ก่อนรันเขียน prediction และตรวจ approval หาก command/config/package ไม่พร้อมให้บันทึก NOT_RUN ไม่ติดตั้งหรือเปิด default site เอง

### วัน 26 · Inspect และ deploy Nginx

```bash
command -v nginx
dpkg -s nginx
systemctl status nginx.service --no-pager
ss -lnt
```

ผู้สอนตรวจ effective config ใน VM แบบส่วนตัวว่าไม่มี public listener และ paths ต่อไปนี้ยังไม่มี /var/www/linux-training-M10, /etc/nginx/sites-available/linux-training-M10 และ symlink ชื่อเดียวใน sites-enabled หยุดหากชนกับงานเดิม ไม่เปลี่ยน default config ของงานอื่น ผู้สอนยืนยัน include tree และอนุมัติแล้วจึงติดตั้ง fixture

```bash
cd "$HOME/linux-system-admin-training/modules/M10-web-docker"
cat exercises/nginx-training.conf
sudo install -d -m 0755 /var/www/linux-training-M10
sudo install -m 0644 exercises/site/index.html /var/www/linux-training-M10/index.html
sudo install -m 0644 exercises/nginx-training.conf /etc/nginx/sites-available/linux-training-M10
sudo ln -s /etc/nginx/sites-available/linux-training-M10 /etc/nginx/sites-enabled/linux-training-M10
sudo nginx -t
config_rc=$?
printf 'nginx config exit=%s\n' "$config_rc"
```

ถ้า config nonzero หยุดก่อน reload และให้ผู้สอนคืนเฉพาะ fixture links/files ตาม backup เมื่อผ่านแล้วผู้สอนยืนยัน nginx.service active ก่อน reload หาก inactive ให้ตรวจเหตุผลและอนุมัติ start หลัง -t ผ่าน

```bash
sudo systemctl reload nginx.service
systemctl is-active nginx.service
ss -lnt
curl -i --connect-timeout 3 --max-time 5 http://127.0.0.1:8080/
sudo tail -n 10 /var/log/nginx/linux-training-M10-access.log
sudo tail -n 10 /var/log/nginx/linux-training-M10-error.log
```

คาดว่า listener เป็น loopback:8080, status 200 และ body มี Release training-1 ตรวจไม่เกิน 20 requests ใน lab นี้ ไม่มี load test ผู้สอนยืนยัน rotation ของ training logs และหยุด lab หาก log โตผิดคาดหรือเกิน 1 MiB

### Controlled content failure และ recovery

**อาจทำให้เว็บฝึกผิดพลาด** ผู้สอนอนุมัติ checkpoint ตรวจว่า index.held ยังไม่มี และยืนยันว่า index.html เป็น fixture ก่อนเปลี่ยนชื่อ

```bash
sudo mv -i /var/www/linux-training-M10/index.html /var/www/linux-training-M10/index.held
curl --fail --connect-timeout 3 --max-time 5 http://127.0.0.1:8080/index.html
request_rc=$?
printf 'request exit=%s\n' "$request_rc"
systemctl is-active nginx.service
sudo tail -n 10 /var/log/nginx/linux-training-M10-access.log
```

คาดว่า request ได้ 404/exit 22 แต่ service ยัง active เก็บหลักฐานก่อนแก้ ให้ผู้สอนตรวจ paths แล้วคืนเฉพาะชื่อไฟล์ ไม่ต้อง restart เพื่อซ่อนอาการ

```bash
sudo mv -i /var/www/linux-training-M10/index.held /var/www/linux-training-M10/index.html
sudo nginx -t
curl --fail --connect-timeout 3 --max-time 5 http://127.0.0.1:8080/index.html
recovery_rc=$?
printf 'recovery request exit=%s\n' "$recovery_rc"
```

คาดว่า exit 0 และ body ถูกต้อง ทดสอบอีกครั้งพร้อมดู log timestamps ใหม่

### วัน 27 · Docker readiness

```bash
command -v docker
dpkg -l 'docker*' 'containerd*'
sudo docker --host unix:///var/run/docker.sock version
sudo docker --host unix:///var/run/docker.sock info
ss -lnt
```

ถ้าไม่มี package/daemon หรือไม่มี approval ให้หยุด Docker ส่วนนี้เป็น NOT_RUN ผู้สอนเลือก source ตาม official install docs และตรวจ package conflicts/dependencies ก่อนติดตั้งตามแผนที่อนุมัติ ไม่ส่ง raw docker info ทั้งชุดเป็นหลักฐาน ยืนยัน version, local endpoint และ isolation ตาม prerequisites รวมทั้ง port 8081 ว่าง และ container name ต่อไปนี้ยังไม่มี

ผู้สอนให้ approved digest ที่ preload แล้ว เป็น image สำหรับ HTTP port 80 ให้เทียบกับ approval record ก่อน input ไม่ใช้ tag latest หรือค่าที่เดาเอง

```bash
read -r -p 'Instructor-approved preloaded image reference with digest: ' approved_image
if [[ $approved_image =~ ^[a-z0-9][a-z0-9./:_-]*@sha256:[a-f0-9]{64}$ ]]; then
    sudo docker --host unix:///var/run/docker.sock image inspect "$approved_image"
else
    printf 'Digest reference missing or malformed; stop\n'
fi
```

เปิด instance เฉพาะหลัง inspect สำเร็จและผู้สอนยืนยัน digest อีกครั้ง ใช้ Bash terminal เดิมที่เก็บ approved_image ห้ามรันหาก name มีอยู่แล้วหรือไม่ได้รับอนุมัติ

```bash
if [[ ${approved_image:-} =~ ^[a-z0-9][a-z0-9./:_-]*@sha256:[a-f0-9]{64}$ ]] &&
   sudo docker --host unix:///var/run/docker.sock image inspect "$approved_image" >/dev/null; then
    sudo docker --host unix:///var/run/docker.sock run -d --pull=never \
        --name linux-training-M10 --label linux-training.module=M10 \
        --memory 128m --cpus 0.5 --pids-limit 64 \
        --log-driver json-file --log-opt max-size=1m --log-opt max-file=1 \
        -p 127.0.0.1:8081:80 "$approved_image"
else
    printf 'Approved local image unavailable; stop\n'
fi
```

```bash
sudo docker --host unix:///var/run/docker.sock container inspect --format '{{json .NetworkSettings.Ports}}' linux-training-M10
sudo docker --host unix:///var/run/docker.sock ps --filter name=linux-training-M10
curl --fail --connect-timeout 3 --max-time 5 http://127.0.0.1:8081/
sudo docker --host unix:///var/run/docker.sock logs --tail 10 linux-training-M10
sudo docker --host unix:///var/run/docker.sock stats --no-stream linux-training-M10
```

คาดว่า inspect แสดง HostIp 127.0.0.1 และ HostPort 8081 พร้อม response ที่ผู้สอนกำหนดสำหรับ image นี้ Container running อย่างเดียวไม่ยืนยัน HTTP readiness ให้ลองใหม่หนึ่งครั้งหลังเริ่ม หากยังไม่ผ่านให้วินิจฉัย ไม่เพิ่ม resource limits หรือเปิด privileged เพื่อให้ผ่าน

## 7. Independent exercises

ทำ [Web operations lab](exercises/lab.md) แยก service state, HTTP status/body และ container state พร้อมหลักฐาน cleanup

## 8. Troubleshooting scenarios

**nginx -t ผ่าน แต่เว็บผิด**

1. ระบุว่า error อยู่ที่ TCP, HTTP status หรือ body/version
2. เทียบ request path, active server block, document root และ read/traverse permissions
3. อ่าน fixture access/error logs ตามเวลา แล้วคืน file/config เฉพาะรอบที่ผิดก่อน verify request ใหม่

**Container running แต่ curl ไม่ได้**

1. ตรวจ state/exit และเวลาที่ app เริ่ม
2. ตรวจ port mapping กับ image contract ว่า app ฟัง port 80 และ bind ภายใน container ถูกหรือไม่
3. อ่าน bounded logs และ local bind/conflict กับ resource/OOM evidence ให้ผู้สอนตรวจ แก้เฉพาะ training instance

## 9. Validation checklist

- [ ] Package/source/default-listener checkpoints ผ่านก่อน deployment
- [ ] Validate config ก่อน reload และตรวจ status/body/logs หลังทำ
- [ ] Recovery คืน fixture และมี request ใหม่ยืนยัน
- [ ] Docker เป็น local approved daemon/image และ loopback mapping ที่ตรวจแล้ว
- [ ] Container มี resource/log limits และ cleanup ไม่กระทบ instance อื่น

## 10. Knowledge assessment

1. nginx active กับ HTTP 200 และ body รุ่นถูกต้องพิสูจน์คนละเรื่องอย่างไร
2. ทำไมเพิ่ม loopback site ยังไม่พอหาก default site ฟัง public อยู่
3. Image ต่างจาก container และข้อมูล writable layer อย่างไร
4. ทำไม docker group หรือ daemon access จึงต้องถือเป็น privileged
5. Port publishing ที่ไม่ระบุ host address กับการ bind loopback มีผลอย่างไร

## 11. Evidence submission requirements

ส่ง [Lab report](../../templates/lab-report.md) และ [Incident report](../../templates/incident-report.md) ส่วนตัว พร้อม config check, state/status/body, log timestamps, approved image alias/digest และ mapping/resource sample ตัด environment details ออก

**Container cleanup · อาจทำลายข้อมูลใน layer** ผู้สอนตรวจ container ID กับ label linux-training.module=M10 และ approval record ก่อน stop -t 10 แล้ว rm เฉพาะ linux-training-M10 ตรวจ inspect ว่าไม่พบ instance และ request ใหม่ไม่ผ่าน ไม่ใช้ prune หรือ rm -f แบบเหมารวม ไม่ลบ image ที่ผู้สอนเตรียมร่วมกับงานอื่น

**Nginx cleanup/recovery** หลังผู้สอนตรวจหลักฐานและยืนยันว่า final project ยังไม่ใช้ site ให้ลบเฉพาะ symlink ของ M10 จาก sites-enabled แล้ว nginx -t ก่อน reload ตรวจ listener 8080 หาย เก็บไฟล์ site/config/logs ตามนโยบาย labจนตรวจรับ การลบด้วย rm -i ใช้เฉพาะ paths ของ M10 ไม่แก้ default site หรือหยุด daemon ของงานอื่น หาก final project จะใช้ต่อให้บันทึก handover สถานะและคง approved loopback-only site ไว้
