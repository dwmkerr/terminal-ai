# Recommendations for Unopinionated Pipe Mode

## Summary of Findings

The codebase already has most infrastructure for clean pipe-based completions:

1. **TTY detection works correctly** - stdin and stdout are detected separately
2. **Stdin content is captured** - loaded and sent to API
3. **Non-interactive mode exits properly** - single response, no prompt loop
4. **`--raw` flag exists** - outputs exact API response

## Gap Analysis

| Use Case | Current Behavior | Ideal Behavior | Gap |
|----------|------------------|----------------|-----|
| `cat data.json \| ai "to yaml" > out.yaml` | Output is markdown-processed | Just YAML | `--raw` works if model returns clean YAML |
| `ai "hello" > greeting.txt` | Plain text, no colors | Plain text | Works correctly |
| `ai -- "code: script" \| sh` | Code block extracted | Just code | Works with code intent |
| `echo "text" \| ai "summarize"` | Stdin wrapped in delimiters | Just text | This is by design - model needs context |

## Current Options That Work

### Option 1: Use `--raw` for Direct API Output

```bash
cat data.json | ai --raw "convert to yaml" > data.yaml
```

**Pros:**
- Already exists, no code changes
- Gives exact API response

**Cons:**
- If model wraps response in markdown (```yaml), you get markdown
- No way to tell model "don't use markdown"

### Option 2: Use Code Intent for Extracted Content

```bash
cat data.json | ai -- "code: convert to yaml" > data.yaml
```

**Pros:**
- Extracts content from code blocks
- No markdown fences in output

**Cons:**
- Only extracts FIRST code block
- Requires model to use code fence
- "code:" prefix is verbose

### Option 3: Disable Context Prompts

```bash
cat data.json | ai --no-context-prompts "convert to yaml" > data.yaml
```

**Pros:**
- Less system prompt overhead
- Model might give more direct responses

**Cons:**
- Loses helpful context about Terminal AI, OS, etc.
- Doesn't change output processing

## Potential Improvements (Small Changes)

### 1. Auto-disable verbose prompts in pipe mode

**Location:** `src/chat-pipeline/stages/build-context.ts:12`

**Change:** If `!isTTYstdin && !isTTYstdout`, use minimal context or none

**Impact:** Model responses might be more direct for pipe use

### 2. Add `--plain` flag (alternative to `--raw`)

**Location:** `src/cli.ts` + `src/chat-pipeline/stages/print-response.ts`

**Change:** New flag that outputs `rawMarkdownResponse` but strips markdown fences

**Impact:** Best of both worlds - raw content without markdown syntax

### 3. Default to raw output when both stdin and stdout are pipes

**Location:** `src/chat-pipeline/stages/print-response.ts`

**Change:** Auto-select `rawMarkdownResponse` when `!isTTYstdin && !isTTYstdout`

**Impact:** `cat x | ai "y" > z` would "just work" more often

**Risk:** Breaking change for existing users expecting processed output

## Recommendation

**For immediate use (no code changes):**
- Use `ai --raw` for direct API output
- Use `code:` intent when you want extracted code
- The combination `ai --raw -- "code: ..."` doesn't work as expected (--raw takes precedence)

**For small improvement (low effort, high impact):**
- Consider adding a `--plain` flag that:
  1. Outputs raw API response
  2. Strips common markdown wrappers (``` fences)
  3. Preserves the content structure

**Sample implementation sketch:**

```typescript
// In parse-response.ts
export function stripMarkdownFences(input: string): string {
  // Remove leading/trailing code fences
  return input
    .replace(/^```\w*\n/, '')
    .replace(/\n```$/, '')
    .trim();
}

// In print-response.ts
if (params.options.plain) {
  console.log(stripMarkdownFences(response.rawMarkdownResponse));
  return;
}
```

## Environment Variable Configuration Summary

For reference, the complete configuration flow:

```
Priority (highest to lowest):
1. AI_API_KEY, AI_BASE_URL, AI_MODEL env vars
2. ~/.ai/config.yaml file
3. Default configuration (OpenAI, gpt-3.5-turbo)

Additional env vars:
- FORCE_COLOR=1: Force TTY-style output even when piping
- AI_DEBUG_ENABLE=1: Enable debug logging
- AI_DEBUG_NAMESPACE: Set debug namespace filter
```
