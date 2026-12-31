# Stamphog

Read current workflow, reviews, labels, draft flag and headRefOid before
acting. Match reviews to their author, commit and submission time. Do not
infer a human approval from an automated verdict alone.

The `stamphog` label requests review. Its absence after approval needs no
action. Count only a current, undismissed `APPROVED` review by Stamphog on
the exact HEAD. Check for a later superseding verdict. A label or a saved
application marker alone never proves approval.

Discard `review_request` on HEAD change. Resume a matching pending request
under recovery before deciding whether to trigger anything. Clear it on
completion. Keep failures visible in the summary.

Use the first matching case. Recheck HEAD before every label mutation.

| Condition | Action |
|---|---|
| HEAD moved | Stop and re-baseline next iteration. |
| Draft | Use `pr-setup.md` to mark ready and track bots, then reassess. |
| Human approval still valid, or size refusal | Skip application and report why. |
| Broad mechanical diff (>500 files) with unweighed centralized alternative | Skip application; require the PR body to justify rejecting a centralized fix or raise as `needs-human`. |
| Deny-list refusal | Record sorted changed paths in `denied_paths` and name the required reviewer. Retry only on changed paths. If prior paths are unknown, compare against the refused commit or defer. |
| Independent review missing | Follow recovery below. |
| Verdict already posted for this SHA | Report it. Never cycle the label on a reviewed SHA. |
| Already applied for this SHA | Read status only. |
| Push with label present | The push triggers review. Record the SHA. If threads or PR text changed afterward, check the in-flight run below. |
| Otherwise | Add the label once. |

Use `gh pr edit <n> --add-label stamphog`. Record `stamphog_applied_for_sha`
only on success or a confirmed automatic run. If a fresh trigger is required
and an idle label remains, remove it first with `--remove-label stamphog`.
A label alone does not prove a run started. If run state is unclear, report
pending and recheck next iteration.

## In-flight review

For a post-push edit, check for a stamphog review newer than the push.
Never toggle during an active run. If the run finished without covering the
edit, report the gap. An existing verdict on this SHA requires a human or
a new commit. Only trigger again if no verdict exists and the run ended.

## Missing independent review

Check `code-review-reviews-pr-status` with `pr_url`. An unpublished turn
with zero findings counts if `latest_review.head_sha` matches. If stale and
no request is pending, use `code-review-reviews-trigger` with `pr_url` and
`run_mode: flash` (Standard), or `review_only` after a Deep review. Avoid
modes that push fixes. Save `requested_at`, `head_sha` and `run_mode` in
`review_request`. Resume that request on re-entry instead of duplicating it.

Poll status with those fields inline at most twice per iteration, about a
minute apart. While `request_outcome.status` is pending, retain the request and report pending.
Report failure or stale results. After success recheck the current SHA and
verdict before applying once. Never reapply after a same-SHA verdict.

## Always report

Even after skipping application, fetch verdict and baseline together:

```bash
gh pr view <n> --json reviewDecision,latestReviews,updatedAt --jq '{reviewDecision,updatedAt,reviews:[.latestReviews[]|{author:.author.login,state,submittedAt,commit:.commit.oid,body:.body[:400]}]}'
```

Use the pulls reviews API if commit IDs are missing. Report approved,
changes requested, dismissed or pending with a one-line reason.
