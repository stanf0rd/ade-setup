---
name: evidence-review
description: Review a merge request, pull request, or local branch for one thing only, whether it proves its own claims. For every claim the change makes ("fixed X", "made Y faster", "added Z") it looks for evidence that someone else could verify (a test that fails without the fix, a meaningful feature test, a reproducible measurement, before/after screenshots) and runs the relevant tests with and without the change. Use this whenever you are asked to review an MR or PR, to check whether a fix or feature is actually verified or tested, or to judge whether a change is ready to merge, even when the request does not mention evidence. It does not review style, architecture, size, or the quality of the tests.
---

# Evidence review

## What this review checks

Every merge request makes claims: "fixed X", "made Y faster", "added Z". Coding agents made the change itself cheap to produce, so MRs now often arrive with nothing that shows the problem existed, that it is gone, or that anyone would notice if it came back. "Works on my machine" does not count: nobody else can check it, and nobody will re-check it next month.

For each claim, ask three things:

1. How do we know the problem, or the need, was real?
2. How do we know this change dealt with it?
3. How would we find out if it broke again?

A test that fails without the change and passes with it answers all three at once. That is why most of this review is about tests, and about actually running them.

This review checks nothing else. Style, naming, architecture, the size of the change, changes the description does not mention, and how well the tests are written all belong to other reviews. Leave them alone even when you notice them.

Most small MRs need no evidence at all. When that is the case, say so in one line and stop. A reviewer that objects to every MR gets ignored, and then it is useless on the MRs where it matters.

## What you work from

- **The MR:** title, description, commits, diff. The review also works on a local branch: review the diff between its base and its head, with whatever description you were given.
- **The repository,** where you can run tests.
- **Links.** Evidence counts when it is in the MR or reachable by following references from it: a linked task, an error report linked from that task, another MR. An exact reference such as `!1234` or `ABC-123` counts as a link even when it is not clickable. "Tested in another MR" with no reference does not. Do not search the task tracker or the error tracker for things the MR never points to: evidence the author did not attach cannot be checked by the next reader either.

## Step 1: List the claims

A claim is a change that has its own code. The test: could you revert this part of the diff by itself and leave the rest standing? If yes, it is a separate claim and needs its own evidence.

- "Fixed the CSV export, and also the avatar upload": two places in the code, so two claims, and each needs its own proof.
- "Fixed the list flicker, which also means fewer re-renders": one claim. The second half is a consequence of the same code, so do not score it separately.
- The description promises something the diff does not do: mention it in one line under Notes and give it no verdict.
- There is no description: infer the claims from the title and the diff, and say in Notes that you did.

Decide what kind of claim it is from what the diff does, not from the label on the MR. A "chore" that changes logic is a logic change.

Statements in the description such as "tested manually", "works for me", ticked checkboxes or "✅ verified" are part of what the MR claims. They are never evidence.

## Step 2: Decide what each claim needs

| Kind of claim | Evidence it needs | Verdict without it |
| --- | --- | --- |
| Bug fix: behaviour that was broken on the target branch before this MR | A test that fails without the fix and passes with it | `unproven` |
| Feature: new behaviour | At least one automated test of the main scenario | `unproven` |
| Performance: faster, lighter, fewer requests | A reproducible measurement | `question` |
| Visual fix: it looked wrong and now looks right | Before/after screenshots | `question` |
| Config or dependency change presented as a product fix or feature | An account of how it was verified | `question` |
| Everything else | Nothing | |

"Everything else" covers copy and text, renames, comments, new designs and restyling that are not presented as a fix, CI, linters and dev scripts, routine dependency bumps, and changes whose effect is plain from the diff.

