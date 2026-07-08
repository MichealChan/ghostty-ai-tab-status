#!/opt/homebrew/bin/fish

set -l root (dirname (dirname (status filename)))
set -gx PATH "$root/tests/fixtures/bin" $PATH
set -gx AI_TAB_STATUS_FORCE 1
set -gx AI_TAB_STATUS_PROJECT test-project

source "$root/functions/__ai_tab_status.fish"
source "$root/functions/codex.fish"
source "$root/functions/claude.fish"
source "$root/functions/fish_title.fish"

function fail
    echo "FAIL: $argv" >&2
    exit 1
end

function assert_contains
    set -l haystack $argv[1]
    set -l needle $argv[2]

    string match -q "*$needle*" -- $haystack
    or fail "expected output to contain '$needle'"
end

set -l codex_output (codex hello 2>&1)
set -l codex_status $status
test $codex_status -eq 7
or fail "expected codex status 7, got $codex_status"
assert_contains "$codex_output" "◌ test-project"
assert_contains "$codex_output" "fake codex hello"
assert_contains "$codex_output" "● test-project"

set -l claude_output (claude --version 2>&1)
set -l claude_status $status
test $claude_status -eq 9
or fail "expected claude status 9, got $claude_status"
assert_contains "$claude_output" "◌ test-project"
assert_contains "$claude_output" "fake claude --version"
assert_contains "$claude_output" "● test-project"

set -l done_title (fish_title)
test "$done_title" = "● test-project"
or fail "expected fish_title to persist done status, got '$done_title'"

set -l temp_config "$root/tests/tmp/config"
rm -rf "$root/tests/tmp"
mkdir -p "$temp_config/fish/functions"
cp "$root/functions/"*.fish "$temp_config/fish/functions/"

set -l autoload_output (env XDG_CONFIG_HOME="$temp_config" PATH="$root/tests/fixtures/bin:$PATH" AI_TAB_STATUS_FORCE=1 AI_TAB_STATUS_PROJECT=test-project fish -lc 'codex autoload; set -l codex_status $status; fish_title; echo status=$codex_status' 2>&1)
set -l autoload_status $status
test $autoload_status -eq 0
or fail "expected autoload shell status 0, got $autoload_status"
assert_contains "$autoload_output" "◌ test-project"
assert_contains "$autoload_output" "fake codex autoload"
assert_contains "$autoload_output" "● test-project"
assert_contains "$autoload_output" "status=7"

set -l reset_output (codex title-reset 2>&1)
set -l reset_status $status
test $reset_status -eq 7
or fail "expected title-reset codex status 7, got $reset_status"
assert_contains "$reset_output" "codex-own-title"
set -l running_count (string match -ar "◌ test-project" -- $reset_output | count)
test $running_count -ge 2
or fail "expected heartbeat to repeat running title, saw $running_count running title update(s)"

echo "PASS"
