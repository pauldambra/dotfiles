# PR setup and bot tracking

## Missing PR

Distinguish a missing PR from an access error. Ask for a number or URL,
permission to open a PR with `gh pr create`, or cancellation. Recheck draft status.

## Public PostHog PR

Ask once per PR or whole stack whether to move to `PostHog/posthog-private`.
If kept public, report that choice and respect repo restrictions, including
any ban on public pushes. For a move, inspect the stack first and move layers
bottom-up. Never copy a fork to bypass review-only mode.

1. Read the original title, body, base and head branch. Verify fetch and all
   push URLs for origin point to the private repo. Avoid overwriting branches.
2. Run `git fetch https://github.com/PostHog/posthog.git pull/<n>/head:<headRefName>`
   and push the branch to private origin.
3. Use `gh pr create --repo PostHog/posthog-private --base <base> --head <headRefName>`
   with the original title and body. Verify the new PR before linking it in an
   automated comment on the public PR and closing the original.
4. Report the new URL. Start fresh with private labels, threads, reviews and state.

## Drafts

Invocation signals readiness. Record UTC `ready_at` just before `gh pr ready <n>`.
On success set `bot_reviews_pending=true` and `silent_polls=0`. Seed
`expected_bots` with previous bot logins mapped to zero silent iterations.
Use the same sources for seeding and polling, including earlier heads.

For `repos/<owner>/<repo>` read all pages of:

| Endpoint | Timestamp |
|---|---|
| `pulls/<n>/reviews` | `submitted_at` |
| `pulls/<n>/comments` | `created_at` |
| `issues/<n>/comments` | `created_at` |

Filter to bot accounts (`user.type == "Bot"` or login ending in `[bot]`).
Keep only login and time. Count activity newer than `ready_at`.

Poll inline before the next round's triage. On resumed iterations poll before
first triage. If still missing, wait about 90 seconds and poll once more.
Never delegate waits. Limit to one poll pair per iteration.

- Remove responding logins. Clear pending when all expected bots responded.
- With no history, any bot response suffices. Otherwise increment `silent_polls`
  once per silent iteration. For known bots increment each missing login's
  count instead. After two silent iterations retire missing bots, report the
  coverage gap and clear pending if none remain.
- On read failure keep pending without counting silence. After polling, triage
  available responses even if others are missing. If still pending after that
  round, proceed to CI and carry state forward.
