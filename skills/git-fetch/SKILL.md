---
name: git-fetch
description: Refreshes origin's branches and tags, then reports how the current branch stands against the branch it integrates into and its upstream. Use for "what is new on origin", "am I behind main", or an ahead/behind check before deciding what to run next. To integrate commits use git-pull or git-merge instead.
compatibility: Requires git 2.22 or later.
---

# Fetch and report

This changes only remote-tracking refs and adds new tags, so it never asks, and a dirty tree does not matter. It ends with the report; what to integrate is the user's next decision.

## Fetch

```
git fetch origin --prune --no-prune-tags --no-tags '+refs/heads/*:refs/remotes/origin/*'
git fetch origin --no-prune --no-tags 'refs/tags/*:refs/tags/*'
```

Two commands, because a local tag that differs from origin's makes a combined fetch exit 1 after the branches were already updated. In the second command, `would clobber existing tag` is a finding to report, not a failure; keep the local tag. The other flags protect local-only tags from `pruneTags` settings, and the explicit refspec covers single-branch clones.

## Compare

Against the upstream, and against the branch this one integrates into, per the branching model the repository records. With no record, that is origin's default branch, or `develop` for features and fixes where origin has one. When the recorded branch is not on origin, say so instead of substituting another: the numbers would answer a different question.

## Report

Keep it short enough to scan: the current branch and whether the tree is dirty; ahead and behind for the upstream (or that it is unset, or was deleted on origin) and for the integration branch; new remote branches; its incoming commits, with a count in place of a long tail; new tags and any tag conflict.
