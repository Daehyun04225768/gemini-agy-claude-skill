# Gemini × Claude Code — agy CLI 위임 스킬 (API 키·MCP 없이)

Claude Code가 **Antigravity CLI(`agy`)** 를 Bash로 직접 호출해 Gemini에게 일을 위임하는 스킬과 슬래시 커맨드 모음입니다. **API 키가 필요 없고**, 로그인된 개인 **Google AI Pro/Ultra 구독 쿼터**를 사용하며, 스크립트·크론으로 자동화할 수 있습니다.

[English](README.en.md) | **한국어**

> English summary: Claude Code skills + slash commands (`/gemini`, `/gemini-review`) that delegate tasks to Gemini through the Antigravity CLI (`agy`) — no API key, no MCP server, uses your personal Google AI Pro/Ultra subscription quota. Includes a privacy blocklist and automation examples.

## 왜 이 방식인가
- 2026-06-18부터 Google AI Free/Pro/Ultra 개인 계정의 Gemini CLI가 종료되고 Antigravity CLI(`agy`)로 대체되었습니다.
- MCP 서버·API 키 결제 없이 구독 로그인만으로 동작합니다.
- 래퍼 스크립트 한 개라서 구조가 단순하고 점검하기 쉽습니다.

## 사전 준비 (필수): agy 설치 + 로그인
이 저장소의 스킬과 커맨드는 **Gemini를 직접 담고 있지 않습니다.** 내 PC에 설치된 `agy`를 호출하는 얇은 연결부일 뿐이라, `agy`가 설치되고 로그인되어 있어야만 동작합니다.

| 필요한 것 | 이유 |
|---|---|
| **`agy` 설치** | 스킬·커맨드가 실제로 실행하는 프로그램이 `agy`입니다. 없으면 호출할 대상이 없습니다(종료코드 127). |
| **`agy` 로그인 (AI Pro/Ultra 계정)** | API 키를 쓰지 않으므로 **구글 계정 로그인이 곧 인증**이고, 사용량은 그 계정의 구독 쿼터로 처리됩니다. 로그인하지 않으면 인증 오류가 납니다. |
| **PC마다 각각 설치·로그인** | 로그인 정보는 `agy`가 그 PC에 저장합니다. 다른 PC로 저장소를 복제해도 로그인은 따라오지 않습니다. |

## 설치
요구 사항: macOS/Linux, [Claude Code](https://claude.com/claude-code), `agy`(로그인 완료)

```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash   # agy 설치
agy                                                            # 최초 1회 브라우저 로그인 (AI Pro 계정)

git clone https://github.com/Daehyun04225768/gemini-agy-claude-skill.git
cd gemini-agy-claude-skill && ./scripts/install.sh
```
Claude Code를 새로 시작하면 커맨드가 보입니다.

## 사용
```
/gemini 인스타그램 릴스 광고 훅 문구 아이디어 10개
/gemini-review diff
/gemini-review src/app.py 보안 위주로
```
"Gemini에게 물어봐", "제미나이 두 번째 의견 받아줘"처럼 말해도 스킬이 자동으로 위임합니다.

터미널 직접 호출:
```bash
~/.claude/skills/gemini-agy/scripts/ask.sh "질문"
cat 초안.md | ~/.claude/skills/gemini-agy/scripts/ask.sh -s "맞춤법 점검"
~/.claude/skills/gemini-agy/scripts/ask.sh -d ./public-docs -o 결과.md -t 20 "폴더 요약"
```
| 옵션 | 의미 |
|---|---|
| `-s` | stdin 내용을 프롬프트 뒤에 덧붙임 |
| `-d 폴더` | 해당 폴더 접근 허용(`--add-dir`), 반복 가능 |
| `-o 파일` | 결과를 파일로 저장 |
| `-t 분` | 대기 시간(기본 10) |

## 문제 해결
안 될 때 가장 먼저 **`agy` 설치·로그인 여부**(위 사전 준비)를 확인하세요. 실제로 다른 PC에서 안 되던 것이 설치와 로그인만으로 바로 해결된 사례가 있습니다.

| 증상 | 원인 | 해결 |
|---|---|---|
| `agy를 찾을 수 없습니다` (종료코드 127) | `agy` 미설치 | 아래 설치 명령 실행 |
| 인증 오류, 응답 없음 | `agy` 미로그인 | 터미널에서 `agy` 실행 → 브라우저로 AI Pro 계정 로그인 |
| 이미지 생성만 `Rate limit reached`(429) 반복 | `agy`가 아니라 **무료 API 키 경로**(MCP 등)로 호출됨. 무료 키는 이미지 모델 한도가 없음 | `agy` 경로로 요청. API 키 MCP가 켜져 있으면 끄기 |
| Claude Code에서 설치 명령이 `Blocked by auto mode` | 인터넷 스크립트 실행이라 승인이 필요한 것(설치 실패 아님) | 승인 화면에서 허용하거나 **터미널에서 직접 실행** |

```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash   # 설치 (~/.local/bin/agy)
agy                                                            # 최초 1회 로그인
~/.local/bin/agy -p "연결 성공이라고만 답해줘"                  # 확인
```
Gemini 데스크톱 앱 설치 여부와는 무관합니다. 필요한 것은 `agy` 설치와 로그인뿐입니다.

## 안전장치
- **차단 목록** `~/.config/gemini-agy/blocklist`: 경로나 프롬프트에 포함되면 전송을 거부합니다(종료코드 3). 비공개 자료 키워드를 넣어 두세요.
- 매번 **빈 임시 폴더**에서 실행해 현재 프로젝트를 임의로 읽지 못하게 합니다.
- `--dangerously-skip-permissions`는 사용하지 않습니다.
- `agy -p`는 도구 실행이 샌드박스되지 않으므로 파일 수정 작업은 맡기지 마세요.
- 입력은 Google로 전송됩니다. 기밀·개인정보·미공개 원고는 보내지 마세요.

## 자동화
```bash
for f in prompts/*.txt; do
  ~/.claude/skills/gemini-agy/scripts/ask.sh -o "out/$(basename "$f")" "$(cat "$f")" </dev/null
done
```
크론/launchd에서는 로그인 세션이 있는 사용자 계정으로 실행하세요. 인증이 만료되면 터미널에서 `agy`를 다시 실행합니다.

## 구성
| 경로 | 내용 |
|---|---|
| `skills/gemini-agy/` | 위임 스킬 + `scripts/ask.sh` 래퍼 |
| `skills/gemini-cli/` | agy/`gemini-mcp-tool`(MCP) 설치·설정 안내 |
| `commands/` | `/gemini`, `/gemini-review` |
| `config/blocklist.example` | 차단 목록 예시 |

## 관련
API 키 방식(MCP): [gemini-mcp-claude-skill](https://github.com/Daehyun04225768/gemini-mcp-claude-skill)

## 면책
비공식 커뮤니티 프로젝트이며 Google·Anthropic과 무관합니다. 구독 약관과 데이터 사용 정책은 직접 확인하세요.

## 라이선스
MIT
