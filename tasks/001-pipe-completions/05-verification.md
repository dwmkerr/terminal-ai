# Verification

> Stub - to be filled in after prototype is complete.

Maps trust plan and criteria to evidence.

## Trust Evidence

| Trust Method | Evidence |
|--------------|----------|
| Acceptance criteria verified | See below |
| Code references accurate | Line numbers match current codebase |

## Criteria

### Stdin Handling

| Criterion | Evidence | Status |
|-----------|----------|--------|
| Stdin read when not TTY | `load-stdin-input.ts:10` checks `stdin.isTTY` | pending |
| Content wrapped with delimiters | `delimit-file-input.ts:5-6` | pending |
| Path is "-" for stdin | `load-stdin-input.ts:26` | pending |
| Binary base64 encoded | `load-stdin-input.ts:21-27` | pending |

### Output Handling

| Criterion | Evidence | Status |
|-----------|----------|--------|
| `--raw` outputs exact response | | pending |
| Code intent extracts code block | | pending |
| Non-TTY no ANSI codes | | pending |
| Non-TTY no prefix | | pending |

### TTY Detection

| Criterion | Evidence | Status |
|-----------|----------|--------|
| `isTTYstdin` from process | `create-execution-context.ts:48` | pending |
| `isTTYstdout` from process | `create-execution-context.ts:49` | pending |
| FORCE_COLOR override | `create-execution-context.ts:19,49` | pending |
| Non-interactive exits | `chat-pipeline-completion-api.ts:82-87` | pending |

### Configuration

| Criterion | Evidence | Status |
|-----------|----------|--------|
| AI_API_KEY env var | `configuration-env.ts:10` | pending |
| AI_BASE_URL env var | `configuration-env.ts:11` | pending |
| AI_MODEL env var | `configuration-env.ts:12` | pending |
| Config file path | `configuration.ts:5` | pending |
| Env override config | `load-configuration.ts:27-29` | pending |

### Code Quality

| Criterion | Evidence | Status |
|-----------|----------|--------|
| TypeScript compiles | | pending |
| Tests pass | | pending |

## Gaps

- (To be documented during verification)
