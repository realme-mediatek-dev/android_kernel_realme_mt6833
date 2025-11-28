#!/usr/bin/env bash
# Create dummy stubs for missing files listed in error log

for f in \
  mm/multi_freearea.c \
  mm/process_mm_reclaim_weak.c \
  drivers/misc/mediatek/healthinfo/dummy.c \
  drivers/misc/mediatek/power/mt6833/Makefile13 \
  drivers/usb/mtu3/mt6833/Makefile13
do
  echo "[*] Stubbing $f"
  mkdir -p "$(dirname "$f")"
  touch "$f"
done
