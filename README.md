# dotfiles

Light/dark theme setup that follows the macOS appearance, for Ghostty, fish, herdr, Zed and Claude Code.
Dark colors are the hand-tuned ones; light is Solarized Light with a darker foreground.

```sh
git clone <this repo> ~/dotfiles && ~/dotfiles/install.sh
```

Prerequisites on a fresh account: Ghostty, fish 4.x, herdr, Zed, Codex, Claude Code, and the fish prompt
(`fisher install jorgebucaran/fisher rafaelrinaldi/pure`). Zed installs the Solarized theme
extension itself on its next start. Codex and Claude Code must support their `plugin` CLI commands;
the first Ponytail install needs network access to GitHub.

| Path | What |
| --- | --- |
| `ghostty/config`, `ghostty/themes/mine-{dark,light}` | `theme = light:mine-light,dark:mine-dark`, colors only in the theme files |
| `fish/themes/mine.theme` | `[dark]` / `[light]` / `[unknown]` fish syntax colors |
| `fish/conf.d/theme.fish` | picks the theme and switches pure prompt colors on `fish_terminal_color_theme` |
| `herdr/config.toml` | `[theme] auto_switch = true` |
| `zed/settings.json` | `theme` and `icon_theme` in `mode: system` |
| `claude/statusline.sh` | Claude Code status line: model · effort, lines changed vs main, context and 5h/7d limit bars in the prompt colors of the current appearance (needs `jq`) |
| `codex/config.toml` | Initial Codex defaults: on-request approvals, automatic review and workspace write sandbox |
| `claude/settings.json` | Initial Claude defaults: Bash sandbox, auto theme, statusline and Ponytail enabled |
| `codex/statusline.toml` | Codex native status line: model + reasoning, committed branch changes, context used, and 5h/weekly allowance remaining; colors follow the active Codex theme |
| `claude/CLAUDE.md` | user-level Claude Code instructions: delegate research, chores and implementation to subagents |
| `agents/AGENTS.md` | agent rules shared by Claude Code and Codex |
| `agents/usage.sh` | prints Claude and Codex usage (5h and weekly) and which pool to use for the next worker; the Claude figures come from a cache that `claude/statusline.sh` writes (needs `rg`, `jq`) |
| `agents/skills/proportionality-review` | skill for Claude Code and Codex: checks whether a merge request or branch is the right size for its task (MR lookup needs `glab`) |
| `agents/skills/evidence-review` | skill for Claude Code and Codex that checks whether a merge request or branch proves its claims |
| `agents/skills/mr-review` | skill for Claude Code and Codex that runs a colleague's merge request review end to end: publishes it, watches for the author's fixes, checks again and approves (needs `glab`) |

`install.sh` symlinks the files. If an app ever rewrites its config and replaces a link with a plain
file, `install.sh` keeps that file as `*.bak` next to the new link. If that backup already exists,
it stops before replacing either file; move the backup before rerunning.

`install.sh` copies the Codex and Claude templates with mode `0600` only when the destination is
missing. Existing files and symlinks are left unchanged by seeding; later template edits are not
reapplied. Codex’s config destination honors `CODEX_HOME`. Credential restrictions are not included.

`install.sh` registers the `DietrichGebert/ponytail` marketplace and installs
[Ponytail](https://github.com/DietrichGebert/ponytail) through native Codex and Claude commands.
The initial Claude template enables it; an already installed but disabled Claude plugin stays disabled.
Native commands can update application-managed plugin configuration and metadata; versions are not
pinned. Codex hook trust is preserved. After the first Codex install, open `/hooks`, review and trust
Ponytail’s hooks, then start a new session.

The Codex status line stays machine-local. To restore `codex/statusline.toml`,
open `/statusline` in Codex, select `model-with-reasoning`, `branch-changes`, `context-used`,
`five-hour-limit`, and `weekly-limit` in that order, and enable theme colors. Alternatively, merge
the fragment's two settings into the existing `[tui]` section in `~/.codex/config.toml` (create that
section only if absent), then restart Codex. Preserve the rest of the config.

Check installer regressions without changing local configs: `sh check-scripts.sh`.
