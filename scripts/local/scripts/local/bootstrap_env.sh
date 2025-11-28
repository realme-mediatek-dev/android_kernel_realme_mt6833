#!/usr/bin/env bash
set -euo pipefail

echo "[*] Resetting build environment..."
# Clean output and unset contaminating env
rm -rf out
unset CC CXX LD LDFLAGS AR NM STRIP OBJCOPY OBJDUMP \
      HOSTCC HOSTCXX HOSTLD HOSTLDFLAGS HOSTCFLAGS CFLAGS CPPFLAGS

echo "[*] Installing required packages (Debian/Ubuntu base)..."
sudo apt update
sudo apt install -y \
  build-essential bc bison flex libssl-dev libelf-dev libncurses-dev \
  git curl wget unzip rsync python3 dos2unix iconv \
  gcc-aarch64-linux-gnu \
  clang lld

echo "[*] Toolchains available:"
which aarch64-linux-gnu-gcc || true
which clang || true
which ld.lld || true

echo "[*] Done."
