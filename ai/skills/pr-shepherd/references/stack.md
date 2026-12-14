# Stacked PRs

Trust the pulls API over `gh stack view` in Desktop worktrees. Map layers
bottom-up, recording branch names and remote heads before any change.
Use `gh stack checkout <n>`. Keep state and review coverage per layer.

One coordinator runs Steps 2–4 for each layer sequentially. When delegating
layers, use one top-level shepherd per layer, waiting for it to finish before
starting the next. Avoid nesting layer agents. Only the coordinator restacks.
Pass `stacked` to CI on every layer including the bottom. Forbid runner base
updates, merge commits, restacks and force pushes.

Check queue and fork status before any branch change. Never sync, rebase or
push queued or fork branches. Pause and report a blocked restack if the layer
or its base is queued. Never merge the chain outside the queue.

After a layer changes, restack affected descendants bottom-up before working
on the next layer. For each, fetch and fast-forward the local branch to its
remote tip. Stop on divergence. Recheck queue status and record the remote
tip for the lease. Use the immediate parent's old and new heads:

```bash
git rebase --onto <new-parent-sha> <old-parent-sha> <layer-branch>
git push --force-with-lease=refs/heads/<layer-branch>:<remote-tip> origin <layer-branch>
```

Stop on conflict or failed lease. Never substitute the default branch's
merge-base. Re-read all heads after republishing. Before stamping each layer,
query its threads directly and check deferrals. Reply with the fixing SHA
where applicable.
