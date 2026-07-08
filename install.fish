#!/usr/bin/env fish

set -l source_dir (dirname (status filename))
set -l target_dir "$HOME/.config/fish/functions"

mkdir -p "$target_dir"

for file in "$source_dir"/functions/*.fish
    cp "$file" "$target_dir"/
end

echo "Installed Ghostty AI tab status fish functions to $target_dir"
echo "Open a new Ghostty tab, then run codex or claude."
