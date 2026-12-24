# Getting started

**NOTE:** the user is `jared` and password will be `password123` (something easy and **MUST** be changed).

You can create a new password using `openssl passwd -6` and paste the hash into `user-data`, under the `identity.password` item.

To create the virtual machine's disk image, use:

```bash
qemu-img create -f qcow2 disk.qcow2 100G
```

Change `100G` to any capacity you would like.

Depending on what operating system you will be targeting, you will need to extract `vmlinuz` and `initrd` from the ISO image using `xorriso`:

```bash
ISO_PATH="$HOME/Downloads/debian-13.8.0-amd64-netinst.iso"

xorriso -osirrox on -indev "$ISO_PATH" \
  -extract /install.amd/vmlinuz vmlinuz \
  -extract /install.amd/initrd.gz initrd.gz
```

Running this command to initially install the base system:

```bash
ISO_PATH="$HOME/Downloads/debian-13.8.0-amd64-netinst.iso"

qemu-system-x86_64 -enable-kvm -m 8192 \
  -drive file=disk.qcow2,if=virtio \
  -cdrom "$ISO_PATH" \
  -kernel vmlinuz -initrd initrd.gz \
  -append "auto=true priority=critical hostname=test domain= url=https://gitea.jareddyreson.com/jared/dotfiles/raw/branch/master/network/debian/preseed.cfg" \
  -no-reboot
```

Once the system is fully setup, then you can remove the `firstboot.service`:

```bash
sudo systemctl disable --now firstboot.service
sudo rm /etc/systemd/system/firstboot.service
sudo rm /var/lib/firstboot-done
```
