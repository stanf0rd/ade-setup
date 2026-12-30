# Publishing a round

Everything here is posted from the user's own accounts. Write in the first person as the user.

If you have no tool to post to one of the places below, tell the user. Do not skip it silently.

## Before posting

Read the MR right now, in every round: its state, its head SHA, and what is already posted from the user's account for this head. Reviews take a while, and the user may take hours to read round 1.

A session can die halfway through publishing. If part of this round is already in the MR, post only what is missing.

Then compare the head with the commit you checked:

- **Same head:** post.
- **Head moved, code is the same:** the MR's whole diff against its target branch has the same `git patch-id` at both heads, as after a clean rebase. Post against the new head.
- **Head moved, code changed:** the author pushed while the review was running, so the findings may no longer hold. Do not publish them. Post the note below, then check again on the new head as [recheck.md](recheck.md) describes under "How much to check"; the findings you already have are its input. Nothing was published, so this does not count as a round. The usage check applies before the second run.
  In round 1 the user agreed to the findings they saw. If the second run ends with different findings or a different verdict, show it to the user again before posting.
- **Code changes again during that second run:** stop. Wait for the author to say, where the note was posted, that the branch is ready, and tell the user. An author who keeps pushing would otherwise keep the review running forever.
- **MR merged or closed:** as in step 1 of `SKILL.md`.

### The note about new commits

It goes to the Slack thread and to the Linear issue, whichever exist, in Russian. With neither, post it as an MR comment in English. Keep the meaning and adapt the wording:

> <Имя>, ревью по коммиту `abc1234` было готово, но за это время в ветку прилетели новые коммиты, поэтому результаты устарели и проверку приходится запускать заново. Пожалуйста, зови на ревью, когда все правки уже в ветке: каждый перезапуск тратит токены и выбрасывает сделанную работу.

## GitLab: the full review, in English

The author's coding agent usually reads this, and it acts only on what it is asked to do in so many words.

- **Every finding is its own discussion,** so that it can be answered, resolved and checked again separately. Anchor it on a line of the MR diff when it belongs to one (the position needs `base_sha`, `start_sha` and `head_sha` from the MR's latest version); otherwise open it on the MR.
- **Each discussion says** how severe the finding is and how sure you are, what it rests on, and what would close it. For a bug, what it rests on is numbered reproduction steps with concrete data and what was observed. For other findings it is whatever shows the problem: numbers, a comparison, links to the code at the head SHA. What would close it is the fix, the test to add or the question to answer.
- **Upload the proof you have:** screenshots and a patch with the reproducing tests go to the project (`glab api projects/<id>/uploads -X POST --form "file=@<path>"`) and are linked from the findings. A later round, perhaps in another session, starts from them.
- **Then one summary note:**
  - a heading with the verdict, `## Request changes · N findings` or `## Approve`;
  - the line "Reviewed `<base sha>` → `<head sha>`", in exactly these words: a later session finds the review and counts the rounds by it;
  - a table: Priority / Finding (a link to its discussion) / Observed on this revision;
  - a paragraph on how it was checked and what was not;
  - the results of the review's parts (evidence, proportionality, merge readiness);
  - the last line `EVIDENCE-REVIEW: <verdict>`, as the evidence review requires.

In a sandboxed shell `glab` often cannot reach its token or the host; run it outside the sandbox.

## Approve

When the round's verdict asks for no changes, approve the MR before posting the summary, and pin the approval to the head you checked (`POST projects/<id>/merge_requests/<iid>/approve` with `sha=<head>`).

If the author pushed in between, the approve fails instead of covering code nobody saw, and nothing yet says "approved" anywhere. Go back to "Before posting".

In round 1 the user's "publish" covers the approve. In later rounds, approve only with a complete inventory ([recheck.md](recheck.md)).

## Slack and Linear: a short summary in Russian

People read these, not agents. Plain sentences, no bullets, no headings.

- **Slack thread, if there is one:** a reply in the thread. "<Имя>, ревью готово." (or "перепроверил", or that it is approved), two or three sentences on what must be fixed before the merge, and one link to the summary note in GitLab for the full review.
- **After an approve:** also put two reactions on the thread's first message, the one that asked for the review: `approved` and `white_check_mark`. People scanning the channel see by them that the MR is done. If the workspace has no such emoji, add the one that exists and tell the user.
- **Linear issue, if there is one:** the same text as a comment, with the link to the summary note, and a link to the Slack thread when there is one.
- **Neither:** GitLab alone is the review.

## Order

With findings: discussions, summary note, Slack, Linear. Clean: approve, summary note, Slack with its two reactions, Linear. Each post links to something posted before it.
