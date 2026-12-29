#!/bin/bash
# Run inside a privileged Debian trixie container (the workflow does this).
set -euo pipefail
apt-get update
apt-get install -y live-build curl unzip python3
mkdir -p /build && cd /build
cp -r /src/config .
chmod +x config/hooks/normal/*.hook.chroot
# Build the Android system into the installer
A=config/includes.chroot/usr/share/waydroid-extra/images
mkdir -p "$A"
for u in system/lineage/waydroid_x86_64/VANILLA.json vendor/waydroid_x86_64/MAINLINE.json; do
  curl -fsSL --retry 3 "https://ota.waydro.id/$u" -o ota.json
  read -r url sum < <(python3 -c 'import json;r=max(json.load(open("ota.json"))["response"],key=lambda e:e["datetime"]);print(r["url"],r["id"])')
  curl -fL --retry 3 "$url" -o android.zip
  echo "$sum  android.zip" | sha256sum -c -
  unzip -o android.zip -d "$A"
  rm android.zip ota.json
done
test -f "$A/system.img" && test -f "$A/vendor.img"
lb config \
  --distribution trixie \
  --architectures amd64 \
  --archive-areas "main contrib non-free-firmware" \
  --binary-images iso-hybrid \
  --debian-installer none \
  --uefi-secure-boot auto \
  --iso-volume TommyOS \
  --iso-application TommyOS \
  --iso-publisher TommyOS \
  --bootappend-live "boot=live components quiet splash hostname=tommyos username=tommy user-fullname=Tommy"
# Brand the USB boot menu
cp -r /usr/share/live/build/bootloaders config/bootloaders
find config/bootloaders -name 'splash*.png' -exec cp /src/assets/splash.png {} \;
find config/bootloaders \( -name 'splash.svg' -o -name 'splash.svg.in' \) | while read -r f; do
  printf '<svg xmlns="http://www.w3.org/2000/svg" width="640" height="480"><rect width="640" height="480" fill="#08080a"/><text x="320" y="70" fill="#fff" font-size="40" text-anchor="middle">TommyOS</text></svg>' > "$f"
done
lb build
# Free disk space before copying the finished installer
rm -rf chroot binary cache config/includes.chroot
cp ./*.iso /src/TommyOS.iso
