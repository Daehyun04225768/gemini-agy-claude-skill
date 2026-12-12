---
description: 파일 또는 변경사항을 Gemini에게 보내 두 번째 의견(리뷰)을 받는다
argument-hint: <파일경로 또는 "diff"> [관점]
allowed-tools: Bash(~/.claude/skills/gemini-agy/scripts/ask.sh:*), Bash(git diff:*), Read
---
대상과 관점: $ARGUMENTS

절차:
1. 대상이 `diff`면 `git diff`를, 파일이면 내용을 읽는다. 경로·내용이 `~/.config/gemini-agy/blocklist` 항목(미공개 원고·공유 자료 등 사용자가 지정한 항목)에 걸리거나 비공개 자료면 중단하고 사용자에게 알린다.
2. 내용을 `ask.sh -s "다음을 리뷰해 줘: 버그·위험·개선점을 우선순위순으로, 근거와 함께"` 의 stdin으로 전달한다.
3. Gemini 지적을 내 판단과 대조해 **타당한 것/불확실한 것/틀린 것**으로 나눠 보고한다. 파일은 수정하지 않는다.
