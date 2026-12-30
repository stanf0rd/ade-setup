#!/bin/sh
set -eu
D=$(cd "$(dirname "$0")" && pwd)

link() {
    mkdir -p "$(dirname "$2")"
    if [ -e "$2" ] && [ ! -L "$2" ]; then
        if [ -e "$2.bak" ] || [ -L "$2.bak" ]; then
            echo "backup already exists: $2.bak; move it before rerunning" >&2
            return 1
        fi
        mv "$2" "$2.bak"
        echo "kept existing $2 as $2.bak"
    fi
    ln -sfn "$D/$1" "$2"
}

seed() {
    if [ ! -e "$2" ] && [ ! -L "$2" ]; then
        mkdir -p "$(dirname "$2")"
        install -m 600 "$D/$1" "$2"
    fi
}

link ghostty/config         ~/.config/ghostty/config
link ghostty/themes         ~/.config/ghostty/themes
link fish/conf.d/theme.fish ~/.config/fish/conf.d/theme.fish
link fish/themes/mine.theme ~/.config/fish/themes/mine.theme
link herdr/config.toml      ~/.config/herdr/config.toml
link zed/settings.json      ~/.config/zed/settings.json
link claude/statusline.sh   ~/.claude/statusline.sh
link claude/CLAUDE.md       ~/.claude/CLAUDE.md
link agents/AGENTS.md       ~/.codex/AGENTS.md
link agents/skills/proportionality-review ~/.claude/skills/proportionality-review
link agents/skills/proportionality-review ~/.codex/skills/proportionality-review
link agents/skills/evidence-review ~/.claude/skills/evidence-review
link agents/skills/evidence-review ~/.codex/skills/evidence-review
link agents/skills/mr-review ~/.claude/skills/mr-review
link agents/skills/mr-review ~/.codex/skills/mr-review

herdr plugin link "$D/herdr/plugins/space-agents" >/dev/null
herdr plugin link "$D/herdr/plugins/ticket-token" >/dev/null

seed codex/config.toml "${CODEX_HOME:-$HOME/.codex}/config.toml"
seed claude/settings.json "$HOME/.claude/settings.json"

if command -v codex >/dev/null; then
    codex plugin marketplace add DietrichGebert/ponytail
    codex plugin add ponytail@ponytail
fi
claude plugin marketplace add DietrichGebert/ponytail --scope user
claude plugin install ponytail@ponytail --scope user

echo "done. Ghostty: cmd+shift+, to reload. herdr: herdr server reload-config. fish: open a new shell."
