# OpenCode Senior Mentor Agent

A custom [OpenCode](https://opencode.ai) agent that teaches you code like a senior engineer mentoring an intern — step by step, with explanations, trade-offs, and commented code.

## What it does

Instead of just dumping code, this agent:

1. Clarifies vague questions before writing anything
2. Explains the problem in plain English
3. Walks through the design approach step by step
4. Explains trade-offs and why this approach was chosen
5. Writes clean, production-quality code with inline comments
6. Explains the code section by section after writing it
7. Suggests improvements and edge cases

## Cost optimization

| Agent | Model | Purpose |
|---|---|---|
| Build | `github-copilot/claude-sonnet-4.6` | Full implementation |
| Plan | `github-copilot/claude-sonnet-4.6` | Architecture planning |
| **senior-mentor** | `github-copilot/claude-haiku-4.5` | Teaching & explanation |

The expensive model plans. The cheap model does all the verbose teaching output — which is where your token cost actually lives.

## Workflow

```
1. Press Tab → switch to Plan agent
   "Plan how to implement a binary search tree"
   → Full model creates the plan

2. Press Tab → switch to senior-mentor
   "Yes, proceed"
   → Cheap model teaches it section by section

3. Press Tab → switch to Build agent (optional)
   "Now implement it"
   → Full model writes the final production code
```

## Install

### Clone and run

```bash
git clone https://github.com/YOUR_USERNAME/opencode-senior-mentor.git
cd opencode-senior-mentor
chmod +x install.sh
./install.sh
```

### What the script does

- Creates `~/.config/opencode/agents/` if it doesn't exist
- Copies `agents/senior-mentor.md` → `~/.config/opencode/agents/senior-mentor.md`
- Copies `opencode.json` → `~/.config/opencode/opencode.json`
- Backs up any existing files before overwriting
- Safe to run multiple times

### Requirements

- macOS (or Linux with `~/.config` support)
- [OpenCode](https://opencode.ai) installed and in your PATH
- GitHub Copilot configured in OpenCode (`/connect` → select GitHub Copilot)

## File structure

```
opencode-senior-mentor/
├── install.sh                   # Run this to install
├── opencode.json                # Sets default model to claude-sonnet-4.6
├── agents/
│   └── senior-mentor.md        # The agent definition and system prompt
└── README.md
```

## Customizing the model

To change the cheap model used for teaching, edit `agents/senior-mentor.md` and update the `model:` field in the frontmatter:

```yaml
---
model: github-copilot/claude-haiku-4.5   # change this
---
```

Available cheap GitHub Copilot models:
- `github-copilot/claude-haiku-4.5` — best at structured prompts
- `github-copilot/gpt-5-mini` — fast and cheap
- `github-copilot/gpt-5.1-codex-mini` — code-focused mini model
- `github-copilot/gemini-3-flash-preview` — very fast

## Using on a new machine

```bash
# 1. Install OpenCode
curl -fsSL https://opencode.ai/install | bash

# 2. Configure GitHub Copilot
opencode
# Run: /connect → select GitHub Copilot → paste API key

# 3. Install this agent
git clone https://github.com/YOUR_USERNAME/opencode-senior-mentor.git
cd opencode-senior-mentor && ./install.sh
```
