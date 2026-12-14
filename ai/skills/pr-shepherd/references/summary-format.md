# Hand-back

```text
[shepherd] iter done - sha=<short_sha> models=<qa:model,triage:model,simplify:model,ci:model,validators:[model,...]> qa-swarm=<ran|skip> cross-review=<claude|codex|skip|unavailable|inconclusive> rounds=<n> resolved=<n> actioned=<n> promoted=<n> simplify=<changed n files|clean> deferred=<n> ci=<pass=N pending=N fail=N> ci-repair=<committed|none|blocked> rerun=<n> stamphog=<applied|already|skipped> verdict=<approved|changes|dismissed|pending> stopped=<converged|round-cap|waiting-bots|interrupted>
```

Sum actions across rounds. Count each new deferral once. Include file and line
with reasons, root causes, validation, reruns, coverage gaps, classified CI
failures, writing findings or unavailable writing checks, and any refusal. Mark unknowns explicitly.

Print one resumable line per PR. Use full SHAs and UTC timestamps. Keep
`last_updated_at` from the post-action verdict read. Never advance the
baseline to an unexpected or unverified revision.

```text
[shepherd] state — repo=<owner/repo> pr=<n> head_sha=<sha> last_updated_at=<time> qa_swarm_marker_sha=<sha> sdk_marker_sha=<sha> simplify_marker_sha=<sha> cross_review=<cli:sha:risk:outcome> deferred_threads=[] ready_at=<time> bot_reviews_pending=false expected_bots={} silent_polls=0 stamphog_applied_for_sha=<sha> denied_paths=[] review_request=<requested_at:head_sha:run_mode> pending_work=[]
```

## Terminal only

Include commits with SHAs and messages, resolved threads grouped by fixed
or nit with reason or fix SHA and reply URL, deferrals, final CI, verdict,
label and merge state. Check for missing replies before claiming resolution.

Reflect once from existing context only. Look for missing coverage, costly
models, nonconvergence, duplicate work, misleading instructions, needless
deferrals or reverted actions. If none, say `[shepherd] reflect — nothing to change`.
Otherwise name the incident, instruction and smallest preventive edit.
Offer to publish only with approval. Use `skill-update` with current
`base_version`, `edits` or `file_edits` and evidence in `version_description`.
Change one behaviour per version.

## Last output

Load `summarizing-pr-status` via `skill-get` and finish with its fresh status
table for all PRs. Place this after any reflection.
