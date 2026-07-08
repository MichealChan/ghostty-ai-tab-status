# Ghostty AI Tab Status

Show Codex and Claude Code process status in Ghostty tab titles.

Ghostty does not currently expose a standard plugin marketplace or tab-color plugin API. This project uses the portable terminal title mechanism instead, so it works as a fish shell integration rather than a Ghostty plugin.

## What It Shows

```text
some-better    ordinary shell tab
◌ some-better  codex or claude is running
● some-better  codex or claude exited and the tab is waiting
```

This version runs Codex and Claude through a small PTY proxy. The proxy keeps the tools interactive, scans their terminal output, and marks the tab as running when it sees text like `Working (... esc to interrupt)`.

## Install

```fish
fish install.fish
```

Open a new Ghostty tab after installing.

Ghostty's built-in shell integration can override terminal titles with its own path and spinner state. Disable Ghostty shell integration if you want this tool to own the tab title:

```text
shell-integration = none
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
