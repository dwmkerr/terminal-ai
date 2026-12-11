# Epic: Terminal AI Reframing

**Unopinionated AI for the Shell**

Lightweight for scripts, pipelines, and automation, with a universal client for MCP, A2A, and other AI protocols.

---

## What Does This Look Like? (Discussion Starter)

### Basic Completions

```bash
# Simple prompt
ai "explain this error"

# Pipe input
echo "console.log('hello')" | ai "review this code"
cat error.log | ai "summarize these errors"

# Chain with other tools
git diff | ai "write a commit message" | head -1

# Raw, no system prompt - what you send is what it gets
ai "2+2"
# => 4
```

### Embeddings

```bash
# Get embeddings as JSON
ai embeddings "hello world"
# => [0.0023, -0.0142, ...]

# Pipe text, get embeddings
cat document.txt | ai embeddings
# => [[0.0023, ...], [0.0051, ...]]

# Specify endpoint if needed
ai embeddings --endpoint openai "hello world"
```

### MCP (Model Context Protocol)

```bash
# List tools from an MCP server
ai mcp://localhost:3000/tools
ai mcp://localhost:3000 list-tools

# Call a tool with JSON input
echo '{"path": "/src"}' | ai mcp://localhost:3000/tools/read_file
ai mcp://localhost:3000 call read_file --path /src/index.ts

# Interactive MCP session
ai mcp://localhost:3000
> list-tools
> call read_file {"path": "/src/index.ts"}
> exit
```

### A2A (Agent-to-Agent)

```bash
# Discover agent capabilities
ai a2a://example.com/agent.json info

# Send a message, get response + session ID
ai a2a://example.com/agent.json "help me with X"
# => Response...
# => Session: abc123

# Resume conversation with session ID
ai a2a://example.com/agent.json --session abc123 "follow up question"

# Pipe input to agent
cat requirements.txt | ai a2a://example.com/agent.json "review these dependencies"
```

### With Agents (Opt-in Complexity)

```bash
# Use a configured agent (loads system prompt + tools)
ai --agent code-reviewer "review this PR"
git diff | ai --agent commit-writer

# List available agents
ai agents list

# Agents are just markdown/yaml files
cat ~/.config/ai/agents/code-reviewer.md
```

### Configuration

```bash
# Configure default endpoint
ai config set endpoint openai

# Add a new endpoint
ai config add-endpoint ollama --url http://localhost:11434/v1

# List endpoints and their protocols
ai config endpoints
# => openai (completions, embeddings)
# => ollama (completions)
# => my-mcp (mcp)
```

---

**Open question**: Command structure - what's the right grammar?

Possible patterns:
```bash
# Subcommand style
ai chat "prompt"              # completions (default)
ai response "prompt"          # responses API
ai mcp list-tools             # MCP operations
ai mcp call <tool>            # MCP tool call
ai a2a message "prompt"       # A2A message
ai embeddings "text"          # embeddings

# URL style (more composable?)
ai mcp://localhost:3000/list-tools
ai a2a://example.com/agent.json "message"

# Hybrid?
ai mcp://localhost:3000 list-tools
ai chat "prompt"              # default, no URL needed
```

**Current thinking:**
- `ai chat` = default = completions API (can be implicit: `ai "prompt"`)
- `ai response` = responses API
- `ai mcp <action>` = MCP operations
- `ai a2a <action>` = A2A operations
- `ai embeddings` = embeddings
- URL syntax could work for specifying server inline: `ai mcp://server list-tools`

**TODO**: Define a consistent grammar/expression language for this. First task is to scaffold example terminal commands to validate the UX.

---

## First Task

**Scaffold example terminal commands** - Before building, validate the UX by writing out realistic shell sessions for each protocol. This will surface design questions and ensure the command grammar feels natural.

---

## Overview

Reframe Terminal AI around two core capabilities:

1. **Simple, unopinionated `ai` command** - Shell-friendly, pipe-friendly, automation-friendly
2. **Flexible AI protocol client** - Interactive client for MCP, A2A, Completions, Responses, Embeddings, and future protocols

## Goals

