# Task: pipe-completions

Initial request: "Explore the current Terminal AI codebase to understand how we can enable clean non-interactive pipe-based completions: `cat data.json | ai "convert to yaml" > data.yaml`"

## Status
Phase: Objectives (awaiting review)

## Plan
- [x] 01-objectives - Define why and goals
- [ ] 02-acceptance-criteria - Define "done" + verification methods
- [ ] 03-architecture - Design solution
- [ ] 04-verifiable-prototype - Build with checkpoints
- [ ] 05-verification - Prove each criterion with evidence
- [ ] 06-outcome - Document learnings

## Why This Task Matters

Terminal AI already handles stdin piping and non-interactive output, but users want a truly "unopinionated" pipe mode where `cat data.json | ai "convert to yaml" > data.yaml` produces clean, directly-usable output without any formatting overhead.

## Current State

**TTY Detection:**
- `ExecutionContext` captures `isTTYstdin` and `isTTYstdout` separately
- Detection in `create-execution-context.ts` lines 48-49:
  - `isTTYstdin: process.stdin.isTTY || false`
  - `isTTYstdout: forceColor || process.stdout.isTTY || false`
- `FORCE_COLOR=1` can override stdout TTY detection

**Stdin Handling:**
- `load-stdin-input.ts` reads stdin when `stdin.isTTY === false`
- Content is wrapped with delimiters: `--- BEGIN FILE: - (text/plain) ---`
- Works for both text and binary (base64 encoded) content
- Stdin content becomes a "file" sent in the conversation

**Output Formatting:**
- `print-response.ts` chooses output based on `isTTYstdout`:
  - TTY: `colourFormattedResponseWithPrompt` (includes "chatgpt:" prefix, ANSI colors)
  - Non-TTY: `plainTextFormattedResponse` (still markdown-processed, leading spaces removed)
- `parse-response.ts` creates multiple response formats:
  - `rawMarkdownResponse` - untouched API response
  - `plainTextFormattedResponse` - markdown parsed then stripped
  - `colourFormattedResponseWithPrompt` - styled for terminal
- "Code intent" (`code:` prefix) extracts just the code block content

**Environment Variable Configuration:**
- `AI_API_KEY`, `AI_BASE_URL`, `AI_MODEL` configure the provider
- `AI_DEBUG_ENABLE`, `AI_DEBUG_NAMESPACE` for debugging
- Config file at `~/.ai/config.yaml` takes precedence over defaults
- Env vars override config file values

**Prompt + Stdin Combination:**
- In `initial-input.ts`, command line `inputMessage` is returned directly if present
- Stdin content is loaded in `load-and-append-input-files.ts` as a separate message
- The flow: context prompts + stdin file content + user message -> API -> response

**What Already Works:**
- Piping stdin: `echo "hello" | ai "count words"`
- Redirecting output: `ai "hello" > output.txt` (outputs plainTextFormattedResponse)
- Code intent: `ai -- "code: bash script" | pbcopy`
- Non-interactive termination when not TTY (lines 82-87 in chat-pipeline)

**Current Gaps/Issues:**
- `plainTextFormattedResponse` still processes markdown (may not be pure API output)
- Context prompts add system messages that influence response style
- Output intent prompts (`code:`) not applied when `enableOutputPrompts=false`
- No dedicated "raw API output" mode distinct from `--raw` (which outputs rawMarkdownResponse)

## Goals

### Primary Goals

1. **Document current non-interactive behavior**: Map the exact data flow from stdin through to stdout in non-TTY mode
2. **Identify minimal changes for "unopinionated" mode**: Find the smallest set of changes to produce clean, directly-usable output
3. **Clarify `--raw` vs "pipe-friendly" output**: Understand if existing flags suffice or if a new mode is needed

### Non-Goals (Follow-on Work)

- Adding new CLI flags (exploration only, not implementation)
- Changing context prompt content
- Multi-provider testing
- Performance optimization

## Research Available

| Topic | Artifact |
|-------|----------|
| Data flow diagram | `99-research/data-flow.md` |
| Current output modes | `99-research/output-modes.md` |
| Recommendations | `99-research/recommendations.md` |

## Constraints

1. **Minimal changes**: This is exploration, not a rewrite. Identify small, surgical improvements.
2. **Backwards compatibility**: Existing interactive behavior must remain unchanged.

## Success Criteria

After this task:
- Clear documentation of stdin->stdout data flow in non-interactive mode
- Identified list of specific changes needed for "unopinionated" pipe output
- Understanding of whether `--raw` flag already provides this or if something else is needed
