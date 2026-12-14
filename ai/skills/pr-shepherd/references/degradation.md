# Missing capabilities

Report each gap in narration and summary. Never claim skipped work passed.
Treat partial skill bodies as missing. Continue independent steps.

| Missing | Fallback |
|---|---|
| qa-swarm | Skip QA, still triage bot threads and simplify. |
| review-triage | Skip triage, report unknown counts and continue CI and approval. |
| simplify | Skip that pass each round. |
| ci-shepherd | Skip base updates and repairs. Report unknown CI and use the quality loop's final HEAD for approval. |
| Agent unavailable | Follow the sibling body or simplify wrapper inline with unchanged validation rules. Under budget pressure prefer skipping to expensive inline work. |
| Agent concurrency exhausted | Wait about 60 seconds and retry once on the same model if permitted. Only then fall back inline. Limit concurrent PRs to leave runner capacity. |
| No cheaper model | Report session rates and cap the quality loop at two rounds. |
| summarizing-pr-status | Report fresh GitHub status per PR directly. |

For user interruption stop at the next safe checkpoint and give the final summary.
