#!/bin/zsh
# Hermes に独立レビューを1回頼む。usage: tools/hermes_review.sh <質問ファイル> <出力ファイル>
# 質問ファイルの作り方は docs/operations/skill-improvement-loop.md の「Hermes レビュー」を見る。
set -u
Q=$1; OUT=$2
[ -f "$Q" ] || { echo "質問ファイルがありません: $Q" >&2; exit 2; }
# 空のフォルダーで動かし、Hermes がリポジトリのルールを読み込まないようにする
WORK=$(mktemp -d)
cd "$WORK" && hermes chat --query-file "$Q" -Q -t vision --in "$WORK" -m gpt-6.2-sol --provider openai-codex --ignore-rules --max-turns 6 --run-budget 500 > "$OUT" 2>&1
code=$?
sed -i '' '/^session_id/d' "$OUT"
echo "exit=$code"
exit $code
