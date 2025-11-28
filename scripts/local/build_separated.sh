#!/usr/bin/env bash
set -euo pipefail

# Repo root
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")"/../.. && pwd)"
cd "$ROOT"

echo "[*] Cleaning output and environment..."
rm -rf out
unset CC CXX LD LDFLAGS AR NM STRIP OBJCOPY OBJDUMP \
      HOSTCC HOSTCXX HOSTLD HOSTLDFLAGS HOSTCFLAGS CFLAGS CPPFLAGS

# Optional: quickly comment missing Kconfig includes (avoids syncconfig stops)
echo "[*] Commenting missing Kconfig source lines..."
find "$ROOT" -name Kconfig | while read -r kf; do
  # Find source "..." lines and comment ones pointing to non-existent files
  awk '
    match($0, /source[[:space:]]+"([^"]+)"/, m) {
      path=m[1];
      cmd="test -f \"" path "\"";
      if (system(cmd) != 0) {
        gsub(/^source[[:space:]]+\"/, "# source \"");
      }
    }
    { print }
  ' "$kf" > "$kf.tmp" && mv "$kf.tmp" "$kf"
done

echo "[*] Defconfig + olddefconfig..."
make O=out ARCH=arm64 k6883v1_64_defconfig
yes "" | make O=out ARCH=arm64 olddefconfig

# Choose toolchain: clang+android (default). Comment lines below to switch to GCC.
echo "[*] Building Image.gz-dtb with clean host/target separation..."
make O=out ARCH=arm64 \
  CC=clang LD=ld.lld \
  CROSS_COMPILE=aarch64-linux-android- \
  HOSTCC=gcc HOSTCXX=g++ HOSTCFLAGS="" HOSTLDFLAGS="" \
  -j"$(nproc)" Image.gz-dtb
echo "[*] Build complete."
