#!/usr/bin/env bash
# 文件名：clean_strm_dirs.sh
# 用法：./clean_strm_dirs.sh <目录> [--delete]
# 示例：./clean_strm_dirs.sh /mnt/disk/xiaoyadata/xiaoya/ISO/电影
#       ./clean_strm_dirs.sh /mnt/disk/xiaoyadata/xiaoya/ISO/电影 --delete

set -euo pipefail

# ========== 参数检查 ==========
if [[ $# -lt 1 ]]; then
    echo "用法: $0 <目录> [--delete]" >&2
    exit 1
fi

BASE_DIR="$1"
DELETE_FLAG="${2:-}"

if [[ ! -d "$BASE_DIR" ]]; then
    echo "错误: 目录不存在: $BASE_DIR" >&2
    exit 1
fi

PATTERNS_FILE="/tmp/patterns.txt"
DELETE_LIST="/tmp/to_delete.txt"

# ========== 生成模式文件 ==========
cat > "$PATTERNS_FILE" <<'EOF'
我的115分享/电影/原盘合集/原盘精选1/
我的115分享/电影/原盘合集/原盘精选2/
我的115分享/电影/原盘合集/原盘精选3/
我的115分享/电影/原盘合集/原盘精选4/
我的115分享/电影/原盘合集/原盘精选5/
我的115分享/电影/原盘合集/原盘精选6/
我的115分享/电影/原盘合集/原盘精选7/
我的115分享/电影/原盘合集/原盘精选8/
我的115分享/电影/原盘合集/原盘精选9/
我的115分享/电影/原盘合集/原盘精选10/
我的115分享/电影/原盘合集/原盘精选11/
我的115分享/电影/原盘合集/原盘精选12/
我的115分享/电影/原盘合集/原盘精选13/
我的115分享/电影/原盘合集/原盘精选14/
我的115分享/电影/Remux合集/更新合集1/
我的115分享/电影/Remux合集/更新合集2/
我的115分享/电影/Remux合集/更新合集3/
我的115分享/电影/Remux合集/更新合集4/
我的115分享/电影/Remux合集/更新合集5/
我的115分享/电影/Remux合集/更新合集6/
我的115分享/电影/Remux合集/更新合集7/
我的115分享/电影/Remux合集/更新合集8/
我的115分享/电影/Remux合集/更新合集9/
我的115分享/电影/Remux合集/更新合集10/
我的115分享/电影/Remux合集/更新合集11/
我的115分享/电影/Remux合集/更新合集13/
我的115分享/电影/原盘合集/按字母分类/
我的115分享/电影/原盘合集/碟影合集/
我的115分享/电影/电影/香港原盘/
我的115分享/电影/韩国原盘2/
我的115分享/电影/韩国原盘/
我的115分享/豆瓣TOP250/
我的115分享/电影/泰国恐怖片/
我的115分享/电影/Remux合集/合集2/
我的115分享/综艺/国产综艺3/
我的115分享/综艺/真人秀/
我的115分享/纪录片/纪录片/
我的115分享/电视剧/欧美剧/
我的115分享/电影/2025/
EOF

# ========== 查找 ==========
cd "$BASE_DIR"

find . -name "*.strm" -exec grep -lF -f "$PATTERNS_FILE" {} + \
  | awk -F/ '{NF--; print}' OFS=/ | sort -u > "$DELETE_LIST"

echo "========== 待删除目录列表 =========="
cat "$DELETE_LIST"
echo "===================================="
echo "共 $(wc -l < "$DELETE_LIST") 个目录"

# ========== 删除（需显式 --delete） ==========
if [[ "$DELETE_FLAG" == "--delete" ]]; then
    echo "开始删除..."
    xargs -r -d '\n' rm -rf -- < "$DELETE_LIST"
    echo "删除完成。"
else
    echo "当前为预览模式，未删除。确认无误后执行："
    echo "  $0 \"$BASE_DIR\" --delete"
fi
