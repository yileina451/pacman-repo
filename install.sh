#!/bin/sh
set -eu

# ============================================================
# yileina Pacman 仓库一键配置脚本
# 用法:
#   curl -fsSL https://raw.githubusercontent.com/yileina451/pacman-repo/main/install.sh | sudo sh
# 或启用 Pages 后:
#   curl -fsSL https://yileina451.github.io/pacman-repo/install.sh | sudo sh
# ============================================================

REPO_NAME="yileina-repo"
REPO_SERVER="https://github.com/yileina451/pacman-repo/releases/download/pacman-repo"
GPG_KEY_URL="https://raw.githubusercontent.com/yileina451/pacman-repo/main/yileina-keyring/yileina.gpg"
EXPECTED_FPR="30C4BEC3D0412A7B796C13AE328EC782E1D2D49F"

# ---- 检查权限 ----
if [ "$(id -u)" -ne 0 ]; then
    echo "请使用 sudo 运行此脚本：curl -fsSL ... | sudo sh" >&2
    exit 1
fi

# ---- 检查 curl ----
if ! command -v curl >/dev/null 2>&1; then
    echo "错误：未找到 curl，请先安装 curl。" >&2
    exit 1
fi

# ---- 检查是否为 Arch Linux ----
if [ ! -f /etc/arch-release ]; then
    echo "错误：此脚本仅支持 Arch Linux 及其衍生版（如 CachyOS、EndeavourOS）。" >&2
    exit 1
fi

# ---- 确保 gnupg 可用 ----
if ! command -v gpg >/dev/null 2>&1; then
    echo "==> 安装 gnupg..."
    pacman -S --needed --noconfirm gnupg
fi

# ---- 下载公钥 ----
TMPKEY="$(mktemp)"
trap 'rm -f "$TMPKEY"' EXIT

echo "==> 下载仓库公钥..."
curl -fsSL "$GPG_KEY_URL" -o "$TMPKEY"

# ---- 验证指纹 ----
ACTUAL_FPR="$(gpg --show-keys --with-colons "$TMPKEY" 2>/dev/null | awk -F: '/^fpr:/ {print $10; exit}')"
if [ -z "$ACTUAL_FPR" ]; then
    echo "错误：无法从公钥文件中读取指纹。" >&2
    exit 1
fi

if [ "$ACTUAL_FPR" != "$EXPECTED_FPR" ]; then
    echo "错误：公钥指纹不匹配！" >&2
    echo "预期: $EXPECTED_FPR" >&2
    echo "实际: $ACTUAL_FPR" >&2
    exit 1
fi
echo "==> 公钥指纹验证通过：$ACTUAL_FPR"

# ---- 导入并本地信任密钥 ----
echo "==> 导入公钥到 pacman-keyring..."
pacman-key --add "$TMPKEY"
pacman-key --lsign-key "$EXPECTED_FPR"

# ---- 检查 pacman.conf 是否已有该仓库 ----
if grep -q "^\[$REPO_NAME\]" /etc/pacman.conf; then
    echo "==> pacman.conf 中已存在 [$REPO_NAME]，跳过写入。"
else
    echo "==> 将 [$REPO_NAME] 写入 /etc/pacman.conf..."
    printf '\n[%s]\nSigLevel = Required TrustedOnly\nServer = %s\n' \
        "$REPO_NAME" "$REPO_SERVER" >> /etc/pacman.conf
fi

# ---- 同步数据库并安装 keyring ----
echo "==> 同步 pacman 数据库..."
pacman -Syu --noconfirm

echo "==> 安装 yileina-keyring..."
pacman -S --needed --noconfirm yileina-keyring

echo
echo "✅ 仓库配置完成！现在可以安装软件包"