- Position Terminal AI as a lightweight Unix-style tool, not a heavyweight agent
- Maintain existing configuration and provider support
- Incrementally migrate without breaking existing functionality
- Use Claude Code as inspiration for protocol client interactions (particularly MCP)

---

## Milestone 1: Simplify Core `ai` Command

Make the default `ai` experience minimal and pipe-friendly.

### Issues

- [ ] **Remove or minimize default system prompt**
  - Make the tool unopinionated by default
  - Allow user-configurable system prompt via config or flag

- [ ] **Streamline stdin/stdout behavior**
  - Ensure `echo "text" | ai "prompt"` works cleanly
  - Output should be raw response, no decoration in pipe mode
  - Detect TTY and adjust behavior accordingly

- [ ] **Simplify CLI interface**
  - `ai "prompt"` - simple query
  - `ai "prompt" < file.txt` - file input
  - `cat file | ai "prompt"` - pipe input
  - `ai "prompt" | next-command` - pipe output

- [ ] **Remove interactive cruft in non-TTY mode**
  - No action menus when piping
  - No spinners or progress when output is piped
  - Clean, predictable output

- [ ] **Review and simplify output intents**
  - Keep `code:` prefix or similar if useful
  - Remove anything that adds "opinions" to output

---

## Milestone 2: Flexible AI Protocol Client

Add interactive protocol client capabilities.

### Issues

- [ ] **Refactor chat command as Completions client**
  - Current chat becomes the "completions" interaction mode
  - Clean separation between protocol types

- [ ] **Add MCP client support**
  - `ai mcp <url>` - connect to MCP server
  - List available tools
  - Call tools interactively
  - Inspiration: Claude Code MCP interaction patterns

- [ ] **Add A2A client support**
  - `ai a2a <agent-card-url>` - connect to A2A agent
  - Send messages, receive responses
  - Handle agent card discovery

- [ ] **Add Responses API support**
  - `ai --responses "prompt"` or similar
  - Support for OpenAI Responses API format

- [ ] **Add Embeddings support**
  - `ai embeddings "text"` - get embeddings
  - Output as JSON for piping to other tools

- [ ] **Protocol auto-detection (stretch)**
  - `ai connect <url>` - detect protocol and connect appropriately

---

## Milestone 3: Agent System

Add optional agent layer on top of basic completions.

### Issues

- [ ] **Define agent file format**
  - Support markdown and/or YAML
  - Include: name, system prompt, tools, model, endpoint

- [ ] **Implement agent loading**
  - Load from `~/.config/ai/agents/`
  - Load from `./.ai/agents/` (project-local)
  - Load from explicit path via `--agent-file`

- [ ] **Add `--agent` flag to core command**
  - `ai --agent <name> "prompt"`
  - Loads agent config, applies system prompt, connects tools

- [ ] **Add `ai agents` subcommand**
  - `ai agents list` - show available agents
  - `ai agents show <name>` - display agent config
  - `ai agents run <name>` - interactive agent session

- [ ] **Connect agents to MCP tools**
  - Agent can reference MCP endpoints
  - Tools available during agent session

---

## Milestone 4: Documentation and Positioning

Update all docs to reflect new framing.

### Issues

- [ ] **Rewrite README**
  - Lead with new tagline and description
  - Show pipe examples prominently
  - Document protocol client features

- [ ] **Update examples**
  - Shell pipeline examples
  - Script integration examples
  - Protocol client examples

- [ ] **Remove or downplay "assistant" framing**
  - Focus on "tool" not "assistant"
  - Remove any anthropomorphizing language

---

## Milestone 5: Cleanup and Deprecation

Remove features that conflict with new positioning.

### Issues

- [ ] **Review action system**
  - Keep actions useful for interactive mode
  - Ensure they don't interfere with pipe mode

- [ ] **Review conversation continuity**
  - Keep for interactive protocol client
  - Disable or simplify for pipe mode

- [ ] **Audit configuration options**
  - Remove options that add "opinions"
  - Keep provider/model configuration

- [ ] **Review Langfuse integration**
  - Keep as opt-in observability
  - Ensure it doesn't add overhead to simple pipe usage

---

## Non-Goals

- Agentic capabilities (file editing, code execution)
- Competing with Claude Code, Copilot, Cursor
- Complex multi-turn workflows in pipe mode
- Built-in RAG or context management

