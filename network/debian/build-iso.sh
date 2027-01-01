#!/bin/bash
# Bake the preseed and first-boot files into a Debian netinst ISO.
#
#   ./build-iso.sh <debian-netinst.iso> <output.iso> [hostname] [disk]
#
# Set [disk] (such as /dev/nvme0n1) when the machine will have more than one
# disk. A USB stick holding this ISO counts as one. Otherwise the installer stops
# and asks which disk to use.
#
# WARNING: the "Automated install" entry wipes the target disk without asking.
# It is preselected in the boot menu, but it only starts when you press Enter.
set -euo pipefail

if [ $# -lt 2 ]; then
    sed -n '2,11s/^# \{0,1\}//p' "$0"
    exit 1
fi
src=$1 out=$2 host=${3:-test} disk=${4:-}
here=$(cd "$(dirname "$0")" && pwd)
die() { echo "error: $*" >&2; exit 1; }

[ -f "$src" ] || die "$src not found"
[ ! -e "$out" ] || die "$out already exists"
[[ $host =~ ^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?$ ]] || die "bad hostname: $host"
[[ -z $disk || $disk =~ ^/dev/[A-Za-z0-9/_.:-]+$ ]] || die "bad disk: $disk"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

xorriso -osirrox on -indev "$src" \
    -extract /isolinux/menu.cfg "$work/menu.cfg" \
    -extract /isolinux/gtk.cfg "$work/gtk.cfg" \
    -extract /boot/grub/grub.cfg "$work/grub.cfg" \
    -extract /md5sum.txt "$work/md5sum.txt" 2>/dev/null
chmod u+w "$work"/*

# Preseed: copy the first-boot files from the disc instead of downloading them,
# and drop the mirror wait. A preseed on the disc is read before the network is
# configured, so the wait would always run until it timed out.
sed -E -e '/^d-i preseed\/early_command /,/^ *done$/d' \
    -e '/^### Wait up to about 2 min/d' \
    -e 's#wget -O (/target/[^ ]+) http://[^ ]+/network/debian/([^ /]+)#cp /cdrom/dotfiles/\2 \1#' \
    "$here/preseed.cfg" > "$work/preseed.cfg"
! grep -Eq '^[^#]*(wget|early_command)' "$work/preseed.cfg" || die "preseed.cfg still needs the network"
[ "$(grep -c 'cp /cdrom/dotfiles/' "$work/preseed.cfg")" = 2 ] || die "late_command in preseed.cfg has changed"

# With several disks, "default" can put GRUB on the USB stick, so set both
if [ -n "$disk" ]; then
    sed -i -e "s#^d-i grub-installer/bootdev .*#d-i grub-installer/bootdev string $disk#" \
        -e "s#^\#d-i partman-auto/disk .*#d-i partman-auto/disk string $disk#" "$work/preseed.cfg"
    [ "$(grep -Ec "^d-i (grub-installer/bootdev|partman-auto/disk) string $disk\$" "$work/preseed.cfg")" = 2 ] ||
        die "could not set the disk in preseed.cfg"
fi

# Boot menus: BIOS (isolinux) and UEFI (GRUB)
args="auto=true priority=critical hostname=$host domain= file=/cdrom/dotfiles/preseed.cfg vga=788 --- quiet"
cat > "$work/auto.cfg" <<CFG
label auto
	menu label A^utomated install (WIPES DISK)
	menu default
	kernel /install.amd/vmlinuz
	append initrd=/install.amd/initrd.gz $args
CFG
sed -i '/menu default/d' "$work/gtk.cfg"
sed -i '0,/^include gtk.cfg/s//include auto.cfg\n&/' "$work/menu.cfg"
cat > "$work/entry" <<CFG
menuentry --hotkey=u 'Automated install (WIPES DISK)' {
    set background_color=black
    linux    /install.amd/vmlinuz $args
    initrd   /install.amd/initrd.gz
}
CFG
awk -v entry="$work/entry" '
    /^menuentry / && !done { while ((getline line < entry) > 0) print line; done = 1 }
    { print }' "$work/grub.cfg" > "$work/grub.new"
mv "$work/grub.new" "$work/grub.cfg"
grep -q '^include auto.cfg' "$work/menu.cfg" || die "unexpected isolinux menu"
grep -q 'Automated install' "$work/grub.cfg" || die "unexpected GRUB menu"

# <file on disc>=<local file>
files=(
    "isolinux/auto.cfg=$work/auto.cfg"
    "isolinux/gtk.cfg=$work/gtk.cfg"
    "isolinux/menu.cfg=$work/menu.cfg"
    "boot/grub/grub.cfg=$work/grub.cfg"
    "dotfiles/preseed.cfg=$work/preseed.cfg"
    "dotfiles/firstboot.sh=$here/firstboot.sh"
    "dotfiles/firstboot.service=$here/firstboot.service"
)

# Keep the installer's "Check the integrity" option working
maps=()
for f in "${files[@]}"; do
    path=${f%%=*} file=${f#*=}
    awk -v p="./$path" '$2 != p' "$work/md5sum.txt" > "$work/md5.new"
    echo "$(md5sum < "$file" | cut -d' ' -f1)  ./$path" >> "$work/md5.new"
    mv "$work/md5.new" "$work/md5sum.txt"
    maps+=(-map "$file" "/$path")
done

xorriso -indev "$src" -outdev "$out" -boot_image any replay \
    "${maps[@]}" -map "$work/md5sum.txt" /md5sum.txt \
    -chown_r 0 /dotfiles -- -chmod_r a+r,u+w /dotfiles --

echo "Wrote $out"
