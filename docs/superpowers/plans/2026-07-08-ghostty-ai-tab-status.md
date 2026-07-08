# Ghostty AI Tab Status Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a small fish shell integration that marks Ghostty tab titles while Codex or Claude is running and leaves ordinary shell tabs unchanged.

**Architecture:** Fish wrapper functions named `codex` and `claude` call the real binaries through `command`, emit terminal title escape sequences before and after execution, and preserve the wrapped command exit status. A shared helper owns title formatting and environment switches. An installer copies the functions into the user's fish configuration.

**Tech Stack:** fish shell functions, OSC terminal title escape sequence, plain shell tests.

---

### Task 1: Test Status Wrapper Behavior

**Files:**
- Create: `tests/run.fish`
- Create: `tests/fixtures/bin/codex`
- Create: `tests/fixtures/bin/claude`

- [ ] **Step 1: Write failing tests**

```fish
#!/opt/homebrew/bin/fish

set -l root (dirname (dirname (status filename)))
set -gx PATH "$root/tests/fixtures/bin" $PATH
set -gx AI_TAB_STATUS_FORCE 1
set -gx AI_TAB_STATUS_PROJECT test-project

source "$root/functions/__ai_tab_status.fish"
source "$root/functions/codex.fish"
source "$root/functions/claude.fish"

function assert_contains
    set -l haystack $argv[1]
    set -l needle $argv[2]
    string match -q "*$needle*" -- $haystack
end

set -l codex_output (codex hello 2>&1)
set -l codex_status $status
test $codex_status -eq 7
assert_contains "$codex_output" "◌ test-project"
assert_contains "$codex_output" "fake codex hello"
assert_contains "$codex_output" "● test-project"

set -l claude_output (claude --version 2>&1)
set -l claude_status $status
test $claude_status -eq 9
assert_contains "$claude_output" "◌ test-project"
assert_contains "$claude_output" "fake claude --version"
assert_contains "$claude_output" "● test-project"
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `fish tests/run.fish`

Expected: FAIL because the fish functions do not exist yet.

### Task 2: Implement Fish Functions

**Files:**
- Create: `functions/__ai_tab_status.fish`
- Create: `functions/codex.fish`
- Create: `functions/claude.fish`

- [ ] **Step 1: Add shared helper**

The helper should emit OSC title updates only when running in Ghostty, or when `AI_TAB_STATUS_FORCE=1` is set for tests.

- [ ] **Step 2: Add wrappers**

Each wrapper should:
- Set running title before invoking the real command.
- Invoke the external command with all original arguments.
- Capture and return the real exit status.
- Set completed title after the command exits.

- [ ] **Step 3: Run tests to verify they pass**

Run: `fish tests/run.fish`

Expected: PASS with exit code 0.

### Task 3: Add Installer And Documentation

**Files:**
- Create: `install.fish`
- Create: `uninstall.fish`
- Create: `README.md`
- Create: `.gitignore`

- [ ] **Step 1: Add installer**

Copy `functions/*.fish` to `~/.config/fish/functions`.

- [ ] **Step 2: Add uninstaller**

Remove the installed function files.

- [ ] **Step 3: Document usage**

Explain Ghostty limitation, fish install, status symbols, supported commands, and publishing path.

- [ ] **Step 4: Verify**

Run:
- `fish tests/run.fish`
- `fish install.fish`
- `fish -lc 'functions -q codex; and functions -q claude; and functions -q __ai_tab_status'`

Expected: all commands exit 0.
