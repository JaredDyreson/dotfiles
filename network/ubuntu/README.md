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
ISO_PATH="PATH"

xorriso -osirrox on -indev "$ISO_PATH" -extract /casper/vmlinuz vmlinuz -extract /casper/initrd initrd
```

Running this command to initially install the base system:

```bash
ISO_PATH="PATH"

qemu-system-x86_64 -enable-kvm -cpu host -m 8192 -smp 4 -no-reboot \
  -cdrom "$ISO_PATH" \
  -kernel vmlinuz -initrd initrd \
  -append "autoinstall ds=nocloud;s=http://192.168.1.250:3000/jared/dotfiles/raw/branch/master/network/ubuntu/" \
  -drive file=disk.qcow2,if=virtio
```

If you are hosting the installer from an internal `git` repository, `DNS` and `HTTPS` will not work, so give the full IP address and port to the service.
