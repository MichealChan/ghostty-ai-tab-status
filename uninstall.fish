#!/usr/bin/env fish

set -l target_dir "$HOME/.config/fish/functions"

rm -f "$target_dir/__ai_tab_status.fish"
rm -f "$target_dir/codex.fish"
rm -f "$target_dir/claude.fish"
rm -f "$HOME/.local/bin/ai-tab-status"

echo "Removed Ghostty AI tab status fish functions from $target_dir"
