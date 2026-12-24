#!/usr/bin/env bash
set -euo pipefail

PKGBUILD="localai-launcher-bin/PKGBUILD"
API="https://api.github.com/repos/mudler/LocalAI/releases/latest"

json=$(curl -fsSL "$API") || { echo "localai-launcher-bin: API 失败"; exit 0; }
tag=$(echo "$json" | jq -r '.tag_name // empty')
[ -n "$tag" ] || exit 0
ver="${tag#v}"

asset="LocalAI-Launcher-x86_64.AppImage"
echo "$json" | jq -e --arg n "$asset" '.assets[] | select(.name==$n)' >/dev/null \
  || { echo "localai-launcher-bin: 未找到 $asset"; exit 0; }

get_val() {
  local key="$1"
  awk -F= -v k="$key" '$1==k {sub(/^[^=]*=/, ""); print; exit}' "$PKGBUILD" \
    | sed 's/#.*//' | tr -d ' \t\r\n'
}

cur_ver=$(get_val pkgver)
cur_sha=$(awk -F"'" '/^sha256sums=/{print $2; exit}' "$PKGBUILD" | tr -d ' \t\r\n')

get_sha() {
  local name="$1"
  local digest
  digest=$(echo "$json" | jq -r --arg n "$name" '.assets[] | select(.name==$n) | .digest // empty')
  if [ -n "$digest" ] && [[ "$digest" == sha256:* ]]; then
    echo "${digest#sha256:}"
    return 0
  fi

  # 优先下载官方的小 .sha256 文件
  local sha_url
  sha_url=$(echo "$json" | jq -r --arg n "${name}.sha256" \
    '.assets[] | select(.name==$n) | .browser_download_url')
  if [ -n "$sha_url" ] && [ "$sha_url" != "null" ]; then
    curl -fsSL "$sha_url" | awk '{print $1}' | head -n1
    return 0
  fi

  local url
  url=$(echo "$json" | jq -r --arg n "$name" '.assets[] | select(.name==$n) | .browser_download_url')
  [ -n "$url" ] && [ "$url" != "null" ] || return 1

  local tmp
  tmp=$(mktemp)
  curl -fsSL "$url" -o "$tmp" || { rm -f "$tmp"; return 1; }
  sha256sum "$tmp" | awk '{print $1}'
  rm -f "$tmp"
}

sha=$(get_sha "$asset") || exit 0

if [ "$cur_ver" = "$ver" ] && [ "$cur_sha" = "$sha" ]; then
  echo "localai-launcher-bin: 已是最新 ${ver}"
  exit 0
fi

python3 - "$PKGBUILD" "$ver" "$sha" <<'PY'
import re, sys, pathlib
pkgbuild, ver, sha = sys.argv[1:4]
p = pathlib.Path(pkgbuild)
text = p.read_text()
orig = text

text = re.sub(r'^(pkgver=)[^\s#]+', lambda m: m.group(1) + ver, text, flags=re.M)
text = re.sub(r'^(pkgrel=)[^\s#]+', lambda m: m.group(1) + '1', text, flags=re.M)
text = re.sub(
    r"^(sha256sums=\()[^)]*(\))",
    lambda m: f"{m.group(1)}'{sha}'{m.group(2)}",
    text,
    flags=re.M,
)

if text != orig:
    p.write_text(text)
    print(f"localai-launcher-bin: 更新到 {ver}")
else:
    print("localai-launcher-bin: 无变化")
PY
