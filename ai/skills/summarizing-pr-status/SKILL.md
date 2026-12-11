---
name: summarizing-pr-status
description: >-
  Reports the live state of a set of pull requests and the next action on each, in one fixed shape:
  a one-line verdict, a table with PR link, state and next action, then a numbered list of what needs
  the user. Use when asked "where are the PRs", "status of my PRs", "list the PRs and next steps",
  "link me to each PR", "table of next actions", "is the stack ready to merge", "have they all merged",
  "what needs me", or to triage open PRs (close, migrate, ship). Reads GitHub fresh every time and never
  reports from memory.
allowed-tools: Bash
---

# Summarizing PR status

The user asks for this many times a day, often after a long session, a compaction, or a batch of agents.
They act on the reply directly, by saying "enqueue 147595" or "run pr-shepherd on all of these".
So the reply must be accurate right now, and it must take the same shape every time.

## 1. Decide which PRs

Use the first of these that applies:

1. PR numbers or links in the request.
2. PRs this conversation opened, pushed to, or discussed. Scan the conversation and any compaction summary for PR links.
3. "My PRs": `gh search prs --author=@me --state=open --json repository,number,title,url --limit 100`.
4. A stack: `gh stack view` or the PR's base chain.

Find the repository from the link or from `git remote get-url origin`. Repos move (for example `PostHog/posthog` to `PostHog/posthog-private`), so never build a link from memory.

Say the scope in the first line. If you cannot tell which PRs are meant, list what you found and ask. Do not guess.

## 2. Fetch fresh facts for every PR

Run `scripts/pr_facts.sh <owner/repo> <number>...`. It prints one JSON object per PR. Each object has the state, draft flag, CI rollup, failing check names, pending count, merge state, review decision, latest review per reviewer, and every **unresolved review thread** with its author and first line.

If PostPile is running, call `pr_context` on each PR first. It shows notes from other agents, such as `in_progress` or `covered`. A live note changes the next action to "agent X is on it".

Then add the facts that the script cannot see:

- **Merge queue:** if the PR is enqueued or was just kicked out, run `trunk merge status <n>`. The PR's own checks never show queue progress.
- **CI report:** for PRs in `PostHog/posthog*`, any section of the `🤖 CI report` comment that is not ✅ is an open finding (`gh pr view <n> --comments`).
- **Failing checks:** for a failing check you have not looked into, write "not checked yet". Never guess a cause.

Do not report a fact you did not read in this turn. In past sessions the user had to correct "waiting on review" when findings were still open, and "two threads" when there was one. Both errors came from reporting from memory.

## 3. Derive one state and one next action per PR

State is the first of these that holds:

| State | When |
|---|---|
| Merged | `state == MERGED`. Give the time. |
| Closed | `state == CLOSED` |
| In queue | trunk says queued or testing |
| Conflicts | `mergeable == CONFLICTING` or `mergeStateStatus == DIRTY` |
| CI failing | `failing` is not empty |
| Open threads | `openThreads` is not empty. Give the count and the highest severity if bots label it. |
| Changes requested | `reviewDecision == CHANGES_REQUESTED` and no thread explains it |
| Draft | `isDraft` |
| CI running | `pending > 0` |
| Needs approval | green, no threads, `reviewDecision` not `APPROVED` |
| Ready to enqueue | green, no threads, approved, not a draft, base merged or this is the stack top |

Approval does not override open threads. An approved PR with unresolved findings is "Open threads", not "Ready".

Write the next action as a verb phrase, and say who does it:

- **me:** something the agent can do now, such as "fix the 2 medium threads", "merge master", or "look into `Frontend base reports`".
- **you:** something only the user can do, such as approving an enqueue, a product or policy decision, or choosing between options.
- **them:** waiting on a named reviewer or bot. Say who.
- **none:** merged or closed.

"Next step" must be concrete. "Continue" or "keep going" is not an action. If the next step is a new PR, say so and name it.

For stacks, give the order ("#147595 lands before #147608") and which layer is blocked by which.

## 4. Reply in this shape

```
<One sentence verdict: N PRs, M merged, K ready, and the one blocker that matters most.>

| PR | State | Next action |
|---|---|---|
| [#123](url) short title | Open threads: 3 (1 high). CI green on `abc1234`. | **me:** fix the auth-check ordering, then reply and resolve. |
| [#124](url) short title | Ready to enqueue. Approved, CI green. | **you:** say "enqueue 124". |
| [#125](url) short title | Waiting on review from @reviewer. | **them:** nothing for me unless you want a nudge. |

**Needs you:**
1. Enqueue #124: reply "enqueue 124".
2. <decision>: <the question, with options and my recommendation>.

**I'll do next:** <what the agent will start on unless told otherwise>.
```

Rules for the shape:

- Every PR number is a link. The user asks "link me to each PR" when one is missing.
- Sort by who acts: **you** first, then **me**, then **them**, then merged and closed.
- One row per PR. Keep each cell to 1 or 2 sentences. Put long finding lists under the table, grouped by PR, only when the user asked for detail.
- A decision the user must make goes in **Needs you** as a question they can answer in one line, with your recommendation.
- Never enqueue or merge as part of a summary. "Ready to enqueue" means asking the user for approval.
- For triage requests (close or migrate, ship or drop), replace "Next action" with "Recommendation" and "Reason", and lead with the totals ("close 3, migrate 21").
- If PostPile was used, `mark_read` each PR you went through with its `seen_through`.

## 5. When the user says "keep going" after a summary

Do the **me** actions in table order. For more than about 3 PRs, hand each one to a `pr-shepherd` agent, one per PR, instead of looping over them yourself. When the work is done, send this summary again, built from fresh facts.
