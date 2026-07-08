#!/usr/bin/env fish

set -l source_dir (dirname (status filename))
set -l target_dir "$HOME/.config/fish/functions"
set -l bin_dir "$HOME/.local/bin"

mkdir -p "$target_dir"
mkdir -p "$bin_dir"

for file in "$source_dir"/functions/*.fish
    cp "$file" "$target_dir"/
end

cp "$source_dir/bin/ai-tab-status" "$bin_dir/ai-tab-status"
chmod +x "$bin_dir/ai-tab-status"

echo "Installed Ghostty AI tab status fish functions to $target_dir"
echo "Installed ai-tab-status proxy to $bin_dir"
echo "Open a new Ghostty tab, then run codex or claude."
