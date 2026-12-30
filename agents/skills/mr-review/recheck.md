# After a round is published

The user does not look at this session again unless you call them. They may come back to the MR by hand much later, in this session or a new one.

## Coming back to an earlier review

This is for a session that did not run the earlier rounds. Read the summary notes and the discussions: the commit each round checked, the findings and their state, what each round says it skipped. Then:

- **The MR is approved, merged or closed:** tell the user. For a closed one, step 1 of `SKILL.md` says where to look next.
- **The head is the commit the last round checked:** there is nothing to check. Tell the user and start watching.
- **The head has changed:** the user's request stands in for the author's reply. Run the next round.

## Watching for the author

The next round starts when both are true:

- the MR head differs from the commit you checked;
- the author has replied after your last post in the one place where a reply counts: the Slack thread when there is one; the Linear issue when there is an issue and no thread; the MR's discussions only when there is neither.

Both, because a push without a reply means the author is still working, and a reply without a push leaves nothing to check.

Answers in the MR's discussions do not start a round while a thread or an issue exists. They are usually the author's agent closing threads one by one ("Fixed in abc123"), more pushes can follow, and the author's own "look again" comes in the thread. You read those answers when the round starts.

### The watcher

Hand the wait to a watcher: one background subagent on the cheapest current model your harness offers (Haiku in Claude Code, Luna in Codex, or whatever has replaced them by now). It is the one worker in this skill that does not use your usual worker model, because it judges nothing: it waits and reports facts. Two reasons for a subagent instead of a bare shell loop: you stay asleep for the whole wait, and the user's interface shows a working subagent, which is how they see that the session is still watching.

Its brief says:

- **What to watch:** the MR, and the one place where a reply counts. Read-only: it posts nothing and changes nothing.
- **How to wait:** in slices. One foreground shell command polls the MR every few minutes and returns just before the foreground time limit (ten minutes in Claude Code), or sooner when the head SHA changes or the MR is merged or closed. Then the next slice. A foreground command, because a subagent that only starts a background job is finished and gone. `glab` runs outside the sandbox.
- **The reply place:** every 15 minutes, between slices, it asks for messages newer than your last post there. Only the new ones, so that its context stays small.
- **When to come back:** when the MR's author has written something new in the reply place, or when the MR is merged or closed. A new head alone is no reason to come back, and neither are answers in the MR's discussions while a thread or an issue exists.
- **What to bring:** facts only. The head SHA now, the author's new messages word for word, the MR's state.
- **How long:** about a day. Then it comes back with what it saw, even if that is nothing.

### When it comes back

- **The author disputes a finding or asks a question instead of fixing:** that is a conversation between two people. Call the user and do not start a round.
- **New head and a reply:** start the round.
- **A reply but no new head:** nothing to check yet. Start the watcher again.
- **Its day is over, nothing changed:** start it again, silently.
- **Its day is over, a new head but no reply:** tell the user and stop watching.
- **Merged or closed:** stop.

Stop the watcher as well when the user takes the review over.

**Waiting is silent.** The user has many of these sessions open and reads every line you write; a stream of "nothing new yet" is noise that buries the one message that matters. Say once that you are watching and what for. After that, restarting the watcher or finding nothing to act on ends with no message at all. Write to the user only when a round starts, when a round is published, or when you need them.

### Without subagents

If your harness has no background subagents, wait with a background shell loop that polls the MR every few minutes and exits on a new head, a merge or a close. When it wakes you, read the reply place yourself; with a new head and no reply yet, look again every 15 minutes, silently. If nothing can wake you at all, tell the user that nothing is watching and that "check again" with the link resumes the review.

## Before a round

Run the usage check from step 3 of `SKILL.md`.

A round is a published summary note. Count them in the MR, not from memory. If two are already there, read "The third round and after" first.

When round 2 or round 3 starts, tell the author, as at the start of round 1: a short line in Russian in the Slack thread and the Linear issue, whichever exist, written as the user. Keep the meaning and adapt the wording:

> <Имя>, взял на перепроверку. Пожалуйста, не пушь в ветку, пока она идёт: с новыми коммитами её придётся запускать заново.

## How much to check

The user's words for this are "check again". How much that means is your decision: a two-line fix and a rewrite are different jobs.

Start with an inventory of what changed since the last commit that was checked:

- every commit;
- for a rebase, or a merge of the target branch, how the result differs from what was checked. `git range-diff` shows it for a rebase; it skips merge commits, so read a merge's conflict resolution directly;
- anything an earlier round's summary lists as skipped. It stays in the inventory until someone has looked at it.

Then decide the state of each earlier finding on the new head. Read the author's replies in its discussion first, and re-run its reproduction where it has one. A change the author made because an earlier round asked for it is judged like any other code. If the request itself was wrong, say so in plain words instead of presenting its result as the author's mistake.

The inventory matters because of the approve. An approve covers the whole MR at its new head. A narrow check that never opened one of the new commits, or never compared a rebase's conflict resolution with the code that was reviewed, would approve code nobody saw. So an item you did not look at blocks the approve until you have.

## The third round and after

Two published rounds that did not get the MR clean mean something is off, and the user wants to decide what. Their two usual suspects: the branch cannot be fixed by patching, or the reviewer is squeezing the author for things that do not need to hold the merge.

From round 3 on:

- **The round is clean:** publish and approve as usual.
- **Findings remain:** publish the round like any other. After that, write nothing more to the author: no start notes, no replies, no further rounds. Tell the user here in the session's chat, with no other notification. Give them the remaining findings, each with its history: open since round N, new in code changed this round, or missed earlier. Say which of the two cases it looks like, or that it is neither. Do not watch for the author and do not start another round until the user says so.

## Publishing a later round

Follow [publish.md](publish.md), with these differences:

- **Finding fixed:** reply briefly in its discussion and resolve it.
- **Finding not fixed:** reply in the same discussion with what you observe now, and reopen the discussion if someone resolved it. Do not open a second discussion for it.
- **New finding:** a new discussion. If it sits in code that has not changed since an earlier round, mark it "missed in round N", so that the user can later see whether the reviewer kept moving the goalposts.
- **Summary note:** the same format, plus the state of every earlier finding and what this round covered and skipped: which commits were read, what was re-run, what was not.
- **Nothing left to change:** approve, then the summary note and the short Slack and Linear summary.

Every later round is published without the user.
