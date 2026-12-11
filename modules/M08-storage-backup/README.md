# M08 Storage, Backup and Restore

## 1. Learning objectives

แยก block device, filesystem และ mount point ได้ อ่าน capacity/free/usage สร้าง filesystem เฉพาะ regular image ขนาด 64 MiB mount/unmount แบบตรวจเป้าหมาย สำรองและกู้ข้อมูลสังเคราะห์ด้วย tar/gzip/rsync และพิสูจน์ archive integrity กับ restored content/metadata แยกกัน

## 2. Prerequisites

ผ่าน [M07](../M07-ssh-security/README.md) ใช้ isolated Ubuntu VM มี lsblk, df, du, truncate, stat, mkfs.ext4, mount, umount, mountpoint, findmnt, losetup, tar, gzip, rsync และ sha256sum ที่ผู้สอนเตรียมไว้ หากขาดหยุดขออนุมัติตาม M04

ทุก block เป็น **Ubuntu Bash** ใช้ non-root ยกเว้น mount/unmount และสร้าง directory บน image ที่ผู้สอนอนุมัติ ต้องมี root filesystem free อย่างน้อย 512 MiB เพิ่มจากพื้นที่ใช้งานปกติ และ recovery checkpoint ก่อน destructive troubleshooting อ่าน [Safety](../../docs/lab-safety.md) ห้ามใช้ physical disk, partition หรือ /dev device เป็นเป้าหมาย format

## 3. Estimated learning time

| วัน | กิจกรรม | เวลา |
|---|---|---|
| 20 | device/filesystem 30 · bounded image/mount 70 · usage checks 30 · evidence 20 | 150 นาที |
| 21 | backup theory 25 · tar/gzip/checksum 55 · restore/rsync 50 · evidence 20 | 150 นาที |
| 22 | independent restore 55 · busy mount troubleshooting 35 · verification 35 · cleanup/review 25 | 150 นาที |

## 4. Theory

Block device เป็นวัตถุ storage เช่น virtual disk หรือ loop device Filesystem จัดชื่อไฟล์และ metadata ภายใน storage ส่วน mount point เป็น directory ที่เชื่อม filesystem เข้ากับ tree Mount ทับ directory อาจซ่อนเนื้อหาเดิมชั่วคราวจึงใช้ directory ใหม่ว่างใน lab

lsblk ดู layout ของ block devices df ดู filesystem capacity/free ส่วน du ดู blocks ที่ไฟล์ใช้ Sparse image มี logical size มากกว่า blocks ที่ใช้จริงได้ Image 64 MiB เป็นขอบเขต filesystem ภายใน และยังต้องตรวจพื้นที่จริงของ host filesystem ไม่ทดลองเติม root disk

tar รวมไฟล์และ metadata gzip บีบอัด archive SHA-256 ใช้ตรวจว่าข้อมูล bytes ตรงกับ manifest ที่เชื่อถือได้ แต่ไม่พิสูจน์แหล่งที่มาหากทั้งไฟล์และ manifest ถูกเปลี่ยน Archive checksum ผ่านไม่ได้ยืนยันว่าเลือกไฟล์ถูกหรือ restore สำเร็จ ต้องตรวจ content manifest, permissions และการเปิดอ่านซ้ำ

rsync -a ใช้ archive mode ซึ่งพยายามรักษา metadata ตามสิทธิ์ที่รัน Trailing slash ของ source หมายถึงเนื้อหาภายใน directory การใช้ --dry-run ช่วย review แผนก่อน copy และ lab นี้ไม่ใช้ --delete Backup กับ source ที่อยู่ VM เดียวกันใช้ฝึกขั้นตอน แต่ยังเสี่ยงต่อการสูญเสีย VM ทั้งเครื่อง

## 5. Command reference