---

## Architecture: Endpoints

The core configuration concept is **endpoints**. An endpoint is a configured AI service.

### Endpoint Configuration

```yaml
endpoints:
  openai:
    url: https://api.openai.com/v1
    api_key: ${OPENAI_API_KEY}
    protocols:
      - completions
      - embeddings
    default_model: gpt-4o

  local-ollama:
    url: http://localhost:11434/v1
    protocols:
      - completions
    default_model: llama3

  my-mcp-server:
    url: http://localhost:3000
    protocols:
      - mcp

  company-agent:
    url: https://internal.example.com/agent.json
    protocols:
      - a2a

default_endpoint: openai
```

### Multi-Protocol Endpoints

One endpoint (like OpenAI) may support multiple protocols. Options to handle this:

**Option A: Endpoint declares capabilities**
```bash
ai "prompt"                    # uses default endpoint, default protocol (completions)
ai embeddings "text"           # uses default endpoint, embeddings protocol
ai --endpoint local-ollama "prompt"  # uses specific endpoint
```

**Option B: Separate endpoints per protocol**
```bash
ai "prompt"                    # openai-completions
ai --endpoint openai-embeddings embeddings "text"
```

**Option C: Protocol as subcommand, endpoint as flag**
```bash
ai completions "prompt"        # explicit protocol
ai embeddings "text"
ai mcp list-tools
ai --endpoint openai embeddings "text"
```

**Recommendation**: Option A or C - endpoints declare what they support, user specifies protocol when needed.

---

## Architecture: Agents

Agents are **separate from basic completions**. The core `ai` command stays unopinionated. Agents add prompts, tools, and behavior on top.

### Agent Definition

Agents defined in markdown or YAML files:

**Markdown format (`agents/code-reviewer.md`):**
```markdown
# Code Reviewer

## System Prompt
You are a code reviewer. Be concise and focus on bugs and security issues.

## Tools
- mcp://localhost:3000 (file access)

## Model
gpt-4o
```

**YAML format (`agents/code-reviewer.yaml`):**
```yaml
name: code-reviewer
system_prompt: |
  You are a code reviewer. Be concise and focus on bugs and security issues.
tools:
  - mcp://localhost:3000
model: gpt-4o
endpoint: openai
```

### Usage

```bash
# Basic completions - no agent, no system prompt, unopinionated
ai "what is 2+2"

# With an agent - loads prompt, tools, config
ai --agent code-reviewer "review this diff"
ai -a code-reviewer < diff.txt

# List available agents
ai agents list

# Run agent interactively
ai agents run code-reviewer
```

### Agent Discovery

Agents loaded from:
1. `~/.config/ai/agents/`
2. `./.ai/agents/` (project-local)
3. Specified via `--agent-file path/to/agent.md`

### Why Separate Agents?

- Keeps core `ai` command minimal and unopinionated
- Agents are opt-in complexity
- Easy to share, version, and customize agents
- Clear separation: `ai` = raw model access, `ai --agent` = configured assistant

### Migration from Current Config



Current "providers" become "endpoints":
- `provider.apiKey` → `endpoint.api_key`
- `provider.baseUrl` → `endpoint.url`
- `provider.model` → `endpoint.default_model`
- Add `protocols: [completions]` as default

---

## Open Questions

- [ ] Should protocol client be a subcommand (`ai mcp`) or flag (`ai --mcp`)?
- [ ] How to handle authentication across different protocols?
- [ ] Should there be a `ai shell-assistant` mode as a third capability?
- [ ] What's the migration path for existing users?
- [ ] How to discover what protocols an endpoint supports?
- [ ] Should `ai` auto-detect protocol from URL scheme? (e.g., `mcp://`, `a2a://`)
- [ ] Agent file format - markdown, YAML, or both?
- [ ] Should agents support inheritance/composition?
- [ ] How do agents reference MCP tools - URL, endpoint name, or inline config?

---

## References

- Claude Code - inspiration for MCP client interaction
- Unix Philosophy - design principles
- [MCP Specification](https://modelcontextprotocol.io/)
- [A2A Protocol](https://github.com/google/A2A)
