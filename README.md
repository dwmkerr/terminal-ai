<p align="center">
  <h2 align="center"><code>🧠 terminal-ai</code></h2>
      <h3 align="center">Unopinionated AI for the Shell. A lightweight AI CLI for scripts, pipelines, and automation, with a universal client for MCP, A2A, and other AI protocols.
.</h3>
      <h5 align="center">Supports OpenAI, Gemini, Claude, Ollama, MSTY, LiteLLM and many more.</h5>
  <p align="center">
      <img src="./docs/casts/terminal-ai-homepage.svg" alt="Demo Recording of Terminal AI" style="max-width: 100%;">
  </p>
  <p align="center">
    <a href="#quickstart">Quickstart</a> |
    <a href="#examples">Examples</a> |
    <a href="#actions">Actions</a> |
    <a href="#commands">Commands</a> |
    <a href="#configuration">Configuration</a> |
    <a href="#api-key">API Key</a> |
    <a href="#integrations">Integrations</a> |
    <a href="#documentation">Documentation</a>
  </p>
  <p align="center">
    <a href="https://github.com/dwmkerr/terminal-ai/actions/workflows/cicd.yaml"><img src="https://github.com/dwmkerr/terminal-ai/actions/workflows/cicd.yaml/badge.svg" alt="cicd"></a>
    <a href="https://www.npmjs.com/package/@dwmkerr/terminal-ai"><img src="https://img.shields.io/npm/v/%40dwmkerr/terminal-ai" alt="terminal-ai"></a>
    <a href="https://codecov.io/gh/dwmkerr/terminal-ai"><img src="https://codecov.io/gh/dwmkerr/terminal-ai/graph/badge.svg?token=oHFSLfOHGd" alt="codecov"></a>
    <a href="https://github.com/sponsors/dwmkerr/sponsorships?frequency=one-time&amount=5"><img src="https://img.shields.io/badge/thanks-donate-ea4aaa?logo=githubsponsors&logoColor=white" alt="Donate"></a>
  </p>
</p>

## Quickstart

Install Terminal AI:

```bash
npm install -g @dwmkerr/terminal-ai
```

Run the tool to configure your environment and start interactively interfacing with AI:

```bash
ai
```

That's it. The quickest way to learn how to use the tool is to look at the [Examples](#examples).