| Syntax | หน้าที่/options/สิทธิ์ | ผลที่คาด |
|---|---|---|
| lsblk -o NAME,TYPE,SIZE,FSTYPE,MOUNTPOINTS | อ่าน layout · non-root | แยก disk/partition/loop และ mount points |
| df -h PATH · du -h FILE | filesystem space / allocated usage · non-root | อาจต่างจาก logical size ของ image |
| stat -c '%s %a %U %G' FILE | ขนาด bytes, mode, owner, group · non-root | ตรวจ bound และ restored metadata |
| truncate -s 64M FILE | ตั้ง logical size 64 MiB · non-root เฉพาะไฟล์ใหม่ | regular file ขนาด 67108864 bytes |
| mkfs.ext4 -F IMAGE | **อาจทำลายข้อมูล** สร้าง ext4 ใน regular image ที่ตรวจแล้ว · non-root | filesystem metadata ใน image เท่านั้น |
| sudo mount -o loop,nosuid,nodev,noexec IMAGE DIRECTORY | mount image แบบจำกัด executable/device/suid · approval | findmnt แสดง loop filesystem ของ image |
| sudo losetup -j IMAGE | อ่าน loop mapping เฉพาะ image · approval | เทียบ backing file กับเป้าหมาย |
| sudo umount DIRECTORY | unmount · approval | สำเร็จเมื่อไม่มี process ใช้งาน mount |
| tar -czf ARCHIVE -C SOURCE . | -c create -z gzip -f file -C เปลี่ยน source · non-root | archive ใหม่ของเนื้อหา synthetic source |
| tar -tzf ARCHIVE · tar -xzf ARCHIVE -C DEST | list / extract ไป empty destination · non-root | รายการและไฟล์ที่ restore ตรง source |
| gzip -t ARCHIVE | ตรวจ compressed stream · non-root | exit 0 เมื่อโครงสร้าง gzip ผ่าน |
| sha256sum FILE · sha256sum -c MANIFEST | สร้าง/เทียบ SHA-256 · non-root | OK ต่อไฟล์ เมื่อ path และ bytes ตรง |
| rsync -av --dry-run SOURCE/ DEST/ | archive/verbose และจำลอง · non-root | แผน copy ก่อนรันจริง |

