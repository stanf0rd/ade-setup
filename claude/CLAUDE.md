@~/dotfiles/agents/AGENTS.md
@~/dotfiles/agents/takeprofit.md

# Claude only

- Codex may work in any directory.

Claude subagents:
- Follow-up on an existing agent's work → SendMessage to it, don't spawn a new one.
- Needs our conversation's context → use a fork. A fork is the one case that runs on the lead's model and carries the conversation instead of a brief. Use it only when the task needs conversation context a brief can't carry; otherwise spawn a worker with a brief.
- The search and planning subagents load no rule files and may not write files. Of the worker rules, their brief carries only the return format and "finish or report a blocker"; the report-to-disk rule does not apply to them.

The two sections below apply only if Codex is installed (`command -v codex` prints a path). If it is not, skip them: every worker is a Claude subagent.

## Codex as a second worker pool

Everything in AGENTS.md applies. On top of it you have two sizeable pools: Opus subagents and Codex workers on Astra, launched from the console. Use both pools. Route by fit first, then by balance; don't drain one while the other sits idle.

- Opus subagents, usually at high or xhigh: work that depends on understanding existing code. Investigating and explaining the codebase, planning support, hunting bugs in existing code, changes in tangled or cross-module areas, existing UI and anything needing visual context.
- Codex workers on Astra: work that is well specified and self-contained. Implementing a settled design, greenfield modules and UI, prototypes, migrations and other bulk or mechanical changes, writing and running tests.
- When a task fits both, follow the usage verdict below; with no verdict, alternate, so both pools get used and I learn where each is stronger.
- Use Astra, not Sol. If Codex is rate-limited or the model is unavailable, tell me instead of silently switching models.
- Don't launch workers in Persistent mode unless I ask.
- Codex workers get scoped briefs. You never hand the lead role to one.

Review is cross-family here, because the other family catches different mistakes: an Astra reviewer checks your non-trivial plans and Claude-side code before you build on them; you or an Opus subagent review Astra's code. For bugs that matter, have both families hunt independently and compare.

In the final report, also say which family did what.

### Balancing the pools by usage

Before launching a worker, run `~/dotfiles/agents/usage.sh`: it prints both pools' usage and a verdict.

- Route by fit first; when a task fits both pools, follow the verdict.
- `claude: hold` means no new Claude subagent until the reset time shown. `<pool>: last resort` means that pool only for what the other cannot do; tell me when you see it.
- `unknown` means no usable reading: alternate as before and say so in the report.

## Launching a Codex worker

- One brief file per worker, launched in the background and outside the Bash sandbox:
  `codex exec -m <latest Astra slug> -c model_reasoning_effort='"high"' -C <dir> --approve-for-me -o <report file> - < brief.md > <log file> 2>&1`
- `brief.md` starts with the line `Role: worker`. A Codex session started from the console cannot tell that an agent launched it, so the marker is its only signal.
- Always pass the model and the effort: without them the run takes my interactive default from `~/.codex/config.toml`. The inner quotes around the effort matter.
- Model IDs and each model's effort levels are in `~/.codex/models_cache.json`.
- A reviewer runs with `-s read-only` in place of `--approve-for-me`; its report is the `-o` file.
- The worker leaves its change uncommitted. The log file is the live view of the run.
- A browser a worker starts for tests is the headless shell, never the full "Google Chrome for Testing" app: that one takes keyboard focus on my Mac.
- Never hand Codex login credentials or session files.
