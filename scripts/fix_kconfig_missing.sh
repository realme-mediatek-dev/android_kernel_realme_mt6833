#!/usr/bin/env bash
# fix_kconfig_missing.sh
# Automatically comment out missing Kconfig includes in the kernel tree.

set -euo pipefail

ROOT="$(pwd)"

echo "[*] Scanning for broken Kconfig includes under $ROOT ..."

# Find all Kconfig files and check their 'source' lines
find "$ROOT" -name 'Kconfig' | while read -r kf; do
  while read -r line; do
    # Extract the path inside quotes
    path=$(echo "$line" | sed -n 's/.*source "\(.*\)".*/\1/p')
    if [ -n "$path" ] && [ ! -f "$ROOT/$path" ]; then
      echo "[!] Missing: $path (referenced in $kf)"
      # Comment out the line if not already commented
      sed -i "s#^source \"$path\"#\# source \"$path\"#" "$kf"
    fi
  done < "$kf"
done

echo "[*] Done. All missing Kconfig includes have been commented out."
echo "[*] Now re-run:"
echo "    rm -rf out"
echo "    make O=out k6883v1_64_defconfig"
echo "    yes \"\" | make O=out olddefconfig"
echo "    make O=out -j\$(nproc