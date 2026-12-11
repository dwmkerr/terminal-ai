# Acceptance Criteria

## Trust

How can we build trust in this process and these learnings?

- Acceptance criteria with verification method for each
- Code references with exact file paths and line numbers
- Runnable test commands to verify behavior

## Research Available

| Question | Answer | Artifact |
|----------|--------|----------|
| How does stdin flow to API? | Wrapped in delimiters, sent as user message | `99-research/data-flow.md` |
| What output modes exist? | raw, code intent, TTY, non-TTY | `99-research/output-modes.md` |
| How is TTY detected? | `process.stdin.isTTY` and `process.stdout.isTTY` | `99-research/data-flow.md` |

## Criteria

### Stdin Handling

| Criterion | Verification Method |
|-----------|---------------------|
| Stdin is read when `stdin.isTTY === false` | Review `src/input/file-input/load-stdin-input.ts:10` |
| Stdin content wrapped with BEGIN/END delimiters | Review `src/input/file-input/delimit-file-input.ts:5-6` |
| Stdin treated as file with path "-" | Review `src/input/file-input/load-stdin-input.ts:26` |
| Binary stdin is base64 encoded | Review `src/input/file-input/load-stdin-input.ts:21-27` |

### Output Handling

| Criterion | Verification Method |
|-----------|---------------------|
| `--raw` outputs exact API response | Run: `ai --raw "hello" 2>&1 \| cat -v` (no control chars) |
| Code intent extracts code block content | Run: `ai -- "code: echo test" 2>&1` (no markdown fences) |
| Non-TTY output has no ANSI codes | Run: `ai "hello" \| cat -v` (no escape sequences) |
| Non-TTY output has no prompt prefix | Run: `ai "hello" \| head -1` (no "chatgpt:") |

### TTY Detection

| Criterion | Verification Method |
|-----------|---------------------|
| `isTTYstdin` set from `process.stdin.isTTY` | Review `src/execution-context/create-execution-context.ts:48` |
| `isTTYstdout` set from `process.stdout.isTTY` | Review `src/execution-context/create-execution-context.ts:49` |
| `FORCE_COLOR=1` can override stdout TTY | Review `src/execution-context/create-execution-context.ts:19,49` |
| Non-interactive mode exits after one response | Review `src/chat-pipeline/chat-pipeline-completion-api.ts:82-87` |

### Configuration

| Criterion | Verification Method |
|-----------|---------------------|
| `AI_API_KEY` env var configures API key | Review `src/configuration/configuration-env.ts:10` |
| `AI_BASE_URL` env var configures base URL | Review `src/configuration/configuration-env.ts:11` |
| `AI_MODEL` env var configures model | Review `src/configuration/configuration-env.ts:12` |
| Config file at `~/.ai/config.yaml` | Review `src/configuration/configuration.ts:5` |
| Env vars override config file | Review `src/configuration/load-configuration.ts:27-29` |

### Context Prompts

| Criterion | Verification Method |
|-----------|---------------------|
| Context prompts loaded from `~/.ai/prompts/chat/context/` | Review `src/configuration/configuration-prompts-folder.ts:29-35` |
| `--no-context-prompts` disables context | Review `src/cli.ts:49` and `src/chat-pipeline/stages/build-context.ts:12` |
| Prompts support env var expansion | Review `src/context/context.ts:17` |

### Code Quality

| Criterion | Verification Method |
|-----------|---------------------|
| TypeScript compiles without errors | `npm run build` succeeds |
| Existing tests pass | `npm test` succeeds |

## Out of Scope (Follow-on Tasks)

- Implementation of new CLI flags
- Changes to prompt content
- Multi-provider testing
- Performance optimization

## Definition of Done

1. Data flow from stdin to stdout fully documented with code references
2. All current output modes documented with verification methods
3. Specific recommendations for "unopinionated" pipe output identified
4. All acceptance criteria verified with evidence in `05-verification.md`
