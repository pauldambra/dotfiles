#!/usr/bin/env bash
set -eu
export GH_PROMPT_DISABLED=1

if [[ $# != 4 || ! $2 =~ ^[0-9]+$ || -z $3 || -z $4 ]]; then
    echo "Usage: bash wait-for-ci.sh OWNER/REPO PR HEAD_SHA LAST_UPDATED_AT" >&2
    exit 2
fi

for ((poll=0; poll<=30; poll++)); do
    if ((poll)); then sleep 60; fi
    snapshot=$(gh pr view "$2" -R "$1" \
        --json headRefOid,updatedAt,state,isDraft,mergeable,reviewDecision,statusCheckRollup \
        --jq '
        [.statusCheckRollup[]? |
            if .__typename == "StatusContext" then .state
            elif .__typename != "CheckRun" then "UNKNOWN"
            elif .status == "COMPLETED" then .conclusion
            else .status end] as $checks |
        ($checks - ["SUCCESS","NEUTRAL","SKIPPED"]) as $remaining |
        [.headRefOid, .updatedAt,
            if .state != "OPEN" then "PR closed or merged"
            elif .isDraft then "draft"
            elif .mergeable == "CONFLICTING" then "merge conflict"
            elif .reviewDecision == "CHANGES_REQUESTED" then "changes requested"
            elif ($checks | length) == 0 then "no checks visible"
            elif ($remaining | length) == 0 then "checks settled"
            elif ($remaining - ["PENDING","IN_PROGRESS","QUEUED","WAITING","REQUESTED"]) != []
                then "failed, cancelled or unknown check"
            else "pending" end] | join("|")' 2>/dev/null) || {
        echo "Cannot read $1#$2. Run gh pr view manually to diagnose." >&2
        exit 1
    }

    IFS='|' read -r head updated reason <<< "$snapshot"
    if [[ -z $head || -z $updated || -z $reason ]]; then
        echo "Incomplete PR status" >&2
        exit 1
    fi
    if [[ $head != "$3" ]]; then reason="HEAD changed"
    elif [[ $reason == pending && $updated != "$4" ]]; then reason="PR updated"
    fi
    if [[ $reason != pending ]]; then break; fi
done

if [[ $reason == pending ]]; then reason="wait limit reached"; fi
printf '%s#%s - %s, recheck PR\n' "$1" "$2" "$reason"
