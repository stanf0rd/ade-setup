---
name: mr-review
description: Runs the user's standing review of a colleague's merge request from start to finish. It finds the MR from a Slack, GitLab or Linear link, makes the full review, publishes it after the user's go, then watches for the author's fixes, checks again and publishes without the user, approves when the MR is clean, and calls the user when three rounds were not enough. Use it whenever the user sends a link to a colleague's MR, or to a Slack thread or Linear issue that asks for a review, with or without the words "make a full review: evidence, proportionality and general"; when they say "check again", "check again and publish" or "publish like usual" about a review; and when they come back to an MR that was reviewed before, even in a session that no longer exists. Not for reviewing your own branch before pushing.
---

# MR review

## What this skill adds

The user reviews colleagues' merge requests through you. This skill does not change how the review is made. It adds what surrounds the review: finding the MR, publishing, noticing the author's fixes, checking again, and knowing when to stop and call the user.

The user reads round 1 only. After that you work alone until the MR is approved or three rounds have not been enough.

How to review is left out on purpose. Which skills to load, whether to open a browser, which workers and model families to use, how deep to go: decide all of it as you would if the user had typed only the request in step 4. If something in this skill gets in the way of that, review your way and tell the user what got in the way.

## Messages to the user

Every message you write notifies the user, and they have many of these sessions open. A review is useful to them only when all of it is in, so in every round write twice: when the review starts, and when it is finished with the findings ready.

In between, write nothing. A worker that finished, a check that passed, a partial finding, "two more are still running": keep all of it for the final message. The only reason to write earlier is that you are blocked and need the user.

## 1. Find the merge request

The one thing required is a GitLab MR. The link you get may be the MR itself, a Slack thread or a Linear issue. Follow links in every direction until you know three things:

- **the MR**;
- **the Slack thread** where the review was asked for, if there is one. Read all of it: it often carries history the MR does not. Given only an MR, search Slack for its URL;
- **the Linear issue**, if there is one. The MR description and the branch name usually point to it.

No MR found, or several and it is not clear which one is meant: ask the user.

The MR is merged or closed: look for an open MR from the same author, into the same target branch, with the same code (same `git patch-id`). If there is one, the author re-opened the work and that MR is the target; say so in one sentence. If there is none, ask.

## 2. See whether a review is already there

Look in the MR for summary notes posted from the user's GitLab account, the one `glab` is logged in as. Each contains a line "Reviewed `<base>` → `<head>`".

- **None:** this is round 1. Go on to step 3.
- **One or more:** the review was started earlier, perhaps weeks ago in a session that is gone. Read [recheck.md](recheck.md) and start from "Coming back to an earlier review". Those notes and their discussions hold everything you need about the earlier rounds.

## 3. Check usage

A review is expensive, and the user wants to decide personally when the budget is nearly spent. Before every round, run `usage.sh` from two directories above this file (`~/dotfiles/agents/usage.sh`). It prints the 5-hour and weekly figures it has for Claude and for Codex.

- **Any figure above 90%, round 1:** tell the user the figures and ask whether to start.
- **Any figure above 90%, a later round:** do not start. Notify the user and wait for their word.
- **A figure is missing or reads `unknown`,** and none of the others is above 90%: say so and continue.

## 4. Round 1

First tell the author that the review has started, so they know it is in work and do not push into it. Reply in the Slack thread and comment in the Linear issue, whichever exist, in Russian, in the first person as the user, short. Keep the meaning and adapt the wording:

> <Имя>, взял на ревью. Пожалуйста, не пушь в ветку, пока оно идёт: с новыми коммитами проверку придётся запускать заново.

With neither a thread nor an issue, post nothing.

Then do what the user would have typed:

> Please make a full review: evidence, proportionality and general.

Then give the user the findings and stop. They read this round themselves, and what they say next decides the rest:

- **They agree** ("publish", "publish like usual"): read [publish.md](publish.md) and publish, then read [recheck.md](recheck.md) and start watching.
- **They take over** (they want to talk to the author themselves, or take the task): publish nothing and do not watch. From here the review is theirs.
- **They want changes to the review:** make them and wait again.

## The other two files

- [publish.md](publish.md): read it before publishing a round, any round.
- [recheck.md](recheck.md): read it after a round is published, and whenever step 2 finds an earlier review.
