#!/bin/bash

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# install pinned extensions from extensions.txt (publisher.name@version per line)
if ! command -v code > /dev/null 2>&1; then
    echo "The 'code' CLI is not on your PATH. In VS Code run: Shell Command: Install 'code' command in PATH"
    exit 1
fi

echo "Installing pinned extensions from extensions.txt"
failed=()
while IFS= read -r ext || [[ -n "$ext" ]]; do
    # skip blank lines and comments
    [[ -z "$ext" || "$ext" == \#* ]] && continue
    echo "    ${ext}"
    if ! code --install-extension "$ext" --force > /dev/null 2>&1; then
        failed+=("$ext")
    fi
done < "${script_dir}/extensions.txt"

if (( ${#failed[@]} > 0 )); then
    echo ""
    echo "These extensions failed to install (internal/unpublished, or the pinned version is unavailable):"
    printf '    %s\n' "${failed[@]}"
fi
echo ""

# determine location of settings/keybindings
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    dotfile_dir="${HOME}/.config/Code/User/"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    dotfile_dir="${HOME}/Library/Application Support/Code/User/"
fi
settings_file="${dotfile_dir}settings.json"
keybindings_file="${dotfile_dir}keybindings.json"

# backup old settings/keybindings
echo "Backing up old settings/keybindings:"
if [[ -f "$settings_file" ]]; then
    mv "${settings_file}" "${settings_file}.old"
    echo "    ${settings_file} -> ${settings_file}.old"
fi
if [[ -f "$keybindings_file" ]]; then
    mv "${keybindings_file}" "${keybindings_file}.old"
    echo "    ${keybindings_file} -> ${keybindings_file}.old"
fi

echo ""
echo "Linking this repo's settings/keybindings to:"
ln -s "${PWD}/settings.json" "${settings_file}"
echo "    ${PWD}/settings.json -> ${settings_file}"
ln -s "${PWD}/keybindings.json" "${keybindings_file}"
echo "${PWD}/keybindings.json -> ${keybindings_file}"
