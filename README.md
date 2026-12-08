# dotmodules

A collection of small, self-contained utilities and environment configurations designed to be installed independently into individual Git repositories or local developer environments.

## Structure

Each module lives under `modules/<name>/` with its own configuration, assets, and idempotent `install.sh`:

- **`commit-msg-suggest`** *(repo)* — `prepare-commit-msg` hook that inspects staged diffs and prints multiple Conventional Commit suggestions via `opencode` (with optional local Ollama fallback) but most importantly it does so with a free LLM model, thats why I use opencode or ollama if it exists.

## Quick Install

Install a module directly via `curl` without cloning the repository:

```bash
# Install into the current Git repository
curl -LsSf [https://raw.githubusercontent.com/](https://raw.githubusercontent.com/)Samxx97/dotmodules/main/modules/commit-msg-suggest/install.sh | sh

# Or target a specific repository path
curl -LsSf [https://raw.githubusercontent.com/](https://raw.githubusercontent.com/)Samxx97/dotmodules/main/modules/commit-msg-suggest/install.sh | sh -s -- /path/to/repo
```



## Repo Architecture

```text 
dotmodules/
├── README.md
├── LICENSE
├── bin/ TODO
│   └── kit  TODO                    # Optional CLI entrypoint (install / list / sync)
├── modules/
│   ├── commit-msg-suggest/      # Git/project-scoped utility
│   │   ├── module.toml          # Metadata + install targets + scope
│   │   ├── install.sh           # Idempotent installer for target repo or user env
│   │   ├── prepare-commit-msg
│   │   └── README.md
│   ├── neovim-basics/           # User/machine-scoped utility
│   │   ├── module.toml
│   │   ├── install.sh
│   │   └── init.lua
│   └── shell-helpers/           # User/machine-scoped utility
│       ├── module.toml
│       ├── install.sh
│       └── functions.sh
└── templates/                   # Optional snippets/stubs for target repos


This is the planned directory structure, some files are currently missing as they are planned for future, when the need for them arises

```