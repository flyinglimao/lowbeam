#!/usr/bin/env bash
# 由 git tag（vX.Y.Z）計算 build-name 與 versionCode。
#
#   versionCode = X*10000 + Y*100 + Z      例：v1.2.3 -> 10203
#
# 用法：
#   scripts/version-from-tag.sh v1.2.3
#   -> 印出兩行：  BUILD_NAME=1.2.3  /  BUILD_NUMBER=10203
#
# Y、Z 必須在 0–99（超過會和下一個版號的 versionCode 撞在一起，所以直接拒絕）。
set -euo pipefail

tag="${1:-}"
if [[ ! "$tag" =~ ^v([0-9]+)\.([0-9]+)\.([0-9]+)$ ]]; then
  echo "tag 格式必須是 vX.Y.Z（收到：'${tag}'）" >&2
  exit 1
fi

x=$((10#${BASH_REMATCH[1]}))
y=$((10#${BASH_REMATCH[2]}))
z=$((10#${BASH_REMATCH[3]}))

if (( y > 99 || z > 99 )); then
  echo "版號的 Y、Z 不可以超過 99（收到：$tag）" >&2
  exit 1
fi

code=$(( x * 10000 + y * 100 + z ))
# Android versionCode 上限 2100000000。
if (( code < 1 || code > 2100000000 )); then
  echo "versionCode 超出範圍：$code" >&2
  exit 1
fi

echo "BUILD_NAME=${x}.${y}.${z}"
echo "BUILD_NUMBER=${code}"
