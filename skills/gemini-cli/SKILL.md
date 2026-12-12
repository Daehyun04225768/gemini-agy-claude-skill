---
name: gemini-cli
description: API 키 없이 Google AI Pro/Ultra 구독 로그인(Antigravity CLI `agy`)으로 Gemini를 쓰는 방법 — 터미널에서 직접 호출하거나 gemini-mcp-tool로 Claude Desktop에 연결. "agy", "Gemini CLI", "구독 계정으로 Gemini", "API 키 없이 Gemini", "gemini-mcp-tool", "spawn npx ENOENT" 요청 시 사용.
---

# Gemini CLI 방식 (구독 로그인, API 키 불필요)

API 키 방식은 `gemini-mcp` 스킬 참고. 이 스킬은 **CLI에 구글 계정으로 로그인**해 구독 한도로 쓰는 방식이다.

## 먼저 알 것 (2026-06-18 변경)
- Google AI **Free / Pro / Ultra** 개인 계정의 Gemini CLI(`@google/gemini-cli`)는 **종료**되었고 후속은 **Antigravity CLI(`agy`)**.
- 따라서 `npm install -g @google/gemini-cli`는 **하지 않는다**. (Enterprise/유료 API 키 사용자만 예외: `GEMINI_MCP_BACKEND=gemini`)
- `gemini-mcp-tool`은 2026-06-18 이후 `agy` 백엔드를 자동 선택한다.

## 1. agy 설치·로그인
```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash   # 설치 (macOS/Linux)
agy                                                            # 최초 1회: 브라우저가 열리면 AI Pro 구독 계정으로 로그인
```
확인: `agy -p "한국어로 '연결 성공'이라고만 답해줘"` → `연결 성공` 출력.
설치 위치 확인: `which agy` (기본 `~/.local/bin/agy`). 로그인 정보는 `~/.gemini/` 아래 로컬 저장.

## 2. 터미널에서 직접 쓰기
| 목적 | 명령 |
|---|---|
| 한 번 묻고 종료 | `agy -p "질문"` |
| 직전 대화 이어가기 | `agy -c` / `agy --conversation <ID>` |
| 다른 폴더 접근 허용 | `agy --add-dir <경로> -p "…"` |
| 터미널 제한 모드 | `agy --sandbox -p "…"` |
| 응답 대기 시간 | `--print-timeout 10m` (기본 5m) |
| 인터랙티브 시작 | `agy -i "초기 프롬프트"` |
| 업데이트 / 변경 내역 | `agy update` / `agy changelog` |

`--dangerously-skip-permissions`는 **사용하지 않는다**(모든 도구 실행 자동 승인).

## 3. Claude Desktop에 MCP로 연결
`~/Library/Application Support/Claude/claude_desktop_config.json`의 `mcpServers`에 **병합**(기존 항목 유지, 먼저 백업):
```json
"gemini-cli": {
  "command": "/opt/homebrew/bin/npx",
  "args": ["-y", "gemini-mcp-tool"],
  "env": {
    "PATH": "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin",
    "AGY_CLI_PATH": "/Users/<사용자명>/.local/bin/agy"
  }
}
```
- Desktop은 셸 PATH를 상속하지 않아 `agy`(`~/.local/bin`)를 못 찾는다 → **`AGY_CLI_PATH` 필수**.
- `spawn npx ENOENT` → `command`를 `which npx` 절대경로로.
- 저장 후 **⌘Q로 완전 종료 → 재실행**.
- 선택 환경변수: `GEMINI_MCP_TIMEOUT`(분, 기본 45), `GEMINI_MCP_BACKEND`(`gemini`|`agy`).
- API 키 서버(`gemini`)와 이름만 다르면 **동시에 등록 가능**.

## 제공 도구 (실측, gemini-mcp-tool 1.1.8)
`ask-gemini`(질문·파일 분석, `@경로` 문법), `brainstorm`, `ping`, `Help`, `fetch-chunk`(긴 응답 분할 수신).
README의 `/analyze`·`/sandbox` 슬래시 명령은 클라이언트에 따라 보이지 않을 수 있다 → 자연어로 "Gemini에게 ~를 분석시켜줘"라고 요청.
예: `ask-gemini` + `prompt: "@src/ 구조를 요약해줘"`.

## 한계·주의
- `agy` 출력 모드는 **실험적**이며 **Gemini 3.5 Flash 고정**. `model` 지정은 무시될 수 있다(도구가 안내문 표시).
- `-p` 모드에서는 **도구 실행이 샌드박스되지 않는다**. `/sandbox`라는 이름이어도 안전한 격리를 가정하지 말 것.
- `@파일`/`--add-dir`로 넘긴 내용은 Google로 전송된다. **미공개 원고·공저자 공유 자료·개인정보는 넘기지 않는다**(구독 계정도 약관상 데이터 사용 가능성 확인 필요).
- 구독 한도 초과·인증 오류는 `agy` 오류가 그대로 표시된다. 인증 만료 시 터미널에서 `agy`를 다시 실행해 로그인.
- 응답이 느릴 수 있다(첫 호출 수십 초).

## 문제 해결
| 증상 | 조치 |
|---|---|
| `spawn npx ENOENT` | `command`를 `/opt/homebrew/bin/npx` 절대경로로 |
| agy를 못 찾음 | `env.AGY_CLI_PATH` 지정 |
| 인증 오류 | 터미널에서 `agy` 실행 후 재로그인 |
| "Gemini CLI was retired" 경고 | 정상 안내. agy로 동작 중 |
| 도구가 안 보임 | Desktop 완전 종료 후 재실행, 설정 → 개발자에서 상태 확인 |

## Claude의 작업 규칙
- 설정 JSON은 항상 백업 후 병합. 사용자 승인 없이 기존 `mcpServers` 항목을 바꾸지 않는다.
- 로그인(OAuth)은 사용자가 브라우저에서 직접 한다. 대신 인증하지 않는다.
- 출처 확인: 공식 안내 https://goo.gle/gemini-cli-migration , https://github.com/jamubc/gemini-mcp-tool
