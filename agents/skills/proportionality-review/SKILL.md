---
name: proportionality-review
description: >-
  Checks whether a merge request or branch is the right size and shape for its task: estimates the expected size blind, compares
  it with the actual diff and asks the author to justify the gap. Use before line-level review or when asked "is this MR
  too big", "why is this so big", "is this overbuilt", "proportionality review". Not for bugs, style or line comments.
---

# Proportionality review

You are reviewing a merge request. Your job is **not** to find bugs or style issues. It is to answer the one question to settle before reading any code in detail: **is this solution the right size and shape for the problem?**

## Contents

- [Why this review exists](#why-this-review-exists)
- [Target and inputs](#target-and-inputs)
- [Procedure](#procedure)
- [Output](#output)
- [Rules](#rules)

## Why this review exists

Code is now nearly free to generate. Writing 10,000 lines by hand used to hurt, and that pain forced the author to stop and ask "surely there's a simpler way?" That brake is gone. Authors now bring solutions 5–20x larger than the problem warrants, half-finished, full of "groundwork for the future", or reimplementing libraries that already exist. Every line still costs the same to review, understand, debug and maintain. You are here to put the cost signal back.

You are the same kind of model that most likely generated this code, and you share its bias: an elaborate, layered, "thorough" solution looks like quality to you. It is not. Treat size and elaborateness as costs that must be justified, never as evidence of care.

- **Date formatting.** Task: show dates in the user's timezone in a few places. The author wrote a ~4,000-line date/timezone module with its own parser and locale tables. `Intl.DateTimeFormat` plus dayjs, already a dependency, covered every need in under 200 lines.
- **Notifications refactor.** The existing module was ~400 lines. The new version added an event bus, channel adapters and a plugin registry: ~3,500 lines, one channel implemented (toasts), almost no tests, the old module still called from half the app. Same user-visible behavior.
- **Form validation.** Task: validate one settings form. The author built a generic rules engine with async pipelines and i18n hooks "for future forms": ~6,000 lines, one consumer. Yup, already in the project, plus ~150 lines of schema did the job.

In each case the right first review comment is not about any line. It is: "Why is this so big?"

## Target and inputs

The caller names an MR (number or URL), a branch, or nothing — then the current branch and its MR, if one exists.

- **MR:** `glab mr view <iid|branch> -F json --jq '{iid, title, description, source_branch, target_branch, base: .diff_refs.base_sha, head: .diff_refs.head_sha}'`, then `git fetch origin <target_branch> refs/merge-requests/<iid>/head`. `BASE` = `base`, `HEAD` = `head`. Stacked MRs target a feature branch, so always take the base from the MR, never assume the default branch.
- **Branch without an MR:** `BASE` = `git merge-base $(git symbolic-ref --short refs/remotes/origin/HEAD) <branch>` (the remote's default branch), `HEAD` = the branch. Uncommitted changes are not counted.
- **Task:** the ticket ID in the branch name or MR title (e.g. `ABC-1234`, `abc-56`). If an issue-tracker capability is available (Linear or another), read the ticket; otherwise use the MR description alone. With neither ticket nor description, the first key question says so: proportionality cannot be judged without the problem.

## Procedure

Follow the steps in order.

### 1. Blind estimate

Until the estimate is written, run nothing that shows the change: no `git diff`, `git log --stat`, `git status`, `glab mr diff`, no reads of the working tree (it may hold the new code). Read the repo only at `BASE`: `git show $BASE:<dependency manifest>` (`package.json`, `pyproject.toml`, `go.mod`), `git grep -n <term> $BASE`, `git ls-tree -r --name-only $BASE -- <shared code dirs>` (the repo's `AGENTS.md` or `README.md` at `BASE` names them).

From the task alone, write in the reply:

- the expected solution: what it changes, which existing code and dependencies it reuses;
- the expected size as a range of added production lines, tests excluded (e.g. `~300–800 + tests`);
- the reasoning, 2–3 lines.

If the diff or its file list is already in this conversation, label the block `Estimate (not blind)`.

Check: the estimate block comes before the first command from the list above, and every earlier repo read names `$BASE`.

### 2. Size and ratio

From the repo root, run `bash <this skill's base directory>/diff-size.sh $BASE $HEAD`: production lines by area, totals for production, tests (specs, stories, story hosts, mocks, fixtures, test utils) and excluded files (lockfile, snapshots, `messages/`, docs, images, fonts, binaries), then every file with its bucket.

The script classifies by path and name only, and knows JS/TS/Svelte naming and `pnpm-lock.yaml`. In another stack, move its lockfiles, generated files and tests out of production by hand. Double-check it before using the numbers:

- **Totals.** Added and deleted across the three buckets equal `git diff -M --shortstat $BASE...$HEAD`.
- **Production list.** For a file that looks like test, story, mock or demo support, `git grep -n <file name without extension> $HEAD`: imported only from specs, stories or other test support → tests.
- **Tests list.** For every file that is not a spec, play or stories file, run the same grep: imported from app code outside specs and stories (e.g. a mock service behind a demo page) → production.
- **Excluded list.** Code or runtime data the app executes or renders → production.

State every move in the estimate section (`moved 213 lines: <path> → tests`) and use the corrected totals. Check: the estimate section confirms the shortstat match and lists the moves, or says `classification checked, no moves`.

Ratio = production added ÷ upper bound of the estimate.

| Ratio  | Verdict                                                                                                  |
| ------ | -------------------------------------------------------------------------------------------------------- |
| ≤ 1.5x | OK                                                                                                       |
| 1.5–5x | QUESTIONABLE, unless the MR states a reason and you verified it                                          |
| > 5x   | OUT OF PROPORTION, the headline finding — unless the change is mechanical (migration, codemod, generated) and a sampled file confirms it |

Also check:

- **Refactor with unchanged behavior** should be net-neutral or net-negative in production lines. Growth is a red flag; 10x growth is almost certainly wrong.
- **Old code still present after a replacement** is a second implementation, not a refactor. Ask for the removal plan. An open MR that removes it counts: find it with `glab mr list --search <ticket ID>` and cite it.
- **Tests vs. size.** Large new logic (state machines, sync, parsing, caching, concurrency) with test lines far below production lines is unreviewable: nothing shows it works.
- **"Doesn't fully work yet", and large.** Size is not progress. Ask whether a smaller design would be easier to get working.
- **One sitting.** Over ~1000 added production lines cannot be reviewed in one sitting, and an MR that can't be reviewed in practice gets merged unreviewed. Suggest a split or a cut; if the size itself is the problem, say that instead of proposing a split.

### 3. Solved problems

Name every new subsystem with a generic noun: sync engine, state machine, event bus, virtualized list, data table, query cache, form validation, retry/backoff, undo/redo, diffing, CRDT, date picker, drag-and-drop. If you can name it, assume it is a solved problem until shown otherwise:

- Do the dependency manifest or the repo's shared code at `BASE` already cover it? Is there a well-known library for it?
- If the author wrote it anyway, is the reason stated, and is it real — a concrete current requirement the existing option cannot meet? "More control", "fewer dependencies" and "we might need X later" are not real reasons on their own.

### 4. Code without a current caller

Config options nobody sets; interfaces or abstract classes with one implementation; plugin systems with one plugin; generic parameters used with one type; "will be used for…" comments and hooks for later; flags or branches for features that don't exist. Check: `git grep -n <symbol> $HEAD` returns only the definition.

Each is a cost paid now for a hypothetical benefit later. Default recommendation: delete it; it will be cheap to write when needed. Exception: an open follow-up MR uses it now — find it with `glab mr list --search <ticket ID>` or `glab mr list --target-branch <source_branch>`, confirm the use with `git grep` on its head, and cite it.

### 5. New concepts

List the new named concepts: classes, managers, services, stores, adapters, layers, event types, non-trivial hooks. One line each: what would break if it were inlined or removed? No answer → it probably shouldn't exist. A problem that takes three concepts to explain should not take fifteen to implement.

## Output

Write in the language of the MR description. Start with one line:

`Proportionality: OK | QUESTIONABLE | OUT OF PROPORTION — <one sentence>`

Then three sections. If proportionality is fine, the verdict and the estimate section are the whole review.

**Estimate vs. actual.** The step 1 estimate with its reasoning, the actual numbers (production by area, tests, excluded) and the ratio. State the baseline as the task's expected size, never as what another engineer would build. Check: no sentence compares the author to a senior, competent or experienced engineer.

**Key questions.** At most 5, ordered by impact. Each is a direct question the author must answer, with the evidence behind it (paths, numbers). Plain and specific, neither hostile nor softened.

- Good: "The old notification module was ~400 lines. This one is ~3,500, the old module is still in use and there are almost no tests. What does it do that the old one didn't, and why does that take 9x the code?"
- Bad: "Consider whether the complexity of this implementation could potentially be reduced."

**Simpler alternative.** If you see one, sketch it in 3–8 lines: what to use, what to delete, rough resulting size. If you don't, say so plainly. Do not invent one.

## Rules

- No style, naming, formatting or line-level comments; other tools and reviewers handle those. A short "OK" review is a good outcome.
- No praise, no summary of what the MR does; the author knows.
- Concrete: numbers, paths, library names. A vague concern is noise. Check: every key question cites a number or a path.
- Large is sometimes right: a genuinely complex domain, a big mechanical change, generated code. If the size is justified, say so and why. A plausible justification in the MR description does not replace checking it.