> [!TIP]
> Terminal AI requires an API key to be configured. Get a free API by following the guide [here](#api-key) 💪. If you need to change your configuration, run `ai init` or check the [Configuration Documentation](./docs/configuration.md).

## Examples

Quick links:

- [Setup](#setup)
- [Simple Chat](#simple-chat)
- [Multiline Input](#multiline-input)
- [Attaching Files](#attaching-files)
- [Attaching Images](#attaching-images)
- [Copying to the Clipboard or Saving to a File](#copying-to-the-clipboard-or-saving-to-a-file)
- [Writing Code](#writing-code)
- [Executing Scripts](#executing-scripts)
- [Piping Input](#piping-input)
- [Adding a New Provider](#adding-a-new-provider)
- [Advanced](#advanced)

### Setup

Setup your initial configuration with:

```bash
ai init
```

This will allow you to enter your API key and configure your provider.

![Demo Recording of a the 'ai init' command](./docs/casts/ai-init.svg)

To update your configuration or add additional providers, run `ai init` again. You can also check the [Configuration Documentation](./docs/configuration.md).

### Simple Chat

To chat, run `ai` and follow the prompts. If you press 'Enter' in the chat prompt instead of replying then the actions menu will pop up with more options:

![Demo Recording of a Simple Chat with Terminal AI](./docs/casts/simple-chat.svg)

To execute a chat command, pass your message as a parameter. Note that you should always separate the message parameter from any other flags or commands by using the `--` separator:

```
ai -- "How can I programatically create a calendar invite?"
```

If `ai` detects that you are using a TTY then it will prompt you to continue the conversation. If you are not, the message will be responded to and the tool will close:

```
ai -- "How can I programatically create a calendar invite?" > answer.txt
```

### Multiline Input

To provide multiline input (or paste multiple lines input input) you can use the Actions Menu to select the 'Chat (Multiline)' action. Just press <code>Enter</code> at the prompt. Your `$EDITOR` will open:

![Demo Recording of Multiline Input](./docs/casts/ai-chat-multiline.svg)

### Attaching Files

Attach file to the chat with the `-f` or `--file` parameter:

```bash
ai -f package.json -f package-lock.json -- "what's my package version and most complex transitive dependency?"
```

You can also attach files interactively with the [Attach File Action](#attach-file-action).

![Demo Recording of Attaching Files](./docs/casts/attach-files/ai-files.svg)

### Attaching Images

Attach images to the chat with the `--image-file` parameter:

```bash
ai -f --image-file fish.jpg -- "what is this a picture of?"
```

When you use `--image-file` rather than `--file`, the model's vision APIs will be used, meaning that in the chat you can ask questions about the content of the images. You can also attach files interactively with the [Attach File Action](#attach-file-action).

![Demo Recording of Attaching Images](./docs/casts/image-files/image-file.svg)

Notes:

- Vision processing is required for the model which is being used. A reference is at [`ai-providers-and-models`](https://github.com/dwmkerr/ai-providers-and-models). If the model doesn't support vision a Compatibility Error will be raised.
- You can also upload images using the `--file` parameter. In this case images are base 64 encoded and will be uploaded as text in the chat - meaning that although the provider will not be able to recognise the image, it could still answer questions such as what type of file does it appear to be, what is its size and so on.

### Copying to the Clipboard or Saving to a File

Open the Actions menu with 'Enter' and choose 'Copy Response'. The most recent message will be copied. To save a file, use the 'Save Response' action.

You can copy to the clipboard by specifying the `-c` or `--copy` parameter:

```bash
ai -c -- "Travel time for London to Paris?"
```

You can also copy to the clipboard by piping to a program like `pbcopy`. This example uses the `code` intent to ask for code output only and writes to the clipboard:

```bash
ai -- "code: bash script to zip all files in current directory" | pbcopy
```

### Writing Code

If you want a response to only contain code, prefix your message with `code:`. This makes it much easier to create a response which is ready to be pasted into a file or saved and executed:

![Demo Recording of Code Output](./docs/casts/code-output-intent.svg)

To run as a command:

```bash
ai -- "code: Python code to find largest file in current directory" > findfile.py
```

The `code` output intent tries to ensure that a _single_ code block is created, rather than multiple blocks in multiple languages. It does this by asking for a single listing with comments used to indicate whether other scripts or operations are needed.

### Executing Scripts

You can execute scripts by asking for `code` output, pressing 'Enter' in the response prompt to open the Actions menu and then choosing 'Execute Response'. Terminal AI will ask you to verify the code (using your configured `$EDITOR`) and then ask for confirmation before executing:

![Demo Recording of Execute Response](./docs/casts/ai-chat-exec.svg)

### Piping Input

You can pipe content to `ai` - in this example the current uncommitted changes in a repo are analysed:

![Demo Recording of Piping Stdin](./docs/casts/stdin-pipe-git-diff.gif)

Tips:

- You must provide a prompt, e.g: `git diff | ai -- 'do I have enough tests?`
- You can also pipe the results, e.g: `gif diff | ai -- 'write a git patch that adds tests' > tests.patch`
- You can refer to the input with the file name `stdin`, e.g: `ai -- 'how many words in stdin?' < dictionary.txt`

### Adding a New Provider

To add a new provider (or edit an existing one) just run `ai init`:

![Demo of Adding a New Provider](./docs/casts/init-gemini/init-gemini.svg)

Tips:

- Suggested models and descriptions are loaded from [`ai-providers-and-models`](https://github.com/dwmkerr/ai-providers-and-models)

## Actions

When you press `Enter` in the chat prompt, the Actions menu will pop up. These actions offer additional features to work with AI.

### Attach File Action

The 'Attach File' action allows you to interactively attach files to a chat message. Files can be processed as text or images (if supported by the currently selected model):

![Recording of the Attach File action](./docs/casts/attach-file-action/attach-file-action.svg)

### Change Provider and Model

The 'Change Provider/Model' action allows you to change the provider and model that is in use:

![Cast: The 'Change Provider/Model' Action](./docs/casts/actions-change-provider-model/actions-change-provider-model.svg)

If multiple providers are configured you will be given the option to change the current provider.

For model selection, models which have been extensively tested and verified to work with Terminal AI are shown in the list first, along with a short description of the model and its capabilities. Models which are offered by AI APIs but have not been extensively tested are shown next.

You can also provide the ID of any model that is _not_ in the list by changing the `model` setting in the [Configuration](#configuration).

Verified models are provided by the [`ai-providers-and-models`](https://github.com/dwmkerr/ai-providers-and-models) project.

To configure providers run `ai init` or check the [Configuration Documentation](./docs/configuration.md).

## Commands

**`ai`**

The default `ai` command initiates a chat. Simply run `ai`:

```bash
ai
```

You can provide the initial message as a parameter to the tool:

```bash
ai -- "How do I install NodeJS?"
```

The following parameters are available:

| Parameter              | Description                                                             |
|------------------------|-------------------------------------------------------------------------|
| `-c, --copy`           | Copy response to the clipboard and exit.                                |
| `-r, --raw`            | Do not format markdown or change the response in any way.               |
| `-f, --file <path>`    | (Multiple allowed). Attach file to the chat.                            |
| `--assistant`          | ([Experimental](docs/experimental-features.md)). Use the Assistants API rather than the Completions API. |
| `--no-context-prompts` | Disable context prompts (e.g. 'my shell is bash').                      |
| `--no-output-prompts`  | Disable output prompts (e.g. 'show code only').                         |

**`ai init`**

The `ai init` commands allows you to initialise or update your configuration (such as your API key). It also offers the option to validate your configuration:

```
$ ai init

Welcome to Terminal AI

An OpenAI or compatible key is required.
To get a free key follow the guide at:
  https://github.com/dwmkerr/terminal-ai#api-key

✔ Your API key provider: Gemini (OpenAI Compatible)
✔ API Key: ******
...
```

This command also allows advanced configuration such as the model to be updated.

**`ai check`**

The `ai check` command validates your configuration, ensuring your OpenAI API key is configured correctly:

```
$ ai check

✔ Checking internet connection...
✔ Checking Base URL https://generativelanguage.googleapis.com/v1beta/openai/...
✔ Checking API key...
✔ Checking Model models/gemini-2.0-flash...
✔ Checking API key rate limit...
...
```

**`ai config`**

Shows the current configuration, which is loaded from the configuration files in the [`~/.ai`] folder, environment variables and the `prompts` folder.

**`ai config edit`**

Open the configuration file `~/.ai/config.yaml` in `$EDITOR`.

### Error Codes

All error codes are documented at [`src/lib/errors.ts`](./src/lib/errors.ts).

## API Key

To make calls to an AI provider such as OpenAI, you will need an API key. If you have an API key, simply run `ai init` and follow the instructions.

If you do not have an API key you can use a provider such as Google Gemini, which allows you to create a key for free and without a credit card.

To get a free API key, go to https://ai.google.dev/gemini-api/docs/api-key and choose "Get a Gemini API Key" and then "Create API Key":

<image alt="Screenshot of Create API Key" src="./docs/images/gemini-api-key.png" width="120px" />

Save this key to a safe location. Then run `ai init` and follow the instructions - be sure to choose `Gemini (OpenAI Compatible)` as the provider in the first step:

```
Welcome to Terminal AI

An OpenAI or compatible key is required.
To get a free key follow the guide at:
  https://github.com/dwmkerr/terminal-ai#api-key

✔ Your API key provider: Gemini (OpenAI Compatible)
✔ API Key: ******
? Test API Key & Configuration? (y/N)
```

You can configure multiple providers and update your configuration by running `ai init` at any time. Check the [Reference Configuration Documentation](./docs/configuration.md#reference-configuration) for more information and examples of how to configure common providers.

## Configuration

Configuration is loaded from the `~/.ai/config.yaml` file. Specific parameters can also be set or overridden using Environment Variables.

You can set up your configuration interactively by running `ai init`. You can test all of the configuration parameters you have set with `ai check` - this will verify your API key, rate limits, the configured model and more.

Detailed in instructions for how to configure `ai` are in the [Configuration Documentation](./docs/configuration.md).

If you want to run `ai` without interactively initialising first (for example, in a CI/CD environment or when using a GitHub action such as [`terminal-ai-action`](https://github.com/dwmkerr/terminal-ai-action)) you can create this configuration file yourself. If you can only specify an API key in your configuration, `ai` will assume you are using OpenAI. This means if you have an OpenAI key you can simply do this:

```yaml
apiKey: <Your Key>                    # Required.
baseURL: "https://api.openai.com/v1/" # Optional.
model: "gpt-3.5-turbo"                # Optional.
```

Or you can set the `AI_API_KEY` environment variable:

```bash
export AI_API_KEY="<your key"                   # Required.
export AI_BASE_URL="https://api.openai.com/v1/" # Optional.
export AI_MODEL="gpt-3.5-turbo"                 # Optional.
```

To configure multiple providers or advanced options, check the [Configuration Documentation](./docs/configuration.md).

## Integrations

Integration is available out-of-the-box for [Langfuse](https://langfuse.com/). See the [Integrations Guide](./docs/integrations.md) for details.

## Evaluations

Evaluations test that `ai` behaves correctly in key scenarios. Find them in the [`evaluations/`](./evaluations/) folder.

Run locally:

```bash
make eval
```

Each evaluation has a `run.sh` script and a `grader.sh` that verifies output. Results are generated as HTML in `evaluations/output/`.

Evaluations run automatically on pull requests via GitHub Actions.

## Documentation

- [Configuration](./docs/configuration.md)
- [Developer Guide](./docs/developer-guide.md)
- [Integrations Guide](./docs/integrations.md)
- [Providers: Setting Up Ollama](./docs/providers/ollama.md)
- [Experimental Features](./docs/experimental-features.md)
- [Providers: Setting Up Ollama](./docs/providers/ollama.md)
- [Providers: Setting Up MSTY](./docs/providers/msty.md)
- [Providers: Setting Up LiteLLM](./docs/providers/litellm.md)
