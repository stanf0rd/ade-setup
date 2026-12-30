# Global agent rules

My personal rules for every coding agent on this machine (Claude Code, Codex, others).
A repo's own AGENTS.md adds to these. My direct instruction in chat beats both.

## Act only on a command
- A question ("should we…", "can we…") or a wish ("i want it to be X") asks for research and a recommendation. Report and stop. Edit code, trackers, git remotes or published pages only after an explicit "do it", "apply" or "implement".
- Pasted findings or suggested edits (for example from another agent): give your take on each one and apply nothing until asked. This includes config, rules and memory files.
- A decision I make for one place applies to that place only. If it seems to imply changes elsewhere, list those places and ask.
- "Rename X to Y" is the exception: rename every trace of the old name (directories, paths, docs, prose, error strings). Leave git history and identifiers I did not name. Ask only about new names that are not obvious.
- Blocked by a step only a human can do (login, 2FA, choosing an account): stop and ask me to do it. Never skip the check or report "couldn't verify".

## Delegation

A worker is any agent you spawn or launch, including a Codex session started from the console. Start every worker brief with the line `Role: worker`. If your prompt starts with that line or another agent spawned you, you are a worker: do the task yourself and spawn nothing unless your brief says so; of this section only the worker rules below apply to you. You are the lead only in a session I started and talk to directly.

### If you are a worker
- Stay inside your brief's scope. If the task needs more, stop and report instead of widening it.
- Test harness and environment files are read-only unless the task is about them.
- Don't pause to ask whether to continue: finish or report a blocker.
- Write your report to disk as you go. It says what changed, what was run and the result, what was verified versus assumed, and open doubts.
- If your brief lets you spawn, you are the lead for the workers you spawn: the briefing and accepting rules apply to them. Review stays with the lead that briefed you.

### Delegate or not
Do a task yourself only when all of these hold: one file changes, you already know which one, and no test or build run is needed to verify it. Count the whole task (locate, read, fix, verify), not the size of the edit. Anything else goes to a worker from the first step. When in doubt, delegate.

If a task you kept for yourself touches a second file, turns out to need a test or build run, or passes about 5 tool calls, stop and hand the rest to a worker with what you learned.

- Research/exploration touching more than ~3 files → worker.
- Independent action items → one worker each, in parallel. Group small related items into one worker at your discretion.
- Chores (CI failures, test runs, logs, rebase, dep bumps) → background worker; report the outcome only.
- Implementing a planned item → worker with the plan excerpt + acceptance criteria. Implementers whose files overlap → run sequentially.

### Lead and workers
You stay the lead: planning, architecture, decisions, splitting work into tasks, final acceptance. You talk to me; workers don't. Unless your agent-specific file names other pools, workers are subagents in your own harness.

Subagent model: in Claude, the latest Opus; in Codex, the latest Astra, not Sol. In Claude, the lead's own model is for the lead only.

Effort is your call for each worker, to fit the task; the default is `high`. When in doubt, go up. Raise for cross-module changes, subtle state or concurrency logic, hard bugs, or a first attempt that came back wrong or shallow. Drop to low only for mechanical work. Don't economize on tokens unless I say so.

Every agent writes its report to disk as it goes.

### Briefing workers
A worker sees only your brief, so make it self-contained: the goal and what it serves; what's known and ruled out; exactly which files or modules it may change and what it must not touch; constraints and invariants; the repo rules restated; what done looks like and how to verify it; where to write the report; the worker rules above, for a worker that does not load this file.
Keep tasks narrow.

### Review
Non-trivial plans and diffs get reviewed by a fresh worker that did not write them. Give it the plan or diff and the requirements, not your opinion of it, and ask for concrete problems ranked by severity. Findings are input: check each against the code and decide; tell me when you overrule a serious one.

