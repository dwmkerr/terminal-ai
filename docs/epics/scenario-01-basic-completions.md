# Scenario 01: Basic Completions

Enable clean pipe-based completions workflow:

```bash
cat data.json | ai "convert to yaml" > data.yaml
```

## Goal

Clarify and improve the "non-interactive" mode. This is NOT a rewrite - we already have most of this. The goal is to:

1. Document the two modes clearly (non-interactive vs interactive)
2. Make small improvements to the non-interactive path
3. Create a GIF demo for the top of the README

## Two Modes

### Non-Interactive (Unopinionated Shell Tool)

```bash
# Simple prompt
ai "what is 2+2"

# Pipe transformation
cat data.json | ai "convert to yaml" > data.yaml

# Chain commands
git diff | ai "write commit message" | head -1
```

**Characteristics:**
- Detects non-TTY automatically
- Minimal/no system prompts
- Clean stdout (no ANSI, no decorations)
- Single request-response, then exit
- Works with `.env` for API keys

### Interactive (Protocol Client)

```bash
# Interactive chat session
ai

# Connect to MCP server
ai mcp://localhost:3000

# Interactive A2A session
ai a2a://example.com/agent.json
```

**Characteristics:**
- Full TTY experience
- Action menus, colors, formatting
- Multi-turn conversations
- Protocol exploration

---

## Current State (What We Have)

- ✅ TTY detection (`isTTYstdin`, `isTTYstdout`)
- ✅ stdin reading and piping
- ✅ Plain text output when stdout is not TTY
- ✅ Auto-exit after one response in non-interactive mode
- ✅ `--no-context-prompts` flag exists
- ✅ `--raw` flag for unformatted output
- ✅ Environment variable support for API keys

## Improvements Needed

### 1. Auto-disable system prompts in pipe mode

When stdin is not TTY, default to `--no-context-prompts` behavior.

Keep flag `--context-prompts` to explicitly enable if wanted.

### 2. Environment variable handling

**Current**: Reads from config file, supports env vars

**Need**: Clear way to use ONLY env vars (no config file) for quick scripting:

```bash
# Use env vars directly
OPENAI_API_KEY=sk-xxx ai "hello"

# Explicitly ignore config
ai --no-config "hello"

# Or use env -i to clear environment
env -i OPENAI_API_KEY=sk-xxx ai "hello"
```

**Consideration**: Should `ai` work with just `OPENAI_API_KEY` in env, no config file at all? This would be ideal for scripting.

### 3. Combine stdin with prompt

Currently stdin is treated as a file attachment. For pipe mode, merge into single message:

```bash
echo "hello" | ai "translate to french"
# Should send: "translate to french\n\nhello"
```

### 4. Verify clean output

- No ANSI codes when stdout is not TTY (believe this works)
- No extra newlines or "AI:" prefixes
- Just the response

### 5. Document the two modes

Update README structure:
1. **Quick Start** - non-interactive examples with GIF
2. **Interactive Mode** - chat sessions, protocol clients
3. **Configuration** - endpoints, agents, etc.

---

## Target Shell Sessions (for GIF/README)

```bash
# Simple question
$ ai "what is the capital of france"
Paris

# Pipe transformation
$ cat data.json | ai "convert to yaml"
name: example
value: 123

# Chain with other tools
$ git diff | ai "write a one-line commit message"
fix: resolve null pointer in user validation

# File conversion
$ cat README.md | ai "summarize in 3 bullets"
- Terminal AI is a lightweight CLI tool
- Works with multiple AI providers
- Supports pipes and scripting
```

---

## Implementation Tasks

- [ ] **Audit current non-interactive behavior**
  - Test `echo "hello" | ai "translate"`
  - Check output for extra formatting
  - Verify TTY detection works correctly

- [ ] **Auto-disable context prompts in pipe mode**
  - When `!isTTYstdin`, set `enableContextPrompts = false` by default

- [ ] **Support env-only configuration**
  - Work with just `OPENAI_API_KEY` env var, no config file
  - Add `--no-config` flag option
  - Document env var usage for scripting

- [ ] **Merge stdin with prompt argument**
  - When both stdin and prompt provided, combine into single message

- [ ] **Create GIF demo**
  - Show 3-4 non-interactive examples
  - Clean, fast, impressive

- [ ] **Update README structure**
  - Lead with non-interactive examples
  - Separate interactive mode section
  - Clear "two modes" explanation

---

## Files to Review/Modify

- `src/cli.ts` - flag handling, env var support
- `src/execution-context/create-execution-context.ts` - config loading
- `src/chat-pipeline/chat-pipeline-completion-api.ts` - pipeline flow
- `src/chat-pipeline/stages/build-context.ts` - system prompt handling
- `src/chat-pipeline/stages/load-and-append-input-files.ts` - stdin handling
- `README.md` - documentation restructure

---

## Success Criteria

```bash
# This "just works" with only OPENAI_API_KEY in env
OPENAI_API_KEY=sk-xxx cat data.json | ai "convert to yaml" > data.yaml
```

Output is:
- Just the YAML
- No preamble ("Here's the YAML:")
- No ANSI codes
- No trailing decorations

---

## Parent Epic

- #107 - Terminal AI Reframing
