#!/usr/bin/env bash
set -euo pipefail

# 用法: build-pake-arch.sh <name> <url> <version> <output_dir>
NAME="${1:?missing name}"
URL="${2:?missing url}"
VER="${3:?missing version}"
OUTDIR="${4:?missing output dir}"

mkdir -p "$OUTDIR"

WORK="/tmp/pake-arch/$NAME"
rm -rf "$WORK"
mkdir -p "$WORK"

DISPLAY_NAME="$(printf '%s' "$NAME" | sed 's/^./\U&/')"

cat > "$WORK/PKGBUILD" <<PKGEOF
# Maintainer: yileina451 <yileina451@users.noreply.github.com>
# Repository: https://github.com/yileina451/pacman-repo

pkgname=pake-${NAME}
pkgver=${VER}
pkgrel=1
pkgdesc="${DISPLAY_NAME} desktop app via Pake | ${DISPLAY_NAME} 桌面客户端（Pake）"
arch=('x86_64')
url="${URL}"
license=('MIT')
depends=('glibc' 'gcc-libs' 'gtk3' 'webkit2gtk-4.1' 'hicolor-icon-theme' 'libayatana-appindicator')
makedepends=(
  'nodejs'
  'npm'
  'rust'
  'cargo'
  'pkgconf'
  'patchelf'
  'openssl'
  'librsvg'
  'base-devel'
)
options=('!debug' '!strip')

source=()
sha256sums=()

build() {
  export CARGO_TARGET_DIR="\$srcdir/target"

  cd "\$srcdir"

  # pake 会在当前目录生成 Tauri 工程并调用 cargo 编译
  pake "${URL}" \
    --name "${NAME}" \
    --app-version "${VER}" \
    --targets deb

  # 查找编译出的 ELF 可执行文件
  bin=""
  for candidate in \
    "\$srcdir/${NAME}/src-tauri/target/release/${NAME}" \
    "\$srcdir/${NAME}/src-tauri/target/release/pake-${NAME}" \
    "\$srcdir/src-tauri/target/release/${NAME}" \
    "\$srcdir/src-tauri/target/release/pake-${NAME}"
  do
    if [ -f "\$candidate" ]; then
      bin="\$candidate"
      break
    fi
  done

  if [ -z "\$bin" ]; then
    while IFS= read -r f; do
      if [ -f "\$f" ] && head -c 4 "\$f" | od -An -tx1 | grep -q '7f 45 4c 46'; then
        bin="\$f"
        break
      fi
    done < <(find "\$srcdir" -type f -executable 2>/dev/null || true)
  fi

  if [ -z "\$bin" ]; then
    echo "pake 构建失败，未找到二进制文件"
    exit 1
  fi

  echo "\$bin" > "\$srcdir/binary-path"
}

package() {
  bin=\$(cat "\$srcdir/binary-path")
  install -Dm755 "\$bin" "\$pkgdir/usr/bin/${NAME}"

  install -d "\$pkgdir/usr/share/applications"
  cat > "\$pkgdir/usr/share/applications/pake-${NAME}.desktop" <<DESKEOF
[Desktop Entry]
Name=${DISPLAY_NAME}
Comment=Pake desktop app for ${NAME}
Exec=/usr/bin/${NAME} %U
Icon=pake-${NAME}
Terminal=false
Type=Application
Categories=Network;Utility;
DESKEOF

  icon=\$(find "\$srcdir" -type f \( -iname 'icon.png' -o -iname '*.png' \) 2>/dev/null | head -n1 || true)
  if [ -n "\$icon" ]; then
    install -d "\$pkgdir/usr/share/icons/hicolor/256x256/apps"
    cp "\$icon" "\$pkgdir/usr/share/icons/hicolor/256x256/apps/pake-${NAME}.png"
  fi
}
PKGEOF

chown -R builder:builder "$WORK"
su - builder -c "cd '$WORK' && makepkg -s --noconfirm --cleanbuild"
cp "$WORK"/*.pkg.tar.zst "$OUTDIR/"
