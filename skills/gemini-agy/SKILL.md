---
name: gemini-agy
description: Claude가 Bash로 agy(Antigravity CLI)를 직접 호출해 Gemini에게 일을 위임한다 — API 키·MCP 없이 개인 Google AI Pro/Ultra 구독 쿼터 사용, 자동화 가능. "Gemini에게 물어봐/시켜", "제미나이 두 번째 의견", "구독 쿼터로 Gemini", "agy로 자동화", /gemini, /gemini-review 요청 시 사용.
---

# Gemini 위임 (agy CLI + 커스텀 커맨드)

MCP 서버 없이 **래퍼 스크립트 한 개**로 동작한다. 로그인 정보는 `agy`가 `~/.gemini/`에 보관하므로 **API 키가 필요 없다**.

## 사전 조건 (필수)
`agy`가 **설치되고 로그인**되어 있어야 한다. 이 스킬·커맨드는 Gemini 자체가 아니라 PC에 설치된 `agy`를 호출하는 연결부이고, API 키를 쓰지 않으므로 **구글 계정 로그인이 곧 인증·쿼터**이기 때문이다. 로그인은 PC마다 따로 해야 한다.
```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash   # 설치
agy                                                            # 최초 1회 로그인 (사용자가 브라우저에서 직접)
```

## 구성
| 항목 | 위치 |
|---|---|
| 호출 래퍼 | `~/.claude/skills/gemini-agy/scripts/ask.sh` |
| 슬래시 커맨드 | `~/.claude/commands/gemini.md` (`/gemini`), `gemini-review.md` (`/gemini-review`) |
| 차단 목록 | `~/.config/gemini-agy/blocklist` (한 줄에 하나, 경로·프롬프트에 포함되면 전송 거부) |
| 사전 조건 | `agy` 설치·로그인 완료 (`agy` 한 번 실행). 상세는 `gemini-cli` 스킬 |

## 사용
```bash
ask.sh "질문"                          # 단발 질의
cat 초안.md | ask.sh -s "맞춤법 점검"    # stdin 내용을 뒤에 덧붙임 (-s 필수)
ask.sh -d ~/some/공개폴더 "이 폴더 구조 요약"   # 폴더 접근 허용(--add-dir)
ask.sh -o 결과.md -t 20 "긴 작업"       # 결과 저장, 대기 20분(기본 10)
```
- 실행은 매번 **빈 임시 폴더**에서 하여 현재 프로젝트를 임의로 읽지 못하게 한다. 폴더는 `-d`로 명시한 것만 열린다.
- `--dangerously-skip-permissions`는 쓰지 않는다.
- 비대화형이므로 stdin을 안 쓸 때는 `</dev/null`을 붙이면 안전하다.

## Claude가 자동으로 위임해도 되는 일
조사·요약, 공개 자료 번역/교정, 코드·문서 **두 번째 의견**, 아이디어 브레인스토밍, 대량 반복 작업(구독 쿼터로 비용 절감).
Claude가 직접 하는 일: 최종 판단, 파일 수정·git, 오케스트레이션. Gemini 답은 **초안**으로 취급하고 사실·수치는 검증한다.

## 위임 금지
- 미공개 원고, 공저자 공유 자료, 개인정보, 키·토큰, 고객 데이터. (구독 계정도 입력이 Google로 전송된다.)
- 차단 목록에 걸린 경로는 래퍼가 거부(종료코드 3)한다. 우회하지 말고 사용자에게 알린다.
- 파일 수정이 필요한 작업. `agy -p`의 도구 실행은 **샌드박스되지 않는다**.

## 자동화
- 스크립트·크론·launchd에서 `ask.sh "…" -o 결과.md`로 호출 (로그인 세션이 있는 사용자 계정으로 실행).
- 여러 건: `for f in 목록/*.txt; do ask.sh -o "out/$(basename $f)" "$(cat $f)" </dev/null; done`
- 쿼터 초과·인증 만료는 `agy` 오류가 그대로 출력된다. 만료 시 터미널에서 `agy` 재로그인.
- 한 번에 길게 걸리는 작업은 Claude의 Bash `run_in_background`로 실행한다.

## 오류 대응
| 증상 | 조치 |
|---|---|
| 종료코드 127 / 인증 오류 / 다른 PC에서 안 됨 | **agy 미설치·미로그인이 가장 흔한 원인.** 터미널에서 `curl -fsSL https://antigravity.google/cli/install.sh | bash` 후 `agy`로 로그인 (Gemini 데스크톱 앱과 무관) |
| 이미지 생성만 429 | 무료 API 키 경로(MCP)로 호출된 것. agy 경로 사용, API 키 MCP는 끄기 |
| 설치 명령이 `Blocked by auto mode` | 승인 대기. 허용하거나 사용자가 터미널에서 직접 실행 |
| 종료코드 3 | 차단 목록 해당. 보내지 말 것 |
| 응답이 안 끝남 | stdin을 안 쓸 때 `</dev/null`, `-t`로 대기 늘리기 |
| 인증 오류/쿼터 | 터미널에서 `agy` 재로그인 / 한도 리셋 대기 |

## MCP 방식과의 관계
`gemini-mcp`(API 키·MCP)와 `gemini-cli`(MCP+agy)는 대안으로 남아 있다. 이 스킬이 기본 경로이며 MCP 서버 등록은 필요 없다.
