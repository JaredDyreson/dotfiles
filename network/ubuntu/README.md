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
ISO_PATH="$HOME/Downloads/ubuntu-26.04.1-desktop-amd64.iso"

xorriso -osirrox on -indev "$ISO_PATH" -extract /casper/vmlinuz vmlinuz -extract /casper/initrd initrd
```

Running this command to initially install the base system:

```bash
ISO_PATH="$HOME/Downloads/ubuntu-26.04.1-desktop-amd64.iso"

qemu-system-x86_64 -enable-kvm -cpu host -m 8192 -smp 4 -no-reboot \
  -cdrom "$ISO_PATH" \
  -kernel vmlinuz -initrd initrd \
  -append "autoinstall ds=nocloud;s=https://gitea.jareddyreson.com/jared/dotfiles/raw/branch/master/network/ubuntu/" \
  -drive file=disk.qcow2,if=virtio
```
