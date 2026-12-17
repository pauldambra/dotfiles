# Runner dispatch

## Models

Enumerate supported models when possible. Use the cheapest available in order:

- PostHog Desktop: `gpt-sol`, `kimi`, `opus`, `fable`.
- Claude cloud tasks: `sonnet`, `opus`, `fable`. Exclude `haiku`.

If the runtime is unknown, try the first Desktop alias and fall back to the
cloud ladder on rejection. On known Desktop try the next Desktop alias.
Use `claude-opus-5-5` and `claude-sonnet-5-5` when full IDs are required.
Keep the coordinator on its session model. Pass the ladder to all runners
and override qa-swarm's defaults. Record actual models. If no cheaper runner
is available, apply `degradation.md` before starting rounds.

## Prepare once

Resolve siblings locally first, then via the PostHog store. Search one term
at a time with `skill-list`. Pass `name` as `skill_name` to `skill-get`.
Retry a failed fetch once. Page fully per SKILL.md and check `body_total_length`.
Let capable runners load their own body, otherwise supply it. Give simplify
the wrapper below instead. Apply caller overrides even to older local copies.

Check the harness's signing and push mechanism before dispatch and include it
in mutation briefs. Use approved alternatives when plain git or gh is blocked.
On PostHog Desktop sign with `-S` and use SSH for workflow changes where
permitted. For stalled blobless rebases, fetch missing blobs via GitHub API
and use `git merge-tree` with `git commit-tree -S` if needed.

Share the caller's working tree with editing runners, never a fresh worktree.
Save `gh pr diff <n> --repo <owner>/<repo>` to a private patch file keyed
by repo, PR, base revision and current HEAD. Verify remote HEAD matches before
and after fetching. Reuse only for that revision pair. For local fallback,
fetch origin's base first and diff `origin/<base>...<head>`.

## Shared brief

Supply PR number, owner/repo, base, `head_sha_in`, `diff_path`, model policy,
validation triggers and any fork, queue or stack constraints. Prepend:

> Operate on supplied inputs. Read the patch first and open files only to
> fill gaps. Never ask the user or narrate directly. Return one structured
> report including `narration` lines. Run synchronously. Routers, validators
> and single-scope reviewers do their own work. Never leave background work
> outstanding. Validate low-risk edits deterministically. For risky changes
> return `validation_request` with file, proposal, evidence and risk before
> editing, committing or pushing. Set up missing checks or request validation.

## Triage override (also applies inline)

Skip resolution and QA. Use `qa_swarm_marker_sha` and `deferred_threads`.
Handle supplied findings as well as threads. Apply `paul-pair` to ambiguous
decisions. Treat repo rules as actionable. Fix deterministic one-file rule
violations, otherwise defer. Before resolving, reply with the automated
header and fix SHA or evidence no change is needed. Leave open on reply
failure. Return reply URLs, `new_head_sha`, `deferred_threads`,
`unresolved_actionable_remaining`, `resolved`, `actioned`, `promoted` and
`[triage]` narration. CI uses `[ci]` narration and `ci.md`.

## Simplify wrapper

> Do the review yourself without invoking simplify or spawning agents.
> Check reuse, simplification, efficiency and whether logic belongs in another
> layer. Optimise repeated work only for I/O, network calls or loops over
> growing input. Prefer a named function or test over explanatory comments.
> Preserve behaviour. Before removing an import, search for its uses or run
> typecheck. Lint alone is insufficient. Edit the shared tree without committing
> or pushing. Report changed files with one line each or no changes, plus any
> validation requests.

Confirm edits with `git status --porcelain` and inspect the diff before staging.

## Validation

Send each request, even a likely rejection, to the next available model with
only the evidence and narrow question. Reject inline only if the runner advises
against it AND it touches files outside the PR. Mention that follow-up.

- `accept`: apply only the accepted change inline if files are in context
  and checks are cheap. Otherwise resume the runner or dispatch a replacement
  scoped to that change. Require passing checks before pushing.
- `reject`: leave unchanged.
- `needs-more-evidence`: gather proof or escalate one model at a time.
  If validation remains unavailable, leave the change unapplied and report it.

Record the reason. A pending request prevents convergence.
