#!/usr/bin/env bash
set -euo pipefail

REPO="qingjian-team/qingjian"
BIN_PKGBUILD="qingjian-fcitx5-bin/PKGBUILD"
GIT_PKGBUILD="qingjian-fcitx5-git/PKGBUILD"
STATE="scripts/check-updates/.qingjian-commit"

json=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest") || {
  echo "qingjian: 无法获取 release"
  exit 0
}

tag=$(echo "$json" | jq -r '.tag_name // empty')
[ -n "$tag" ] || { echo "qingjian: 没有 release tag"; exit 0; }
ver="${tag#v}"

# 更新 bin PKGBUILD：版本变化时重置 pkgrel=1
python3 - "$BIN_PKGBUILD" "$ver" <<'PY'
import re, sys, pathlib

pkgbuild, ver = sys.argv[1:3]
p = pathlib.Path(pkgbuild)
text = p.read_text()
orig = text

m = re.search(r'^pkgver=([^\s#]+)', text, flags=re.M)
cur_ver = m.group(1) if m else ''

if cur_ver != ver:
    text = re.sub(r'^(pkgver=)[^\s#]+', lambda m: m.group(1) + ver, text, flags=re.M)
    text = re.sub(r'^(pkgrel=)[^\s#]+', lambda m: m.group(1) + '1', text, flags=re.M)
    p.write_text(text)
    print(f"qingjian-fcitx5-bin: 更新到 {ver}")
else:
    print(f"qingjian-fcitx5-bin: 已是最新 {ver}")
PY

# 更新 git PKGBUILD：版本变化重置 pkgrel；同版本但 main commit 变化则 pkgrel+1
commit=$(curl -fsSL "https://api.github.com/repos/${REPO}/commits/main" | jq -r '.sha // empty')

python3 - "$GIT_PKGBUILD" "$ver" "$commit" "$STATE" <<'PY'
import re, sys, pathlib

pkgbuild, ver, commit, state_file = sys.argv[1:5]
p = pathlib.Path(pkgbuild)
text = p.read_text()
orig = text

m = re.search(r'^pkgver=([^\s#]+)', text, flags=re.M)
cur_ver = m.group(1) if m else ''

m2 = re.search(r'^pkgrel=([0-9]+)', text, flags=re.M)
cur_rel = int(m2.group(1)) if m2 else 1

state_p = pathlib.Path(state_file)
old_commit = state_p.read_text().strip() if state_p.exists() else ''

if cur_ver != ver:
    text = re.sub(r'^(pkgver=)[^\s#]+', lambda m: m.group(1) + ver, text, flags=re.M)
    text = re.sub(r'^(pkgrel=)[^\s#]+', lambda m: m.group(1) + '1', text, flags=re.M)
    reason = f"version {cur_ver} -> {ver}"
elif commit and commit != old_commit:
    new_rel = cur_rel + 1
    text = re.sub(r'^(pkgrel=)[^\s#]+', lambda m: m.group(1) + str(new_rel), text, flags=re.M)
    reason = f"commit changed, pkgrel -> {new_rel}"
else:
    reason = "already up to date"

if text != orig:
    p.write_text(text)

print(f"qingjian-fcitx5-git: {reason}")

if commit:
    state_p.write_text(commit + "\n")
PY
