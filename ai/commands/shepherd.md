---
description: Shepherd a PR — orchestration on Sonnet, reviews follow qa-swarm's cheap-first ladder
argument-hint: [pr-number-or-url]
model: sonnet
---

Invoke the `pr-shepherd` skill (via the Skill tool) with `$ARGUMENTS` and follow it.

This command exists only to pin the shepherd's orchestration loop to Sonnet so I
do not have to remember to `/model sonnet` first. The split is preserved:

- The orchestration (PR resolve, quality-loop rounds, stamphog, summary) runs
  in this command's loop, which `model: sonnet` pins to Sonnet.
- Reviews pick their own models regardless of the calling model — `qa-swarm`
  starts with a cheap router reviewer and escalates to stronger models only
  where its model roster says to.
- `review-triage`, `ci-shepherd`, and `simplify` already run as `model: sonnet`
  subagents (`simplify` via a wrapping Agent, since it's a built-in skill with
  no body to load-then-spawn).

For hands-off cadence: `/loop 5m /shepherd <pr>`.
