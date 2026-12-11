# Output Modes Analysis

## Current Output Modes

### 1. `--raw` Flag

**What it does:** Outputs `rawMarkdownResponse` directly

**Source:** `src/chat-pipeline/stages/print-response.ts:11-13`
```typescript
if (params.options.raw) {
  console.log(response.rawMarkdownResponse);
}
```

**Characteristics:**
- Exact API response, unchanged
- May include markdown formatting (code blocks, headers, etc.)
- No "chatgpt:" prefix
- No ANSI color codes

**Use case:** When you want the exact model output, markdown included.

---

### 2. Code Intent (`code:` prefix)

**What it does:** Extracts and outputs only the first code block

**Source:** `src/chat-pipeline/stages/print-response.ts:17-24`
```typescript
if (outputIntent === OutputIntent.Code) {
  if (params.executionContext.isTTYstdout) {
    console.log(response.codeBlocks[0]?.colourFormattedCode);
  } else {
    console.log(response.codeBlocks[0]?.plainTextCode);
  }
}
```

**Characteristics:**
- Only outputs first code block content (no markdown fences)
- TTY: syntax highlighted
- Non-TTY: plain text, no colors

**Use case:** `ai -- "code: bash script to list files" > script.sh`

---

### 3. TTY Stdout (Interactive)

**What it does:** Full formatted output with prompt prefix

**Source:** `src/chat-pipeline/stages/print-response.ts:28-29`
```typescript
console.log(response.colourFormattedResponseWithPrompt);
```

**Characteristics:**
- "chatgpt:" prefix (or provider-specific prompt)
- ANSI color codes for formatting
- Markdown converted to terminal-styled output

---

### 4. Non-TTY Stdout (Pipe/Redirect)

**What it does:** Plain text formatted output

**Source:** `src/chat-pipeline/stages/print-response.ts:31`
```typescript
console.log(response.plainTextFormattedResponse);
```

**Characteristics:**
- No "chatgpt:" prefix
- No ANSI color codes
- Markdown STILL PROCESSED (converted to plain text via marked-terminal then stripped)

**Processing:** `src/chat-pipeline/stages/parse-response.ts:33`
```typescript
const plainTextResponse = plainTextCode(rawMarkdownResponse);
```

Which calls `src/lib/markdown.ts:19-24`:
```typescript
export function plainTextCode(input: string): string {
  const markdownIndented = formatMarkdown(input);
  const markdown = markdownIndented.replace(/^ {4}/gm, "");
  return stripFormatting(markdown);
}
```

---

## Output Mode Comparison Table

| Mode | Trigger | Markdown Processing | Colors | Prefix | Best For |
|------|---------|---------------------|--------|--------|----------|
| `--raw` | CLI flag | None (raw) | No | No | Exact API output |
| `code:` | Message prefix | Code block extracted | TTY only | No | Script generation |
| TTY stdout | Auto-detected | Terminal formatted | Yes | Yes | Interactive use |
| Non-TTY stdout | Auto-detected | Stripped to plain text | No | No | Pipe/redirect |

---

## Observations for "Unopinionated" Pipe Mode

### Current Non-TTY Output Issues

1. **Markdown Processing Still Occurs**
   - `plainTextFormattedResponse` runs through `formatMarkdown()` then strips formatting
   - This can alter whitespace, indentation, and structure

2. **No True "Pass-Through" Option**
   - `--raw` gives raw markdown (includes fences, headers, etc.)
   - Non-TTY gives processed plain text (altered structure)
   - Neither gives "just the content, intelligently"

### What "Unopinionated" Might Mean

Option A: Use `--raw` as-is
- Simplest, no changes needed
- User gets exactly what API returned
- Problem: May include markdown syntax user doesn't want

Option B: New `--plain` flag for truly plain output
- Skip markdown processing entirely for non-TTY
- Just strip ANSI codes if any
- Would require new flag

Option C: Smart content detection
- If response is just text (no markdown), output as-is
- If response has code block and code intent, extract code
- More complex, may not be predictable

### Current Best Practice

For `cat data.json | ai "convert to yaml" > data.yaml`:

1. Use `--raw` if model returns clean YAML without markdown wrapper
2. Use `code:` intent if model wraps YAML in ```yaml``` block
3. Non-TTY default works if model returns prose with YAML

---

## Testing Commands

```bash
# Test --raw mode
echo '{"name":"test"}' | ai --raw "convert to yaml"

# Test code intent
echo '{"name":"test"}' | ai -- "code: convert to yaml"

# Test default non-TTY
echo '{"name":"test"}' | ai "convert to yaml" > /dev/null && echo "exit ok"

# Compare outputs
echo '{"name":"test"}' | ai --raw "convert to yaml" > raw.txt
echo '{"name":"test"}' | ai -- "code: convert to yaml" > code.txt
echo '{"name":"test"}' | ai "convert to yaml" > plain.txt
diff raw.txt plain.txt
```
