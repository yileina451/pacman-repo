#!/usr/bin/env bash
set -euo pipefail

# 用法: publish-pacman-repo.sh <pkg_dir>
# 需要环境变量: GPG_PRIVATE_KEY (base64), GPG_PASSPHRASE
PKG_DIR="${1:?missing pkg dir}"
REPO_NAME="yileina-repo"
BASE_URL="https://github.com/yileina451/pacman-repo/releases/download/pacman-repo"

mkdir -p /root/.gnupg
chmod 700 /root/.gnupg

printf '%s' "${GPG_PRIVATE_KEY:?missing GPG_PRIVATE_KEY}" \
  | tr -d '\r\n ' | base64 -d | gpg --batch --import

KEY_ID=$(gpg --list-secret-keys --with-colons | awk -F: '/^fpr:/ {print $10; exit}')
test -n "$KEY_ID"
echo "Using KEY_ID=$KEY_ID"

printf '%s:6:\n' "$KEY_ID" | gpg --import-ownertrust

PASS=$(printf '%s' "${GPG_PASSPHRASE:?missing GPG_PASSPHRASE}" | tr -d '\r\n')

cd "$PKG_DIR"
shopt -s nullglob
pkgs=(*.pkg.tar.zst)
if [ ${#pkgs[@]} -eq 0 ]; then
  echo "没有找到 .pkg.tar.zst"
  exit 1
fi

# 删除本地旧数据库，然后从 Release 下载现有数据库做增量合并
rm -f "${REPO_NAME}.db" "${REPO_NAME}.db.sig" \
      "${REPO_NAME}.db.tar.gz" "${REPO_NAME}.db.tar.gz.sig"

if curl -fsSL "$BASE_URL/${REPO_NAME}.db.tar.gz" -o "${REPO_NAME}.db.tar.gz"; then
  echo "找到现有数据库，开始增量合并"
else
  echo "未找到现有数据库，创建新数据库"
  rm -f "${REPO_NAME}.db.tar.gz"
fi

# 给新包生成 detached signature
for pkg in "${pkgs[@]}"; do
  gpg --batch --yes --pinentry-mode loopback \
    --passphrase "$PASS" \
    --detach-sign -u "$KEY_ID" "$pkg"
done

# 合并到数据库
repo-add "${REPO_NAME}.db.tar.gz" "${pkgs[@]}"

rm -f "${REPO_NAME}.db" "${REPO_NAME}.db.sig"
cp "${REPO_NAME}.db.tar.gz" "${REPO_NAME}.db"

# 给数据库签名
gpg --batch --yes --pinentry-mode loopback \
  --passphrase "$PASS" \
  --detach-sign -u "$KEY_ID" "${REPO_NAME}.db.tar.gz"
cp "${REPO_NAME}.db.tar.gz.sig" "${REPO_NAME}.db.sig"

ls -lh "${REPO_NAME}".db* *.pkg.tar.zst *.pkg.tar.zst.sig
