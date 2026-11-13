#!/bin/sh
set -eu
D=$(cd "$(dirname "$0")" && pwd)
eval "$(sed -n '/^link() {$/,/^}$/p; /^seed() {$/,/^}$/p' "$D/install.sh")"
temporary=$(mktemp -d)
trap 'rm -rf "$temporary"' EXIT HUP INT TERM
umask 022

for template in codex/config.toml claude/settings.json; do
    destination="$temporary/$template"
    seed "$template" "$destination"
    cmp "$D/$template" "$destination"
    [ "$(ls -ld "$destination" | cut -c 1-10)" = '-rw-------' ]
    seed "$template" "$destination"
    cmp "$D/$template" "$destination"
    printf 'local config\n' > "$destination"
    seed "$template" "$destination"
    [ "$(cat "$destination")" = 'local config' ]
    for target in "$D/$template" "$temporary/missing"; do
        rm "$destination"
        ln -s "$target" "$destination"
        seed "$template" "$destination"
        [ -L "$destination" ] && [ "$(readlink "$destination")" = "$target" ]
    done
done

destination="$temporary/link"
printf 'original\n' > "$destination"
link codex/config.toml "$destination"
link codex/config.toml "$destination"
[ "$(cat "$destination.bak")" = original ]
rm "$destination"
printf 'replacement\n' > "$destination"
for collision in file symlink; do
    if [ "$collision" = symlink ]; then
        rm "$destination.bak"
        ln -s "$temporary/missing" "$destination.bak"
    fi
    if link codex/config.toml "$destination"; then
        echo 'expected backup collision refusal' >&2
        exit 1
    fi
    [ "$(cat "$destination")" = replacement ]
done
sh -n "$D/install.sh"
echo 'PASS: first seeds 0600, existing files/symlinks unchanged, safe reruns and backup collisions'
