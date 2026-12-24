#!/usr/bin/env bash
set -euo pipefail

TEMPLATE="pake/_template/PKGBUILD.in"
APPS_FILE="pake-apps.txt"
VERSION_FILE="pake/.pake-version"

PAKE_VERSION="${1:-}"
if [ -z "$PAKE_VERSION" ]; then
  if [ -f "$VERSION_FILE" ]; then
    PAKE_VERSION=$(cat "$VERSION_FILE")
  else
    PAKE_VERSION=$(curl -fsSL https://registry.npmjs.org/pake-cli/latest | jq -r '.version')
  fi
fi

echo "Syncing Pake PKGBUILDs for pake-cli ${PAKE_VERSION}"

python3 - "$TEMPLATE" "$APPS_FILE" "$VERSION_FILE" "$PAKE_VERSION" <<'PY'
import pathlib
import sys

template_path = pathlib.Path(sys.argv[1])
apps_path = pathlib.Path(sys.argv[2])
version_path = pathlib.Path(sys.argv[3])
pake_version = sys.argv[4]

template = template_path.read_text()
lines = apps_path.read_text().splitlines()

wanted = set()

for line in lines:
    line = line.strip()
    if not line or line.startswith('#'):
        continue

    parts = [p.strip() for p in line.split('|')]
    if len(parts) < 5:
        print(f"警告：跳过格式不完整的行：{line}")
        continue

    name, url, display_name, display_en, display_zh = parts[:5]
    if not name or not url:
        continue

    wanted.add(name)

    out_dir = pathlib.Path('pake') / name
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / 'PKGBUILD'

    content = template
    content = content.replace('@NAME@', name)
    content = content.replace('@URL@', url)
    content = content.replace('@DISPLAY_NAME@', display_name)
    content = content.replace('@DISPLAY_EN@', display_en)
    content = content.replace('@DISPLAY_ZH@', display_zh)
    content = content.replace('@PAKE_VERSION@', pake_version)

    if out_path.exists() and out_path.read_text() == content:
        continue

    out_path.write_text(content)
    print(f"更新 pake/{name}/PKGBUILD")

# 提示已从 pake-apps.txt 移除但目录还在的应用（不自动删除）
pake_dir = pathlib.Path('pake')
for child in sorted(pake_dir.iterdir()):
    if not child.is_dir() or child.name == '_template':
        continue
    if child.name not in wanted:
        print(f"提示：pake/{child.name}/ 已不在 pake-apps.txt 中，可手动删除")

version_path.write_text(pake_version + "\n")
PY

echo "Done. Current pake-cli version: ${PAKE_VERSION}"
