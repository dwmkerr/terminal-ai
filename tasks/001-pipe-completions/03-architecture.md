# Architecture

> Stub - to be filled in after objectives and acceptance criteria are approved.

## High-Level Design

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              CURRENT FLOW                                    │
│                                                                             │
│  stdin ──► loadStdinInput() ──► delimitFileInputForChat() ──┐              │
│                                                              │              │
│  args ──► initialInput() ──────────────────────────────────►├──► messages  │
│                                                              │              │
│  prompts ──► buildContext() ────────────────────────────────┘              │
│                                                                             │
│  messages ──► OpenAI API ──► rawMarkdownResponse                           │
│                                                                             │
│  rawMarkdownResponse ──► parseResponse() ──┬─► rawMarkdownResponse         │
│                                            ├─► plainTextFormattedResponse  │
│                                            └─► colourFormattedResponse     │
│                                                                             │
│  printResponse() ──► stdout (based on isTTYstdout + options)               │
└─────────────────────────────────────────────────────────────────────────────┘
```

## Topics to Address

- [ ] Whether `--raw` already satisfies "unopinionated" use case
- [ ] If not, what minimal change would provide it
- [ ] Whether context prompts should be auto-disabled in pipe mode
- [ ] How stdin content + prompt argument combine in non-interactive mode
