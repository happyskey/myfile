#!/usr/bin/env bash
# 用法: ./match_sub.sh "/mnt/南方女王 (2016)" /path/to/B

set -euo pipefail

A_DIR="$1"
B_DIR="$2"

find "$A_DIR" -type f -name '*.strm' | while IFS= read -r strm; do
    base="$(basename "$strm" .strm)"

    ep_full="$(printf '%s\n' "$base" | grep -oE 'S[0-9]{1,3}E[0-9]{1,3}' | head -n1 || true)"
    if [[ -z "$ep_full" ]]; then
        echo "[跳过] 无法从 $strm 提取集数标识"
        continue
    fi

    strm_dir="$(dirname "$strm")"

    while IFS= read -r sub; do
        [[ -z "$sub" ]] && continue
        sub_ext="${sub##*.}"
        target="$strm_dir/$base.zh.$sub_ext"

        if [[ -e "$target" ]]; then
            echo "[已存在] $target"
            continue
        fi

        mv -- "$sub" "$target"
        echo "[移动] $sub -> $target"
    done < <(find "$B_DIR" -type f \( -iname '*.srt' -o -iname '*.ass' \) \
             -iname "*${ep_full}*" 2>/dev/null)
done