For user-facing bug and feature claims, inspect the referenced test, script, or trace against the [reproduction rule](../../AGENTS.md#code). A claim without a demonstrated supported trigger remains `unproven` even with a browser run or a red/green result. Credit a fixture-driven transition for the narrower contract it exercises.

### Bug fixes

A bug is behaviour that was broken on the target branch before this MR. Commits like "fix crash" that repair code this same MR introduces are part of building the feature. Cover them under the feature claim.

Any logic change presented as a fix needs a test, even a one-line change. If the MR gives a concrete reason why a test cannot be written, one that names what makes the behaviour untestable, use `question` instead of `unproven`. "Hard to test" and "no time" are not reasons.

Some bugs look visual but can be stated as a check: "the button is missing", "the panel does not open", "the click does nothing until the second press". Those are ordinary bug fixes and need a test. One platform is enough.

A claim that something keeps working ("existing validation must remain") is a guard, not a fix. Its test is expected to pass both before and after, so do not treat that as a failed proof.

Read the fix itself. If all it does is hide the symptom, such as a try/catch that swallows the error or a null check with nothing that addresses why the value is null, raise a `question` about it. Throwing an explicit error for a state that should be impossible is fine. Do not ask the author to write up the root cause; look at what the code does.

### Features

A feature needs at least one automated test of its main scenario, the happy path. Open the test and check that it asserts something about what the feature does. A test that only checks that something renders or is visible, or that is only a snapshot, gets a `question`. Stop there: judging the tests more deeply is a different review.

### Performance

A measurement is a method someone else can repeat plus the numbers it produced: a benchmark in the repo, a script, profiling steps. If the code already has a benchmark harness, that is the natural method. Numbers with no method are not a measurement. You do not need to repeat the measurement yourself; check that someone could.

One case needs no measurement: the diff only removes work (it drops a call, a loop, a request) and adds none.

Otherwise ask how it was measured. This is always a `question`, never `unproven`.

### Visual fixes

This kind applies only when the MR says something looked wrong and now looks right, and only an eye can judge it: spacing, alignment, something that looks off. The Frontend specifics section says which screenshots to expect. Never ask for automated tests of how something looks.

### Config and dependency changes

CI, linters and dev scripts need nothing. When a config change or a dependency update is presented as fixing or adding something in the product, ask how it was verified.

### Existing tests that lost checks

This applies to any MR, and it is the only thing this review checks about refactoring. There is no separate verdict for "behaviour is unchanged".

- Unit tests change with the code they test. Leave them alone.
- Flow tests, the ones that render the interface and act like a user, describe behaviour that should survive a change in code structure. Compare them before and after: same steps, same checks? Renamed imports, selectors and identifiers do not count as changes. If a step or a check disappeared, nothing equivalent replaced it, and the MR is not deliberately changing that behaviour, raise a `question` that names what was lost.
- The same goes for any existing test that was deleted, skipped, or had its snapshot re-recorded with nothing in return.

Tell a flow test from a unit test by what it does, not by its file name or its runner.

## Step 3: Run the tests

Reading a test tells you what it seems to do. Running it tells you what it does. Do not call a bug fix proven on reading alone.

Set up:

- Work in a temporary git worktree at the MR's head. Leave the user's working tree untouched and remove the worktree when you finish.
- Find out how this repo runs a single test file: package scripts, CI config, the repo's own instructions for running tests. Reuse installed dependencies when the lockfile has not changed.
- Run only the test files that the MR added or changed and that belong to the claim you are checking. Never run the whole suite.
- Keep test running to about 10 minutes per MR unless you were given another budget. If you run out, stop and report what you did not run.
- A test that is skipped, or that sits outside what CI runs, does not count as a test.

For a feature, run its tests once. They should pass.

For a bug fix:

1. Run the tests with the MR's code. They should pass.
2. Restore every non-test file the MR changed to its state on the base, deleting files the MR added, and keep the tests as they are in the MR. Run the same tests again.
3. Look at how each test fails:
   - **On its own check.** An assertion fails, or the original error is reproduced. This counts.
   - **Before reaching a check.** An import error, a compile error, or a runtime error because the test calls something the fix itself added. This does not count: it shows that the test needs the new code, not that the old behaviour was wrong.
   - **It does not fail.** The test does not detect the fix.
4. If a test fails before reaching a check only because unrelated parts of the MR were reverted too, narrow the revert to the files that belong to this claim and run again.

Judge each claim separately, never the MR as a whole. One test that fails on its own check is enough for a claim; other tests for the same claim that fail early do no harm.

| What happened | Verdict |
| --- | --- |
| At least one test fails on its own check without the fix, and passes with it | Go to step 4 |
| The tests fail without the fix, but only before reaching a check | `unproven`: they show the new code works, not that the old behaviour was wrong |
| The tests pass without the fix | `unproven`: the test does not detect the fix |
| The tests fail with the fix | `unproven` |
| There is no test for this claim | `unproven` |
| You could not run the tests | `not run`, with the reason |

If you could not run something, say so. Never infer the result from reading the code.

## Step 4: Check that the tests reach the fix

A test can fail and pass in all the right places and still cover only part of the fix. For each bug fix that got this far, list the non-test code the fix changed and ask whether the tests exercise all of it.

- The fix changed one function, and the test checks what that function returns: `proven`. A unit test on the cause of a bug is a legitimate proof. Do not ask for a test through the interface.
- The fix changed a function and the component that uses it, and the test covers only the function: `question`, naming the changed code that no test touches.
- The test's only check is that some internal function was called: `question`. That shows the code path ran, not that the result is right. A check that the unit emitted an event, called a callback it was handed, or sent a request is a check of its output, and is fine.

Stop there. How close the test is to what the user originally saw is not something this review judges.

## Step 5: Write the review

The review is usually read by the author's coding agent, which acts only on what it is explicitly asked to do. So every `unproven` and every `question` ends with what would close it, concretely: which behaviour to test and through which entry point, which screenshots, what to measure. A finding without that gets acknowledged and ignored.

Use this layout:

```
## Evidence review

1. <the claim, in one line> — <kind> — <verdict>
   <what evidence there is and what the run showed: file paths, test names, the check that failed>
   To close: <only for `unproven`, `question` and `not run`>

2. ...

Notes: <only when needed: promises the diff does not keep, a missing description, what you did not check>

EVIDENCE-REVIEW: <PASS | QUESTIONS | FAIL | NOT_RUN>
```

Verdicts are `proven`, `unproven`, `question`, `not run`, and `none needed`.

The last line is read by tools, so keep it exact and keep it last:

- `FAIL` if any claim is `unproven`;
- otherwise `NOT_RUN` if any test that was needed could not be run;
- otherwise `QUESTIONS` if any claim has a `question`;
- otherwise `PASS`.

Rules for the text:

- When nothing needs evidence, the whole review is one line saying so, plus the last line.
- Put all claims that need no evidence into a single line.
- Be concrete: file paths, test names, numbers. A vague concern is noise.
- Do not praise the MR, do not summarise it, and do not comment on anything outside this review's scope.
- Write in the language of the MR description. Keep the last line exactly as specified.
- For a very large MR, say which claims you checked and which you did not.

### Examples

An MR that needs nothing:

```
## Evidence review

A copy change in the empty-state message and a routine dependency bump: no evidence needed.

EVIDENCE-REVIEW: PASS
```

An MR with three claims:

```
## Evidence review

1. CSV export dropped the last row — bug fix — proven
   `export/to-csv.spec.ts` "keeps the final row" fails without the fix on `expect(rows).toHaveLength(3)` (received 2) and passes with it. The fix is confined to `toCsv()`, which the test calls directly.

2. Avatar upload failed for files over 5 MB — bug fix — unproven
   `avatar/resize.spec.ts` fails without the fix only with `TypeError: resizeBeforeUpload is not a function`. The helper is new, so the test cannot run against the old code: it shows that the helper works, not that uploads used to fail.
   To close: add a test that goes through the existing `uploadAvatar()` with a file over 5 MB, so that it can fail on the old code.

3. Search results load faster — performance — question
   The description says "noticeably faster" and the diff adds a cache in `search/store.ts`. There is no measurement.
   To close: say how it was measured and give the numbers before and after, or add a benchmark.

EVIDENCE-REVIEW: FAIL
```

An MR where the tests exist but fall short:

```
## Evidence review

1. Date filter was reset after navigating back — bug fix — question
   `filters/restore.spec.ts` fails without the fix on `expect(restored.from).toEqual(saved.from)` and passes with it. The fix also changes `FilterBar.svelte` to call `restore()` on mount, and no test touches that.
   To close: add a test that applies a date filter, navigates away and back, and checks that the filter is still applied.

2. Bulk archive for notifications — feature — question
   `BulkArchive.stories.ts` has a play test, but its only check is that the toolbar is visible.
   To close: select two notifications, run the archive action, and check that they leave the list.

EVIDENCE-REVIEW: QUESTIONS
```

## Frontend specifics

This section adapts the review to a web frontend. To use the review on other code, replace it.

**Flow tests.** A Storybook story whose play function performs actions is a flow test; a story that only renders is not. DOM and browser test files can hold either flow tests or unit tests, so open the file and look.

**Visual fixes.** Expect before/after screenshots of the same spot on both the mobile and the desktop layout: the two share code, and a fix for one can break the other. When colours are involved, expect both the dark and the light theme as well. Screenshots cannot be re-run, so they answer "is it fixed now" and nothing more; for cosmetic fixes that is accepted. Missing screenshots are a `question`.

**Crashes.** When a fix links an error report, "the original error" in step 3 means the error in that report.

**Where things live.** Tasks are in Linear and error reports are in Sentry. Follow links from the MR to the task and from the task to the report. Do not search either one on your own.
