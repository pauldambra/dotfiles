#!/usr/bin/env bash
# Usage: pr_facts.sh <owner/repo> <pr-number>...
# Prints one JSON object per PR with the facts a status summary needs.
set -euo pipefail
repo="$1"; shift
owner="${repo%%/*}"; name="${repo##*/}"
for n in "$@"; do
  gh api graphql -F owner="$owner" -F name="$name" -F n="$n" -f query='
    query($owner:String!,$name:String!,$n:Int!){ repository(owner:$owner,name:$name){ pullRequest(number:$n){
      number title url state isDraft mergedAt reviewDecision mergeable mergeStateStatus
      baseRefName headRefName headRefOid updatedAt
      commits(last:1){nodes{commit{committedDate statusCheckRollup{state contexts(first:100){nodes{
        __typename ... on CheckRun{name conclusion status} ... on StatusContext{context state}}}}}}}
      reviewThreads(first:100){nodes{isResolved isOutdated comments(first:1){nodes{author{login} path body}}}}
      reviews(last:20){nodes{author{login} state submittedAt}}
    }}}' --jq '.data.repository.pullRequest | {
      number, title, url, state, isDraft, mergedAt, reviewDecision, mergeable, mergeStateStatus,
      base: .baseRefName, head: .headRefName, sha: .headRefOid[0:8],
      lastPush: .commits.nodes[0].commit.committedDate,
      ci: .commits.nodes[0].commit.statusCheckRollup.state,
      failing: [.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[]? | select((.conclusion // .state) as $c | $c=="FAILURE" or $c=="ERROR" or $c=="TIMED_OUT" or $c=="CANCELLED") | (.name // .context)],
      pending: ([.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[]? | select(.status=="IN_PROGRESS" or .status=="QUEUED" or .state=="PENDING")] | length),
      openThreads: [.reviewThreads.nodes[] | select(.isResolved|not) | {by: .comments.nodes[0].author.login, path: .comments.nodes[0].path, outdated: .isOutdated, first: (.comments.nodes[0].body | gsub("\\s+";" ") | .[0:140])}],
      latestReviews: ([.reviews.nodes[] | select(.state!="COMMENTED")] | group_by(.author.login) | map(last | {by: .author.login, state}))
    }'
done
