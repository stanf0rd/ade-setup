# ade-setup

My agentic development environment on macOS. Two things live here:

- **The look:** one light/dark theme that follows the system appearance across Ghostty, fish, herdr,
  Zed and the Claude Code status line.
- **The agents:** the rules, skills and defaults I give to Claude Code and Codex, shared between the
  two where possible.

## Install

```sh
git clone <this repo> ~/dotfiles && ~/dotfiles/install.sh
```

The clone has to live at `~/dotfiles`: the agent rules refer to files there by that path.

Needed on a fresh account: Ghostty, fish 4.x from Homebrew, herdr 0.9 or newer, Zed, Claude Code,
`jq`, and the fish prompt (`fisher install jorgebucaran/fisher rafaelrinaldi/pure`). Optional: Codex,
`rg` for `agents/usage.sh`, and `glab` for the review skills. Zed installs its theme and language
extensions itself on its next start. The first Ponytail install needs network access to GitHub.

## The look

Dark colors are the hand-tuned ones; light is Solarized Light with a darker foreground.

| Path | What |
| --- | --- |
| `ghostty/config`, `ghostty/themes/mine-{dark,light}` | `theme = light:mine-light,dark:mine-dark`, colors only in the theme files; starts fish and maps cmd+b to herdr's prefix |
| `fish/themes/mine.theme` | `[dark]` / `[light]` / `[unknown]` fish syntax colors |
| `fish/conf.d/theme.fish` | picks the theme and switches pure prompt colors on `fish_terminal_color_theme` |
| `herdr/config.toml` | `[theme] auto_switch = true`; sidebar rows with ticket, git status and each space's agents; agent labels on pane borders |
| `zed/settings.json` | `theme` and `icon_theme` in `mode: system`; auto-installs the theme and language extensions |
| `claude/statusline.sh` | Claude Code status line: model · effort, lines changed vs main, context and 5h/7d limit bars in the prompt colors of the current appearance (needs `jq`) |

## herdr plugins

| Path | What |
| --- | --- |
| `herdr/plugins/space-agents` | lists each workspace's agents inside its sidebar row, as the `$a1`..`$a6` tokens (needs `jq`) |
| `herdr/plugins/ticket-token` | shows the ticket ID found in a workspace's git branch as the `$ticket` token; the pattern is in its `sync.sh` |

`install.sh` does not link these. Link each one once:

```sh
herdr plugin link ~/dotfiles/herdr/plugins/space-agents
herdr plugin link ~/dotfiles/herdr/plugins/ticket-token
```

## The agents

| Path | What |
| --- | --- |
| `agents/AGENTS.md` | rules for every coding agent: act only on a command, delegate to workers, git and code rules, how to write to me. It is Codex's `AGENTS.md`, and Claude Code imports it |
| `claude/CLAUDE.md` | user-level Claude Code instructions: imports `AGENTS.md`, then adds subagent rules and, where Codex is installed, Codex as a second worker pool |
| `agents/usage.sh` | prints Claude and Codex usage (5h and weekly) and which pool to use for the next worker; the Claude figures come from a cache that `claude/statusline.sh` writes (needs `rg`, `jq`) |
| `agents/skills/proportionality-review` | skill for Claude Code and Codex: checks whether a merge request or branch is the right size for its task (MR lookup needs `glab`) |
| `agents/skills/evidence-review` | skill for Claude Code and Codex that checks whether a merge request or branch proves its claims |
| `agents/skills/mr-review` | skill for Claude Code and Codex that runs a colleague's merge request review end to end: publishes it, watches for the author's fixes, checks again and approves (needs `glab`) |
| `claude/settings.json` | initial Claude defaults: Bash sandbox, auto theme, status line and Ponytail enabled |
| `codex/config.toml` | initial Codex defaults: on-request approvals, automatic review, workspace write sandbox and up to 8 agent threads per session |
| `codex/statusline.toml` | Codex native status line: model + reasoning, committed branch changes, context used, and 5h/weekly allowance remaining; colors follow the active Codex theme. Applied by hand, see below |

Work rules live in `agents/takeprofit.md`, which git ignores and this repo does not contain.
`CLAUDE.md` imports it and `AGENTS.md` points to it; on a machine without that file those references
point at nothing.

## What `install.sh` does

It symlinks the theme files, `claude/statusline.sh`, `claude/CLAUDE.md` (to `~/.claude/CLAUDE.md`),
`agents/AGENTS.md` (to `~/.codex/AGENTS.md`) and the three skills (to both `~/.claude/skills` and
`~/.codex/skills`). If an app ever rewrites its config and replaces a link with a plain file,
`install.sh` keeps that file as `*.bak` next to the new link. If that backup already exists, it stops
before replacing either file; move the backup before rerunning.

It copies the Codex and Claude templates with mode `0600` only when the destination is missing.
Existing files and symlinks are left unchanged by seeding; later template edits are not reapplied.
Codex’s config destination honors `CODEX_HOME`. Credential restrictions are not included.

It registers the `DietrichGebert/ponytail` marketplace and installs
[Ponytail](https://github.com/DietrichGebert/ponytail) through native Claude commands, and through
Codex commands when `codex` is installed. The initial Claude template enables it; an already
installed but disabled Claude plugin stays disabled. Native commands can update application-managed
plugin configuration and metadata; versions are not pinned. Codex hook trust is preserved. After the
first Codex install, open `/hooks`, review and trust Ponytail’s hooks, then start a new session.

## By hand

The Codex status line stays machine-local. To restore `codex/statusline.toml`,
open `/statusline` in Codex, select `model-with-reasoning`, `branch-changes`, `context-used`,
`five-hour-limit`, and `weekly-limit` in that order, and enable theme colors. Alternatively, merge
the fragment's two settings into the existing `[tui]` section in `~/.codex/config.toml` (create that
section only if absent), then restart Codex. Preserve the rest of the config.

After `install.sh`: reload Ghostty with `cmd+shift+,`, run `herdr server reload-config`, and open a
new fish shell.

## Check

Check installer regressions without changing local configs: `sh check-scripts.sh`.
