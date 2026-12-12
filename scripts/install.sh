#!/bin/bash
# agy 위임 스킬·커맨드를 ~/.claude 에 설치한다 (macOS/Linux). 기존 파일은 .bak-날짜 로 백업.
set -euo pipefail
SRC="$(cd "$(dirname "$0")/.." && pwd)"; TS="$(date +%Y%m%d-%H%M%S)"
put() { # src dest
  mkdir -p "$(dirname "$2")"
  [ -e "$2" ] && ! cmp -s "$1" "$2" && cp "$2" "$2.bak-$TS"
  cp "$1" "$2"
}
for s in gemini-agy gemini-cli; do put "$SRC/skills/$s/SKILL.md" "$HOME/.claude/skills/$s/SKILL.md"; done
put "$SRC/skills/gemini-agy/scripts/ask.sh" "$HOME/.claude/skills/gemini-agy/scripts/ask.sh"
chmod +x "$HOME/.claude/skills/gemini-agy/scripts/ask.sh"
for c in gemini gemini-review; do put "$SRC/commands/$c.md" "$HOME/.claude/commands/$c.md"; done
BL="$HOME/.config/gemini-agy/blocklist"
[ -f "$BL" ] || { mkdir -p "$(dirname "$BL")"; cp "$SRC/config/blocklist.example" "$BL"; }
echo "설치 완료."
if command -v agy >/dev/null || [ -x "$HOME/.local/bin/agy" ]; then echo "agy 확인됨. 로그인이 안 되어 있으면 터미널에서 'agy'를 한 번 실행하세요."
else echo "agy가 없습니다: curl -fsSL https://antigravity.google/cli/install.sh | bash  후 'agy'로 로그인"; fi
echo "차단 목록 편집: $BL   |   Claude Code를 새로 시작하면 /gemini, /gemini-review 사용 가능"
