# Ghostty AI Tab Status

Show Codex and Claude Code process status in Ghostty tab titles.

Ghostty does not currently expose a standard plugin marketplace or tab-color plugin API. This project uses the portable terminal title mechanism instead, so it works as a fish shell integration rather than a Ghostty plugin.

## What It Shows

```text
some-better    ordinary shell tab
◌ some-better  codex or claude is running
● some-better  codex or claude exited and the tab is waiting
```

This first version tracks the wrapped process. It can tell when `codex` or `claude` starts and exits. It does not inspect the internal interactive state of those tools while they remain open.

While the wrapped command is running, the integration refreshes the running title periodically. This keeps the `◌` marker visible even if the wrapped tool updates the terminal title after startup.

## Install

```fish
fish install.fish
```

Open a new Ghostty tab after installing.

Ghostty's built-in shell integration can also manage the terminal title. Disable only that title feature so the fish status title can stay visible:

```text
shell-integration-features = no-title
```

Add that line to `~/.config/ghostty/config`, then restart Ghostty.

## Uninstall

```fish
fish uninstall.fish
```

## Supported Shell

- fish

The wrappers are installed as fish functions:

- `codex`
- `claude`
- `fish_title`

They call the real external commands with `command codex` and `command claude`, so existing aliases like `cc='claude'` continue to work.

`fish_title` is included because fish refreshes the terminal title when the prompt returns. Without this integration, the completed `●` status can be overwritten immediately by fish's default title.

## Configuration

Disable status titles:

```fish
set -Ux AI_TAB_STATUS_DISABLE 1
```

Override the displayed project name:

```fish
set -Ux AI_TAB_STATUS_PROJECT my-project
```

## Test

```fish
fish tests/run.fish
```

## Publishing

This is best published as a normal GitHub repository or fish plugin, not as a Ghostty marketplace extension. A future release can add Fisher support and zsh/bash wrappers.
