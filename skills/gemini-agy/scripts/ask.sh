#!/bin/bash
# Gemini(agy CLI) 단발 호출 래퍼. API 키 없이 로그인된 구독 계정 쿼터 사용.
# 사용: ask.sh [-s] [-d 폴더]... [-o 출력파일] [-t 분] "프롬프트"   (-s: stdin 내용을 프롬프트 뒤에 덧붙임)
set -uo pipefail
AGY="${AGY_CLI_PATH:-$(command -v agy || echo "$HOME/.local/bin/agy")}"
[ -x "$AGY" ] || { echo "agy를 찾을 수 없습니다. 설치: curl -fsSL https://antigravity.google/cli/install.sh | bash" >&2; exit 127; }
BL="$HOME/.config/gemini-agy/blocklist"
dirs=(); out=""; tmin=10; use_stdin=0
while getopts "sd:o:t:" o; do case $o in
  d) dirs+=("$(cd "$OPTARG" 2>/dev/null && pwd || echo "$OPTARG")");;
  s) use_stdin=1;; o) out="$OPTARG";; t) tmin="$OPTARG";;
  *) echo "usage: ask.sh [-s] [-d dir] [-o file] [-t min] prompt" >&2; exit 2;; esac; done
shift $((OPTIND-1))
prompt="$*"
if [ "$use_stdin" = 1 ]; then stdin_txt="$(cat)"; [ -n "$stdin_txt" ] && prompt="$prompt"$'\n\n'"$stdin_txt"; fi
[ -n "$prompt" ] || { echo "프롬프트가 비어 있습니다." >&2; exit 2; }
# 차단 목록 검사: 지정 폴더와 프롬프트 속 경로 모두
if [ -f "$BL" ]; then
  while IFS= read -r pat; do [ -z "$pat" ] && continue
    for d in "${dirs[@]:-}"; do case "$d" in *"$pat"*) echo "차단: '$pat' 포함 경로는 Gemini로 보내지 않습니다 ($d)" >&2; exit 3;; esac; done
    case "$prompt" in *"$pat"*) echo "차단: 프롬프트에 '$pat'가 포함되어 있습니다. 미공개 원고 자료는 보내지 않습니다. 정말 필요하면 사용자가 직접 실행하세요." >&2; exit 3;; esac
  done < "$BL"
fi
args=(-p "$prompt" --print-timeout "${tmin}m")
for d in "${dirs[@]:-}"; do [ -n "$d" ] && args+=(--add-dir "$d"); done
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT   # 프로젝트가 아닌 빈 폴더에서 실행
cd "$work"
if [ -n "$out" ]; then "$AGY" "${args[@]}" </dev/null | tee "$out"; else "$AGY" "${args[@]}" </dev/null; fi
