#!/usr/bin/env bash
set -euo pipefail

PKGBUILD="venera-next/PKGBUILD"
API="https://api.github.com/repos/CyrilPeng/Venera-Next/releases/latest"

json=$(curl -fsSL "$API") || {
  echo "venera-next: 无法访问 GitHub API，跳过"
  exit 0
}

tag=$(echo "$json" | jq -r '.tag_name // empty')
if [ -z "$tag" ]; then
  echo "venera-next: 未找到最新 release tag，跳过"
  exit 0
fi
ver="${tag#v}"

x86_name=$(echo "$json" | jq -r '.assets[].name' \
  | grep -E "^venera-next-${ver}-[0-9]+-x86_64\.pkg\.tar\.zst$" | head -n1 || true)
if [ -z "$x86_name" ]; then
  echo "venera-next: 未找到 x86_64 Arch 包，跳过"
  exit 0
fi

build=$(echo "$x86_name" \
  | sed -E "s/^venera-next-${ver}-([0-9]+)-x86_64\.pkg\.tar\.zst$/\1/")

aarch_name=$(echo "$json" | jq -r '.assets[].name' \
  | grep -E "^VeneraNext-${ver}\+[0-9]+-aarch64\.AppImage$" | head -n1 || true)

get_val() {
  local key="$1"
  awk -F= -v k="$key" '$1==k {sub(/^[^=]*=/, ""); print; exit}' "$PKGBUILD" \
    | sed 's/#.*//' | tr -d ' \t\r\n'
}

cur_ver=$(get_val pkgver)
cur_build=$(get_val _build)
cur_sha_x86=$(awk -F"'" '/^sha256sums_x86_64=/{print $2; exit}' "$PKGBUILD" | tr -d ' \t\r\n')
cur_sha_aarch=$(awk -F"'" '/^sha256sums_aarch64=/{print $2; exit}' "$PKGBUILD" | tr -d ' \t\r\n')

get_sha() {
  local name="$1"
  local digest
  digest=$(echo "$json" | jq -r --arg n "$name" \
    '.assets[] | select(.name==$n) | .digest // empty')
  if [ -n "$digest" ] && [[ "$digest" == sha256:* ]]; then
    echo "${digest#sha256:}"
    return 0
  fi

  local url
  url=$(echo "$json" | jq -r --arg n "$name" \
    '.assets[] | select(.name==$n) | .browser_download_url')
  if [ -z "$url" ] || [ "$url" = "null" ]; then
    return 1
  fi

  local tmp
  tmp=$(mktemp)
  if ! curl -fsSL "$url" -o "$tmp"; then
    rm -f "$tmp"
    return 1
  fi
  sha256sum "$tmp" | awk '{print $1}'
  rm -f "$tmp"
}

sha_x86=$(get_sha "$x86_name") || {
  echo "venera-next: 无法获取 x86_64 sha256，跳过"
  exit 0
}

sha_aarch="$cur_sha_aarch"
if [ -n "$aarch_name" ]; then
  sha_aarch=$(get_sha "$aarch_name") || {
    echo "venera-next: 无法获取 aarch64 sha256，跳过"
    exit 0
  }
fi

if [ "$cur_ver" = "$ver" ] \
  && [ "$cur_build" = "$build" ] \
  && [ "$cur_sha_x86" = "$sha_x86" ] \
  && { [ -z "$aarch_name" ] || [ "$cur_sha_aarch" = "$sha_aarch" ]; }
then
  echo "venera-next: 已是最新 ${ver} (build ${build})"
  exit 0
fi

echo "venera-next: 更新 ${cur_ver}-${cur_build} -> ${ver}-${build}"

python3 - "$PKGBUILD" "$ver" "$build" "$sha_x86" "$sha_aarch" "$aarch_name" <<'PY'
import re
import sys
import pathlib

pkgbuild, ver, build, sha_x86, sha_aarch, aarch_name = sys.argv[1:6]
p = pathlib.Path(pkgbuild)
text = p.read_text()
orig = text

def sub_line(text, pattern, repl):
    return re.sub(pattern, lambda m: repl, text, flags=re.M)

# 只替换值，保留后面的空格和中文注释
text = re.sub(r'^(pkgver=)[^\s#]+', lambda m: m.group(1) + ver, text, flags=re.M)
text = re.sub(r'^(_build=)[^\s#]+', lambda m: m.group(1) + build, text, flags=re.M)
text = re.sub(r'^(pkgrel=)[^\s#]+', lambda m: m.group(1) + '1', text, flags=re.M)

text = re.sub(
    r"^(sha256sums_x86_64=\()[^)]*(\))",
    lambda m: f"{m.group(1)}'{sha_x86}'{m.group(2)}",
    text,
    flags=re.M,
)

if aarch_name:
    text = re.sub(
        r"^(sha256sums_aarch64=\()[^)]*(\))",
        lambda m: f"{m.group(1)}'{sha_aarch}'{m.group(2)}",
        text,
        flags=re.M,
    )

if text != orig:
    p.write_text(text)
    print(f"venera-next: PKGBUILD 已更新到 {ver} (build {build})")
else:
    print("venera-next: PKGBUILD 内容无变化")
PY
