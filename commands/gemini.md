---
description: Gemini(agy CLI, 구독 쿼터)에게 질문하고 답을 받아 정리
argument-hint: <질문 또는 요청>
allowed-tools: Bash(~/.claude/skills/gemini-agy/scripts/ask.sh:*)
---
`gemini-agy` 스킬의 규칙에 따라 아래 요청을 Gemini에게 보낸다.

요청: $ARGUMENTS

절차:
1. 요청에 미공개 원고·개인정보·키가 섞여 있으면 보내지 않고 사용자에게 알린다.
2. `~/.claude/skills/gemini-agy/scripts/ask.sh "<요청>"` 을 실행한다. (긴 입력은 `-s`로 stdin 전달)
3. Gemini 답을 그대로 붙이지 말고, 핵심을 정리해 보여준 뒤 "Gemini 답변 기반"임을 밝힌다. 사실·수치는 검증이 필요하다고 표시한다.
