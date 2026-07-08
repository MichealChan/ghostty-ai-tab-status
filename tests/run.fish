#!/opt/homebrew/bin/fish

set -l root (dirname (dirname (status filename)))
set -gx PATH "$root/tests/fixtures/bin" $PATH
set -gx AI_TAB_STATUS_FORCE 1
set -gx AI_TAB_STATUS_PROJECT test-project
set -gx AI_TAB_STATUS_PROXY "$root/bin/ai-tab-status"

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
assert_contains "$codex_output" "fake codex hello"

set -l claude_output (claude --version 2>&1)
set -l claude_status $status
test $claude_status -eq 9
or fail "expected claude status 9, got $claude_status"
assert_contains "$claude_output" "fake claude --version"

set -l temp_config "$root/tests/tmp/config"
rm -rf "$root/tests/tmp"
mkdir -p "$temp_config/fish/functions"
cp "$root/functions/"*.fish "$temp_config/fish/functions/"

set -l autoload_output (env XDG_CONFIG_HOME="$temp_config" PATH="$root/tests/fixtures/bin:$PATH" AI_TAB_STATUS_FORCE=1 AI_TAB_STATUS_PROJECT=test-project fish -lc 'codex autoload; set -l codex_status $status; fish_title; echo status=$codex_status' 2>&1)
set -l autoload_status $status
test $autoload_status -eq 0
or fail "expected autoload shell status 0, got $autoload_status"
assert_contains "$autoload_output" "fake codex autoload"
assert_contains "$autoload_output" "status=7"

set -l proxy_output (python3 "$root/bin/ai-tab-status" --project test-project --force -- "$root/tests/fixtures/bin/codex" working 2>&1)
set -l proxy_status $status
test $proxy_status -eq 0
or fail "expected proxy codex status 0, got $proxy_status"
assert_contains "$proxy_output" "Working (1s"
assert_contains "$proxy_output" "]133;D;0"
assert_contains "$proxy_output" "]133;C"
assert_contains "$proxy_output" "🔴 test-project"
assert_contains "$proxy_output" "🟢 test-project"

set -l wrapper_working_output (codex working 2>&1)
set -l wrapper_working_status $status
test $wrapper_working_status -eq 0
or fail "expected wrapper working status 0, got $wrapper_working_status"
assert_contains "$wrapper_working_output" "Working (1s"
assert_contains "$wrapper_working_output" "]133;D;0"
assert_contains "$wrapper_working_output" "]133;C"
assert_contains "$wrapper_working_output" "🔴 test-project"
assert_contains "$wrapper_working_output" "🟢 test-project"

set -l split_output (python3 "$root/bin/ai-tab-status" --project test-project --force -- "$root/tests/fixtures/bin/codex" working-split 2>&1)
set -l split_status $status
test $split_status -eq 0
or fail "expected split working status 0, got $split_status"
assert_contains "$split_output" "🔴 test-project"
assert_contains "$split_output" "🟢 test-project"

echo "PASS"