อ่าน man mount, losetup, mkfs.ext4, tar, gzip, rsync, sha256sum และ du ใน guest [GNU tar manual](https://www.gnu.org/software/tar/manual/) · [Rsync manual](https://download.samba.org/pub/rsync/rsync.1)

## 6. Guided exercises

ก่อนแต่ละขั้นเขียน path เป้าหมายและผลคาด ตรวจจริงกับผู้สอนก่อนคำสั่งเปลี่ยน storage หาก directory M08 มีอยู่แล้วให้หยุดดูงานเดิม ห้ามลบเพื่อเริ่มใหม่

### วัน 20 · Inspect และสร้าง image

```bash
lsblk -o NAME,TYPE,SIZE,FSTYPE,MOUNTPOINTS
df -h "$HOME"
mkdir "$HOME/linux-training/M08"
mkdir "$HOME/linux-training/M08/mount" "$HOME/linux-training/M08/backup"
```

คาดว่า mount directory ใหม่ว่างและ root/home filesystem มี free เพียงพอ ผู้สอนตรวจ free จาก df ก่อนสร้าง ไม่เลือก device ที่เห็นจาก lsblk เป็น format target

**อาจทำลายข้อมูล** สร้างเฉพาะ regular file ใหม่ใน M08 โค้ดปฏิเสธชื่อเดิมและตรวจ size/type/symlink ก่อน mkfs ห้ามแทน image ด้วย /dev path

```bash
image="$HOME/linux-training/M08/lab-disk.img"
if (set -o noclobber; : > "$image"); then
    if truncate -s 64M "$image" &&
       test -f "$image" && ! test -L "$image" &&
       test "$(stat -c %s "$image")" = 67108864; then
        mkfs.ext4 -F "$image"
    else
        printf 'Image validation failed; stop and inspect\n'
    fi
else
    printf 'Image already exists or cannot be created; stop\n'
fi
```

ตรวจ output ของ mkfs ว่าสำเร็จ ก่อน mount ผู้สอนตรวจว่า image เป็นไฟล์ของรอบนี้และ mount directory ยังว่าง

```bash
image="$HOME/linux-training/M08/lab-disk.img"
mount_dir="$HOME/linux-training/M08/mount"
if test -f "$image" && ! test -L "$image" &&
   test "$(stat -c %s "$image")" = 67108864 &&
   ! mountpoint -q "$mount_dir"; then
    sudo mount -o loop,nosuid,nodev,noexec "$image" "$mount_dir"
else
    printf 'Image or mount checkpoint mismatch; stop\n'
fi
findmnt --mountpoint "$mount_dir"
sudo losetup -j "$image"
df -h "$mount_dir"
du -h "$image"
```

คาดว่า findmnt/losetup เชื่อม image นี้กับ loop device และ df มี filesystem ขนาดเล็กกว่า image เล็กน้อยเพราะ metadata ห้ามเลือก loop device ตามหมายเลขคงที่

หลังผู้สอนตรวจ mapping ตรงจึงสร้าง data directory ใน filesystem ที่ mount เท่านั้น

```bash
mount_dir="$HOME/linux-training/M08/mount"
if mountpoint -q "$mount_dir"; then
    sudo install -d -o "$(id -u)" -g "$(id -g)" -m 0750 "$mount_dir/data"
else
    printf 'Expected mount missing; stop\n'
fi
```

สร้างข้อมูลสองไฟล์ด้วย mask จำกัดสิทธิ์ ตรวจว่ายัง mount ถูกจุดก่อนเขียน

```bash
mount_dir="$HOME/linux-training/M08/mount"
if mountpoint -q "$mount_dir"; then
    (
        umask 027
        printf 'synthetic asset alpha\n' > "$mount_dir/data/assets.txt"
        printf 'synthetic shift handover\n' > "$mount_dir/data/handover.txt"
    )
    ls -l "$mount_dir/data"
fi
```

คาดว่า mode ของไฟล์ใหม่ 640 เก็บ source ไว้จน verify restore ผ่าน คำสั่ง > เขียนทับไฟล์ชื่อเดิม จึงใช้เฉพาะไฟล์ใหม่ในรอบนี้

### วัน 21 · Backup และ restore

ผู้สอนยืนยัน mount mapping, source คงที่ระหว่าง backup และ directory backup ที่เป็นของผู้เรียนก่อนเริ่ม Procedure ต่อไปตรวจทั้ง legacy archive/manifest และ verified-set ก่อนเขียน evidence สร้างไฟล์สามรายการใน staging directory แล้ว publish เป็น backup/verified-set พร้อมกันเมื่อทุกขั้นสำเร็จ ไม่เขียนทับชุดเดิม เมื่อมี conflict ให้หยุด เก็บชุดเดิมไว้และให้ผู้สอนเลือก backup directory ใหม่สำหรับรอบถัดไป หากเปลี่ยน backup directory ให้ปรับ verify/restore paths ทั้งหมดไปยัง verified-set ของรอบเดียวกัน สำหรับ legacy archive/manifest ให้ผู้สอนยืนยันคู่ไฟล์เดิมและใช้ paths เดิมเพื่อกู้ ไม่ย้ายหรือ regenerate หลักฐานเดิมอัตโนมัติ

```bash
create_training_backup() (
    if (( $# != 2 )); then
        printf 'Usage: create_training_backup SOURCE_DIRECTORY BACKUP_DIRECTORY\n' >&2
        exit 2
    fi
    source_dir=$1
    backup_dir=$2
    if [[ $source_dir != /* || $backup_dir != /* ]] ||
       ! test -d "$source_dir" || test -L "$source_dir" ||
       ! test -d "$backup_dir" || test -L "$backup_dir" ||
       ! test -O "$backup_dir"; then
        printf 'Source or backup directory checkpoint mismatch; stop\n' >&2
        exit 2
    fi
    bundle="$backup_dir/verified-set"
    umask 077
    lock_dir="$backup_dir/.linux-training-M08.lock"
    mkdir -- "$lock_dir" || exit 3
    staged=''
    trap 'if test -n "$staged"; then rm -f -- "$staged/expected-content.sha256" "$staged/backup.tgz" "$staged/backup.tgz.sha256"; rmdir -- "$staged"; fi; rmdir -- "$lock_dir"' EXIT
    for name in backup.tgz expected-content.sha256 backup.tgz.sha256 verified-set; do
        if test -e "$backup_dir/$name" || test -L "$backup_dir/$name"; then
            printf 'Existing backup evidence found; stop without writing\n' >&2
            exit 2
        fi
    done
    staged=$(mktemp -d "$backup_dir/.M08-backup.XXXXXX") || exit 3
    (
        cd "$source_dir" &&
        sha256sum -- ./*.txt
    ) > "$staged/expected-content.sha256" || exit 3
    tar -czf "$staged/backup.tgz" -C "$source_dir" . || exit 3
    gzip -t "$staged/backup.tgz" || exit 3
    (
        cd "$source_dir" &&
        sha256sum -c "$staged/expected-content.sha256"
    ) || exit 3
    (
        cd "$staged" &&
        sha256sum backup.tgz > backup.tgz.sha256 &&
        sha256sum -c backup.tgz.sha256
    ) || exit 3
    mv -T -- "$staged" "$bundle" || exit 3
    staged=''
    printf 'Verified backup set published; inspect and restore separately\n'
)

create_training_backup "$HOME/linux-training/M08/mount/data" "$HOME/linux-training/M08/backup"
backup_rc=$?
printf 'backup exit=%s\n' "$backup_rc"
```

คาดว่า exit 0 และได้ verified-set ที่มี archive, expected content manifest และ archive checksum ครบ Exit 2 หมายถึง input/conflict และ 3 คือ operation failure ถ้าไม่ใช่ 0 ให้หยุดก่อน verify/restore ห้ามคัดลอก manifest จาก source ใหม่ทับชุดเดิม Lock/staging ที่ค้างหลังไฟดับหรือ kill ต้องให้ผู้สอนตรวจผู้ใช้งานก่อน cleanup เฉพาะไฟล์ชั่วคราวที่ procedure สร้าง ห้ามลบ verified-set เพื่อให้ retry ผ่าน

```bash
cd "$HOME/linux-training/M08/backup/verified-set" &&
gzip -t backup.tgz &&
sha256sum -c backup.tgz.sha256 &&
tar -tzf backup.tgz
```

ใช้ mv -T publish ทั้ง directory ภายใน filesystem เดียวกันหลังสร้าง manifest/archive/checksum ผ่านครบ ชื่อ verified-set ที่มีอยู่แล้วถือเป็น conflict เสมอ ไม่ใช่จุดให้ overwrite อ่าน man mktemp และ mv กับผู้สอน Procedure นี้สร้างเพียงชุด backup ใหม่ ไม่ format, mount หรือแก้ดิสก์

คาดว่า gzip ผ่านและ archive checksum เป็น OK ตรวจรายชื่อว่ามีเฉพาะ fixture ภายใน . ไม่มี absolute path, .. หรือ symlink ที่ไม่คาดคิด Restore เฉพาะ archive ที่สร้างและตรวจเองเท่านั้น

```bash
mkdir "$HOME/linux-training/M08/restore" &&
tar -xzf "$HOME/linux-training/M08/backup/verified-set/backup.tgz" -C "$HOME/linux-training/M08/restore"
(
    cd "$HOME/linux-training/M08/restore" &&
    sha256sum -c "$HOME/linux-training/M08/backup/verified-set/expected-content.sha256"
)
stat -c '%a %U %G %n' "$HOME/linux-training/M08/restore/"*.txt
cat "$HOME/linux-training/M08/restore/assets.txt"
```

คาดว่า content ทั้งสองตรง manifest และ mode 640 ของไฟล์กลับมา ตรวจ owner/group ตามสิทธิ์ผู้ที่ extract ด้วย อย่าใช้ root เพื่อให้การ restore ที่ผิด path ผ่าน

ฝึก rsync ไป directory ว่างอีกแห่ง ตรวจ dry-run ก่อนตัด flag

```bash
mkdir "$HOME/linux-training/M08/rsync-restore"
rsync -av --dry-run "$HOME/linux-training/M08/mount/data/" "$HOME/linux-training/M08/rsync-restore/"
rsync -av "$HOME/linux-training/M08/mount/data/" "$HOME/linux-training/M08/rsync-restore/"
(
    cd "$HOME/linux-training/M08/rsync-restore" &&
    sha256sum -c "$HOME/linux-training/M08/backup/verified-set/expected-content.sha256"
)
```

### วัน 22 · Busy mount และ recovery

ใน terminal A ให้ cd ไป mount/data ของ M08 แล้วจาก terminal B ขอผู้สอนอนุมัติ unmount คาดว่าอาจพบ target is busy เก็บข้อความก่อนแก้ กลับ home จาก terminal A และปิดโปรแกรมที่เปิดไฟล์ lab แล้วลองใหม่ ห้ามใช้ force/lazy unmount เพื่อข้ามสาเหตุ

```bash
cd "$HOME"
sudo umount "$HOME/linux-training/M08/mount"
mountpoint "$HOME/linux-training/M08/mount"
```

คาดว่า mountpoint แจ้งว่าไม่ใช่ mount point และ exit nonzero หลัง unmount สำเร็จ Backup กับ restore directories ภายนอก image ยังอ่านและตรวจ checksum ได้

## 7. Independent exercises

ทำ [Restore proof](exercises/lab.md) ให้ archive integrity กับ content recovery มีหลักฐานแยก และอธิบายสิ่งที่ backup ภายใน VM ยังป้องกันไม่ได้

## 8. Troubleshooting scenarios

**df กับ du แสดงตัวเลขต่างกัน**

1. ระบุว่าแต่ละคำสั่งวัด filesystem, logical size หรือ allocated blocks
2. ตรวจ mount point กับ backing image และดู metadata/reserved space
3. เปรียบเทียบ stat size, du ของ image และ df ของ mount โดยไม่เพิ่มไฟล์จน host เต็ม

**Restore checksum ไม่ตรง**

1. ตรวจว่ากำลังใช้ manifest ของ backup รอบใดและ cwd ถูกหรือไม่
2. ตรวจ archive checksum แยกจาก manifest ของ restored files
3. Restore ใหม่ไป directory ว่างอีกชื่อจาก archive ที่ยืนยันแล้ว เทียบเนื้อหาและ metadata ทีละไฟล์ก่อนแก้ source

## 9. Validation checklist

- [ ] Format เฉพาะ regular image 64 MiB ที่ตรวจแล้ว
- [ ] ยืนยัน loop mapping และ mount point ก่อนเขียน
- [ ] Archive integrity และ restored content ผ่านแยกกัน
- [ ] ตรวจ mode/owner/group และเปิดไฟล์จริงหลัง restore
- [ ] Unmount สำเร็จก่อนพิจารณาลบ image และเก็บ backup ไว้ตรวจรับ

## 10. Knowledge assessment

1. lsblk, df และ du ตอบคำถามต่างกันอย่างไร
2. ทำไมชื่อ /dev/loop ที่จดไว้จึงใช้ซ้ำโดยไม่ตรวจ mapping ไม่ได้
3. Checksum ของ archive ผ่านแต่ restore ยังผิดได้อย่างไร
4. rsync source มี trailing slash ต่างจากไม่มีอย่างไร
5. Backup ที่อยู่บน VM เดียวกับ source เสี่ยงต่อเหตุการณ์ใด

## 11. Evidence submission requirements

ส่ง [Lab report](../../templates/lab-report.md) ส่วนตัวพร้อม image size/type, sanitized loop mapping, tar/gzip/rsync exit status, archive/content verification และ restored metadata ระบุข้อจำกัดอย่างตรงไปตรงมา

**Cleanup/recovery · อาจทำลายข้อมูล** ผู้สอนตรวจหลักฐานและชื่อ image ของรอบนี้ก่อน ให้ทุก terminal ออกจาก mount และ umount จน mountpoint ตรวจว่าไม่มี mount แล้ว ตรวจ sudo losetup -j กับ image ว่าไม่มี active mapping หากยังมีให้ผู้สอนตรวจผู้ใช้และ backing file ก่อนจัดการ ห้าม detach loop หมายเลขที่ไม่ยืนยัน หลังเก็บ archive/manifest ที่ต้องส่งไว้ตามนโยบายจึงลบเฉพาะ image หรือสำเนาฝึกด้วย rm -i และ rmdir เมื่อว่าง ห้าม recursive delete ขณะที่ mount ยังอยู่ หาก unmount ล้มเหลวให้หยุดและหาสาเหตุ busy ก่อน

หากต้องกู้ source file ที่ลบในโจทย์ ให้ใช้ verified restore directory เป็นฐาน ตรวจ checksum และ mode ก่อนคัดลอกกลับใต้ mount/data ที่ยืนยันแล้ว ห้าม extract ทับ source เดิมเพื่อซ่อนสาเหตุ