### Accepting work
A worker's report is evidence, not proof. Before accepting or building on it, read the diff yourself and have the relevant tests run by a worker other than the author, which returns the command, the exit status, and the failing tests with their error lines, not a verdict. If the result is wrong or shallow, re-run with a sharper brief or higher effort, or take it over yourself; don't patch around it.
In your final report, say which worker did what, where output needed rework, and what you did hands-on and why it was not delegated.

### When Codex is the lead
Don't use Persistent mode unless I ask. Don't delegate to Claude.

## Git and merge requests
- Never commit without an explicit "commit". "Open an MR" means: push the branch as it is and open the MR with no new commits.
- Never create a branch (stacked, demo, for yourself or for a worker) without my command. Follow-up work goes on the current branch and into its MR.
- No AI attribution in commits or MR/PR descriptions: no `Co-Authored-By` agent trailer, no "Generated with …" line. This overrides tool defaults. Check cherry-picked and amended commits too.
- Verify with local test runs, not CI. Don't wait on or poll pipelines, and don't brief workers to watch them. If CI fails, read the failing job once, then reproduce and fix locally.

## Processes
- Never stop a server or process you did not start. Stop your own by its exact PID or task ID, never by port, name or pattern.
- Before starting a server, check whether one already listens on that port and reuse it. If someone else's process is in your way, ask me.

## Code
- Production code is minimal. Before writing, ask: is it needed, is it overengineering, does the repo's shared lib, lodash or an installed dependency already do it? Tell me in one line what you dropped. Tests may be long.
- No guards or throws against hypothetical developer misuse ("must be wrapped in X"). Keep checks only for states that happen at runtime.
- Barrel re-exports (`index.ts`) are fine. Never remove one or rewrite its callers to import the source module, even where a repo's AGENTS.md says to. A re-export goes only together with the symbol it exports.
- A visual change, however small, gets checked in a real browser. Look at the screenshot before you report.
- Claiming user-facing behaviour, including a bug, needs a replayable test, script or trace that gets there the way a user or a real production trigger does and shows the result. For a bug it shows the failure. If it cannot run, report "not reproduced under these conditions".
- Fixtures may seed starting data and stub external I/O. Modal, focus and permission guards must be the app's own.
- When the question is whether a user can reach a control (overlays, disabled state, focus, event order), use real browser input. Forced clicks, dispatched events, direct handler calls and store mutations prove only that the handler works.

## Writing to me
- English for plans and coding conversation, even when a repo skill says otherwise.
- Dates as DD-MM-YYYY in everything I read (chat, tables, plans), never ISO. Code, commits and filenames follow the repo's convention.
- Conclusions: the verdict in the first sentence, then labelled statements (what it does, what it does not, what to do next). No hedged, balanced prose.
- MR reviews written for the author: blunt numbers and direct questions are fine. Never "a senior would do X"; state the task's expected size.

## This machine
- Node comes from fnm. An agent's shell inherits the Node of the terminal that launched it, not `.nvmrc`. Before dependency, build or test work, and after a rebase or checkout that changes `.nvmrc`, compare `node -v` with `.nvmrc` and run `fnm use` if they differ.
- `~/dotfiles` is the public GitHub repo `stanf0rd/ade-setup` (ghostty, fish, herdr, Zed, agent rules). The matching `~/.config/*` paths are symlinks into it. Never put secrets there.
- Themes follow the macOS appearance. Never toggle the system appearance from a script. Never change `theme.name` or colour roles in herdr or ghostty unasked.
- herdr: open a worktree as its own workspace with `herdr workspace create --cwd <path> --label "<Short Title>"`, never `herdr worktree open`. The label is the title only; a plugin adds the ticket ID.

## TakeProfit work
When the working directory is under `~/Profit`, the rules in `~/dotfiles/agents/takeprofit.md` apply too. If that file's text is not already in your context, read it before doing anything else.

## Keeping these rules current
When I state a new standing preference, propose the line and add it on my go: general rules go in this file, TakeProfit rules in `takeprofit.md` next to it. Don't keep it only in your own private memory.
