# CI brief and checks

Give ci-shepherd the shared contract plus these instructions.

- Check remote mergeability, checks and shared CI report. Update the base
  only if required. `BLOCKED` alone does not prove staleness. Check `BEHIND`
  and repo gates. Never update stacked, queued or fork branches. Report
  conflicts without resolving them.
- Diagnose each failing leaf job. Save each log once. Ignore failures proven
  superseded on the same SHA. Compare every report warning with base, record
  whether PR-caused and what action followed. Make at most one verified repair
  commit, rerun likely flakes or infrastructure failures once and return
  without waiting for fresh CI. Respect all caller mutation restrictions.
- For removed snapshots only (zero new or changed), verify the PR deletes
  the corresponding stories before using `visual-review-runs-finalize-create`
  with `approve_all: true` and `commit_to_github: true`. This moves HEAD.
  For changed or new snapshots check `visual-review-runs-snapshot-history-list`.
  Mark matches on base or master as inherited. Leave others for a decision.
- For compat-test-results warnings on a new option's new test, confirm
  from logs that only the old bundle lacks the feature and existing behaviour
  works. Add a `compat-skips.ts` entry with reason `<option> added in #<pr>`
  and range below the version the changeset produces.

Coordinator: require `ci` with `pass,pending,fail,failing`, `ci.report.warnings`,
`repair`, `new_head_sha` and `base_update.status` (updated, current, conflict
stacked or skipped, with an explicit reason for skipped fork or queue updates).
Verify counts with `gh pr checks <n>` and read the report comment yourself.
Compare like revisions. Reissue incomplete work one model up, or investigate
missing warning classifications inline for a short report. Never repeat a
mutation just to rebuild the report.
