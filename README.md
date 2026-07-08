# Ghostty AI Tab Status

Show Codex and Claude Code working status in Ghostty tab titles.

This is a fish shell integration plus a small PTY proxy. It is not a Ghostty plugin, because Ghostty does not currently expose a marketplace-style plugin API for tab status extensions.

## Preview

```text
some-better    ordinary shell tab
🔴 some-better  Codex or Claude is working
🟢 some-better  Codex or Claude finished and is waiting
```

Ordinary tabs keep Ghostty's native shell integration behavior. The red/green markers are only emitted by the wrapped `codex` and `claude` commands.

## How It Works

The installer adds fish functions named `codex` and `claude`. Those functions start `~/.local/bin/ai-tab-status`, which then starts the real Codex or Claude binary inside a PTY.

The proxy keeps the command interactive and watches terminal output for working-state text such as:

```text
Working (... esc to interrupt)
```

When that text appears, the proxy emits:

- Ghostty OSC 133 command-start signal
- `🔴 <project>` tab title

When the working state stops or the command exits, it emits:

- Ghostty OSC 133 command-done signal
- `🟢 <project>` tab title

## Requirements

- macOS with Ghostty
- fish shell
- Python 3
- Codex and/or Claude Code installed

## Install

Clone the repo and run:

```fish
fish install.fish
```

Then add this line to `~/.config/ghostty/config`:

```text
shell-integration-features = no-title
```

Restart Ghostty completely.

In a new Ghostty tab, verify that `title` is no longer listed:

```fish
echo $GHOSTTY_SHELL_FEATURES
```

Good:

```text
cursor:blink,path
```

Bad:

```text
cursor:blink,path,title
```

If `title` is still present, Ghostty is still overriding tab titles and the red/green markers will not be visible.

## Usage

Use Codex and Claude normally:

```fish
codex
claude
```

Existing aliases that call those commands continue to work, for example:

```fish
alias cc='claude'
```

## Configuration

Disable status titles:

```fish
set -Ux AI_TAB_STATUS_DISABLE 1
```

Override the displayed project name:

```fish
set -Ux AI_TAB_STATUS_PROJECT my-project
```

Override status markers:

```fish
set -Ux AI_TAB_STATUS_RUNNING_MARKER "🔴"
set -Ux AI_TAB_STATUS_DONE_MARKER "🟢"
```

Use a custom proxy path:

```fish
set -Ux AI_TAB_STATUS_PROXY /path/to/ai-tab-status
```

## Uninstall

```fish
fish uninstall.fish
```

Remove this line from `~/.config/ghostty/config` if you no longer need custom tab titles:

```text
shell-integration-features = no-title
```

## Test

```fish
fish tests/run.fish
```

## Limitations

- The first version supports fish only.
- The working-state detector is based on terminal output text. If Codex or Claude changes its wording, the pattern may need updating.
- Ghostty must not include `title` in `GHOSTTY_SHELL_FEATURES`; otherwise Ghostty's own title integration can overwrite the red/green marker.

## Roadmap

- zsh support
- bash support
- Fisher package support
- More AI CLI detectors
