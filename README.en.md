# Gemini × Claude Code — agy CLI Delegation Skills (No API Key, No MCP)

**English** | [한국어](README.md)

Skills and slash commands (`/gemini`, `/gemini-review`) that let Claude Code delegate tasks to Gemini by calling the **Antigravity CLI (`agy`)** directly through Bash. **No API key needed.** It uses the quota of your personal **Google AI Pro/Ultra subscription** (via your logged-in `agy`) and can be automated with scripts or cron.

## Why this approach
- Since 2026-06-18, the Gemini CLI for personal Google AI Free/Pro/Ultra accounts has been retired and replaced by the Antigravity CLI (`agy`).
- It works with just your subscription login: no MCP server, no paid API key.
- One wrapper script, so the structure is simple and easy to audit.

## Prerequisite (required): install `agy` and log in
The skills and commands in this repo **do not contain Gemini themselves.** They are a thin layer that calls the `agy` installed on your machine, so they only work when `agy` is installed and logged in.

| What you need | Why |
|---|---|
| **Install `agy`** | `agy` is the program the skills and commands actually run. Without it there is nothing to call (exit code 127). |
| **Log in to `agy` (AI Pro/Ultra account)** | No API key is used, so **your Google account login is the authentication**, and usage is billed against that account's subscription quota. Without login you get authentication errors. |
| **Do it on every PC** | `agy` stores the login on that PC. Cloning this repo to another PC does not carry the login over. |

## Install
Requirements: macOS/Linux, [Claude Code](https://claude.com/claude-code), `agy` (logged in)

```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash   # install agy
agy                                                            # first run: browser login (AI Pro account)

git clone https://github.com/Daehyun04225768/gemini-agy-claude-skill.git
cd gemini-agy-claude-skill && ./scripts/install.sh
```
Restart Claude Code and the commands will appear.

## Usage
```
/gemini 10 hook ideas for an Instagram Reels ad
/gemini-review diff
/gemini-review src/app.py focus on security
```
You can also just say "Ask Gemini…" or "Get a second opinion from Gemini", and the skill delegates automatically.

Direct terminal use:
```bash
~/.claude/skills/gemini-agy/scripts/ask.sh "question"
cat draft.md | ~/.claude/skills/gemini-agy/scripts/ask.sh -s "proofread this"
~/.claude/skills/gemini-agy/scripts/ask.sh -d ./public-docs -o result.md -t 20 "summarize this folder"
```
| Option | Meaning |
|---|---|
| `-s` | Append stdin to the prompt |
| `-d DIR` | Allow access to that folder (`--add-dir`), repeatable |
| `-o FILE` | Save the result to a file |
| `-t MIN` | Wait time in minutes (default 10) |

## Troubleshooting
First check whether **`agy` is installed and logged in** (see Prerequisite). In one real case, a PC where it did not work was fixed just by installing `agy` and logging in.

| Symptom | Cause | Fix |
|---|---|---|
| "agy not found" message (exit code 127) | `agy` not installed | Run the install command below |
| Auth errors, no response | Not logged in to `agy` | Run `agy` in a terminal and log in with your AI Pro account in the browser |
| Only image generation fails with `Rate limit reached` (429) | The call went through the **free API key path** (e.g. an MCP server), not `agy`. Free keys have no image-model quota | Request it via the `agy` path; turn off the API-key MCP if it is enabled |
| Install command shows `Blocked by auto mode` in Claude Code | Running a downloaded script needs your approval (not an install failure) | Approve it, or **run it yourself in a terminal** |

```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash   # install (~/.local/bin/agy)
agy                                                            # first-time login
~/.local/bin/agy -p "Reply only: connected"                    # verify
```
Having the Gemini desktop app installed is irrelevant. You only need `agy` installed and logged in.

## Safeguards
- **Blocklist** `~/.config/gemini-agy/blocklist`: if a path or the prompt contains an entry, sending is refused (exit code 3). Add keywords for your private material.
- Each run happens in an **empty temp folder**, so the current project is not read unless you pass `-d`.
- `--dangerously-skip-permissions` is never used.
- `agy -p` tool execution is **not sandboxed**; do not delegate file-editing tasks.
- Input is sent to Google. Do not send confidential data, personal information, or unpublished manuscripts.

## Automation
```bash
for f in prompts/*.txt; do
  ~/.claude/skills/gemini-agy/scripts/ask.sh -o "out/$(basename "$f")" "$(cat "$f")" </dev/null
done
```
Run cron/launchd jobs as the user account that has the logged-in session. If authentication expires, run `agy` again in a terminal.

## Layout
| Path | Contents |
|---|---|
| `skills/gemini-agy/` | Delegation skill + `scripts/ask.sh` wrapper |
| `skills/gemini-cli/` | Setup guide for `agy` / `gemini-mcp-tool` (MCP) |
| `commands/` | `/gemini`, `/gemini-review` |
| `config/blocklist.example` | Example blocklist |

## Related
API-key (MCP) approach: [gemini-mcp-claude-skill](https://github.com/Daehyun04225768/gemini-mcp-claude-skill)

## Disclaimer
Unofficial community project, not affiliated with Google or Anthropic. Check your subscription terms and data-use policy yourself.

## License
MIT
