# Non-Interactive Data Flow

## Overview

When running `cat data.json | ai "convert to yaml" > output.yaml`, the following flow occurs:

```
                          STDIN                    ARGS
                            |                        |
                            v                        v
┌──────────────────────────────────────────────────────────────────────────┐
│                     createExecutionContext                                │
│  - Sets isTTYstdin=false (stdin is pipe)                                 │
│  - Sets isTTYstdout=false (stdout is redirect)                           │
│  - Hydrates env: OS_PLATFORM, TTY_WIDTH, TTY_HEIGHT                      │
│  - Loads config: defaults -> prompts -> config.yaml -> env vars          │
└────────────────────────────────────────────────────────────────────────────┘
                                    |
                                    v
┌──────────────────────────────────────────────────────────────────────────┐
│                         chat() command                                    │
│  - Creates ChatContext (empty messages array)                            │
│  - Calls executeChatPipeline()                                           │
└────────────────────────────────────────────────────────────────────────────┘
                                    |
                                    v
┌──────────────────────────────────────────────────────────────────────────┐
│                      executeChatPipeline                                  │
│                                                                          │
│  1. buildContext() - adds system prompts from ~/.ai/prompts/chat/context │
│     -> 01-init.txt: "You are Terminal AI..."                             │
│     -> 02-context.txt: "OS is ${OS_PLATFORM}, shell is ${SHELL}..."      │
│     -> file-input.txt: "Files will be in format BEGIN FILE..."           │
│                                                                          │
│  2. initialInput() - returns inputMessage ("convert to yaml")            │
│                                                                          │
│  3. loadAndAppendInputFiles() - reads stdin as "file"                    │
│     -> Wraps content: "--- BEGIN FILE: - (text/plain) ---\n{content}"   │
│     -> Adds as user message                                              │
│                                                                          │
│  4. parseInput() - extracts message and outputIntent                     │
│     -> Checks for "code:" or "chat:" prefix                              │
│                                                                          │
│  5. buildOutputIntentContext() - adds output intent prompts              │
│     -> If code intent: adds code-specific system prompt                  │
│                                                                          │
│  6. Add user message to conversation                                      │
│                                                                          │
│  7. getCompletionsResponse() - calls OpenAI API                          │
│     -> Returns rawMarkdownResponse                                        │
│                                                                          │
│  8. parseResponse() - creates multiple output formats:                   │
│     -> rawMarkdownResponse (unchanged API output)                        │
│     -> colourFormattedResponseWithPrompt (TTY output with "chatgpt:")    │
│     -> plainTextFormattedResponse (markdown->plain, stripped)            │
│     -> codeBlocks[] (extracted code blocks)                              │
│                                                                          │
│  9. printResponse() - outputs based on isTTYstdout:                      │
│     if (params.options.raw) -> console.log(rawMarkdownResponse)          │
│     if (outputIntent === Code) -> console.log(plainTextCode)             │
│     if (isTTYstdout) -> console.log(colourFormattedResponseWithPrompt)   │
│     else -> console.log(plainTextFormattedResponse)                      │
│                                                                          │
│  10. Exit (non-interactive: no loop for more input)                      │
└────────────────────────────────────────────────────────────────────────────┘
                                    |
                                    v
                                 STDOUT
```

## Key Files and Line Numbers

| Step | File | Key Lines |
|------|------|-----------|
| TTY detection | `src/execution-context/create-execution-context.ts` | 48-49 |
| Stdin loading | `src/input/file-input/load-stdin-input.ts` | 10-34 |
| File delimiting | `src/input/file-input/delimit-file-input.ts` | 3-9 |
| Initial input | `src/chat-pipeline/stages/initial-input.ts` | 15-17 |
| Build context | `src/chat-pipeline/stages/build-context.ts` | 11-16 |
| Output parsing | `src/chat-pipeline/stages/parse-response.ts` | 20-52 |
| Response printing | `src/chat-pipeline/stages/print-response.ts` | 5-33 |
| Non-interactive exit | `src/chat-pipeline/chat-pipeline-completion-api.ts` | 82-87 |

## Message Structure Sent to API

```
messages = [
  { role: "system", content: "You are Terminal AI..." },
  { role: "system", content: "OS Platform is darwin, shell is /bin/zsh..." },
  { role: "system", content: "In our conversations I MAY send you files..." },
  { role: "user", content: "--- BEGIN FILE: - (text/plain) ---\n{json content}\n--- END FILE ---" },
  { role: "user", content: "convert to yaml" }
]
```

## Output Mode Decision Tree

```
printResponse() decides output format:

  options.raw?
    YES -> rawMarkdownResponse (exact API output)
    NO  -> continue

  outputIntent === Code?
    YES -> isTTYstdout?
           YES -> codeBlocks[0].colourFormattedCode
           NO  -> codeBlocks[0].plainTextCode
    NO  -> continue

  isTTYstdout?
    YES -> colourFormattedResponseWithPrompt (with "chatgpt:" and colors)
    NO  -> plainTextFormattedResponse (markdown stripped to plain text)
```
