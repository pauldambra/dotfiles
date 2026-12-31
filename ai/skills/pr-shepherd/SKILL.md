---
name: pr-shepherd
description: Shepherd a PR through review, simplification, CI repair and stamphog approval. Use for /pr-shepherd, babysitting a PR or driving the full review and CI loop.
---

# PR Shepherd

Run one iteration per invocation. Hand back between iterations. Only wait for
the bounded checks below. For CI alone, see [Waiting for CI](#waiting-for-ci).
If this session wrote the change, offer a fresh session
or a top-level shepherd agent to avoid carrying implementation context.

## Operating rules

- Read references locally or via `skill-file-get` only at the indicated step.
  For bundled files follow `content_next_offset` via
  `content_offset` with the same version until null. For store bodies follow `body_next_offset` using `body_offset` and
  `body_length` until null. See `references/degradation.md` on missing tools,
  incomplete skills or failed dispatches. Report every loss of coverage.
- Narrate before each step with `[shepherd] <step> — <what and why>`.
  Relay runner narration verbatim with the round number where applicable.
  See `references/narration.md` for examples.
- Only the coordinator asks questions. Run all work sharing a tree in sequence.
  For several PRs toward one goal, read `references/multi-pr.md`.
- Carry the current PR HEAD through every step. Pass each runner the latest
  SHA and matching GitHub diff. Refresh after every push, including bot commits
  and restacks. If an unexpected push invalidates the work, stop mutations
  and re-baseline next iteration.
- Before the first review or runner, read `references/dispatch.md` for models,
  briefs and validation. Require a second model before autonomous changes to
  auth, permissions, billing, migrations, concurrency, public APIs, broad shared
  abstractions or anything risking data loss. Also require it when reviewers
  disagree or checks cannot prove safety. Always run available checks.

## State

The coordinator passes the latest `[shepherd] state` line per repo and PR via
`$ARGUMENTS` or conversation at every hand-back. Use `references/summary-format.md`.
Default unknown values to null, collections to empty and flags to false.

For local recovery, optionally save just that line in a private Markdown file
outside the worktree. Never commit it. Carry the line itself across machines.
Treat restored state as a hint. If it is missing or inconsistent, re-establish
the baseline from GitHub and repeat any unverified work.

- `head_sha` and `last_updated_at` describe the last completed baseline.
- `qa_swarm_marker_sha`, `sdk_marker_sha` and `simplify_marker_sha` track
  coverage independently. `cross_review` records CLI, SHA, risk and outcome.
- `deferred_threads` holds IDs already raised with the user.
- `ready_at`, `bot_reviews_pending`, `expected_bots` and `silent_polls`
  track outstanding reviewers after marking ready.
- `stamphog_applied_for_sha` tracks the last application. Keep
  `denied_paths` for a deny-list refusal. Track independent review recovery in
  `review_request`. Carry unfinished work in `pending_work` until resolved.

## 1. Resolve and check for changes

Set `pr` to the supplied number or URL. Omit `"$pr"` for the current branch.
Derive owner/repo from the URL. Scope later calls to that PR and repo.

```bash
gh pr view "${pr}" --json number,url,headRefName,baseRefName,headRefOid,state,isDraft,isCrossRepository,updatedAt,labels --jq '.labels |= map(.name)'
```

- Merged or closed: go straight to final reporting.
- No PR or `PostHog/posthog`: read `references/pr-setup.md` and ask before
  creating or moving anything. Resolve again after creation or migration.
- **Forks are review-only.** Never push, update the base, simplify or finalize
  snapshots. QA may post. Triage replies and defers code fixes to the author.
  CI diagnoses and reruns likely flakes once. Report fixes for the author.
  Pass restrictions to every runner.
- Inspect `gh api repos/<owner>/<repo>/pulls/<n> --jq .stack` and check for
  open PRs whose head is this base or whose base is this head. For a stack
  read `references/stack.md` before any changes. Work bottom-up, one layer
  at a time. Never mutate queued branches or run `gh stack merge`.
- For drafts, mark ready and start bot tracking per `references/pr-setup.md`.
  For carried pending reviews, use that reference before first triage.
  Bypass the fast path if bot reviews were pending at entry.

**Fast path.** Only skip a returning PR when HEAD and updatedAt match state,
Stamphog has a valid `APPROVED` review on the current HEAD, no bot reviews
are pending and neither `review_request` nor `pending_work` remains.
The `stamphog` label only requests review. Approval counts without it.
Never require or re-add the label to confirm an approval.
First check `gh pr checks` and the shared CI report (ci-shepherd Step 3).
Require no failures and every non-green section fixed or explained in the PR
body. If confirmed, narrate the skip, print state and exit. Otherwise continue.

## 2. Quality loop

Run up to four rounds, subject to the model fallback cap. Start each round at
the preceding round's final HEAD. For each gated pass, run on first use or
when its marker differs and the intervening diff is substantive. Ignore changes
limited to Markdown, text files, whitespace or comments. If coverage cannot be
verified, review again. Advance markers only for completed work.

### Review

Run `qa-swarm` in the coordinator so it can launch reviewers. If its marker
is missing, first look for `<!-- qa-swarm-summary -->` in PR comments
(limit returned body to 400 characters). Reuse a verdict naming this exact
HEAD (`@ <short_sha>`). Provide the PR, patch, model policy and known related
defects or PRs. Only qa-swarm decides whether to add a systems reviewer.

For previous-round triage or simplify fixes alone, review inline if under
about 20 lines and either typecheck and lint pass or a test/repro proves
the fix. Confirm intended behaviour and advance the QA marker. Otherwise
skipping qualifying QA requires user confirmation in round one and is
disallowed in later rounds.

For SDK implementation, public API or runtime dependency changes, inspect
package boundaries even in monorepos. Run `sdk-dustin-sdk-review` from the
store before triage with the same change gate, model policy and patch.
Reuse coverage of the same SDK diff and re-review changed paths after fixes.
Record the reviewed SHA. Report missing coverage. Never publish its drafts
without approval.

Decide once per PR whether an independent model could challenge a specific
risky assumption, even if QA already ran. Prefer it for hard-to-detect risks
with shared model ancestry. Skip routine or independently covered changes.
Broad mechanical diffs (>500 files in one PR or stack) and diffs that hit
platform scale limits (GitHub's 3,000-file API cap, `E2BIG` on changed-file
lists) are never routine: do not skip `cross-review` on "low runtime risk"
alone. Challenge whether a centralized fix (ambient `.d.ts`, config, wrapper,
or new-code-only lint rule) replaces the mass edit; if one exists and the PR
body does not justify rejecting it, stop before marking ready or applying
`stamphog` and surface the trade-off as `needs-human`.
Give a one-line reason and revisit only on material risk changes. If warranted,
read `references/cross-review.md` first. Local subscription only. This optional
pass never replaces QA, required validation or tests.

### Triage

Read unresolved threads and resolved threads lacking a final human or shepherd
reply in one GraphQL query, including related merged PRs. Treat resolution
without a reply as open work. Verify and deduplicate SDK and independent
findings against QA and existing threads. Include findings without threads,
count fixes as actioned and report unresolved items. Never invent IDs or
post on another reviewer's behalf.

Skip with zero counts when only known deferrals remain, no new findings exist
and no review landed since round start. For at most two items with all cited
files already in context, apply `review-triage` inline. Otherwise dispatch it.
Use the same dispatch rules and results in both cases. Update HEAD and check
each new deferral against the cited code, including when `paul-pair` is missing.
Reply with evidence before resolving. Defer only genuine decisions or fork fixes.

### Simplify and decide

Apply the change gate to post-triage HEAD. Use the exact simplify wrapper in
`references/dispatch.md`. Verify edits in the shared tree, stage only those
files, commit as `refactor: apply simplify pass` and push if changed.
Record final HEAD as the simplify marker on success.

A round is dry when resolved, actioned and promoted counts are all zero,
there are no new deferrals or simplify edits, and neither validation nor bot
reviews are pending.

- Stop on a dry round if QA ran or this is at least round two.
- At the cap, report it and continue to CI even without convergence.
- If the poll pair ran and bots are still missing, finish this round,
  including triage of available replies, then proceed to CI and approval.
- Otherwise repeat. For new drafts poll before round two's triage per
  `references/pr-setup.md`.

## 3. CI

Dispatch `ci-shepherd` on the quality loop's final HEAD. Read
`references/ci.md` for the brief and result checks. Diagnose failures and
exhaust safe repairs and reruns before hand-back. If a failure comes from a
scale limit (3,000-file API cap, `E2BIG` on changed-file lists), run the
broad-diff centralized-alternative check before splitting layers or patching
CI plumbing. If the queue removed the
PR, read Trunk's failure and run that test locally even on green PR checks.
Report base conflicts and continue to approval. Record the returned HEAD,
repair and report warnings. Mark counts as pre-repair when HEAD changed.
Evaluate fresh remote CI next iteration.

## 4. Approval

Before any stamphog checks, follow `references/writing.md` to review the
current PR title and description, even on code-only PRs. Include added or
changed user-facing text in the final patch, including strings in code,
errors, notifications, docs, release notes and marketing copy.
Report suggestions only. Leave edits to the author.

Check workflow contents under `.github/workflows` for stamphog. If absent,
report that approval is human and refresh updatedAt. Otherwise follow
`references/stamphog.md` on the final HEAD, independently of CI. Record the
verdict and updatedAt. Never stamp a stale revision.

## 5. Hand back

Use `references/summary-format.md` for summary, state, terminal reflection
and the final fresh PR status table. Include every layer or coordinated PR.

Finish on merge, closure or user interruption. Otherwise finish only when
approval handling is complete for current HEAD (applied or explicitly exempt),
CI and report meet the fast-path checks for that revision, no bots, validation,
review requests or other work are pending, no new bot threads arrived since last iteration and
only known deferrals remain. If evidence is incomplete, hand back for another
iteration. A round cap alone never ends shepherding.

### Waiting for CI

If the user wants continued monitoring and only CI is pending, use the
[example script](scripts/wait-for-ci.sh) once after hand-back. Run it from
the skill directory with the last completed baseline from `[shepherd] state`.

```bash
bash scripts/wait-for-ci.sh "$repo" "$pr" "$head_sha" "$last_updated_at"
```

Use a shell that notifies on completion. Otherwise hand back the populated
command. The script uses Bash and authenticated `gh` on any machine. It
checks once a minute for up to 30 minutes. Don't wake an agent to poll it.

Resume in the current session by default, including after a 30-minute wait.
After roughly 45 minutes since the last agent turn with a large history
(around 85k tokens or more), prefer a fresh session. Switch sooner when
near the context limit or moving machines.

For a fresh session, pass the hand-back line and outstanding instructions.
If the host cannot switch, give the user that hand-back for manual resumption.
In either session, restart at step 1. Refresh HEAD, checks, the CI report,
reviews and threads before acting. Timestamps can miss edits. Never advance
the baseline from the script or infer merge permission from saved state.
