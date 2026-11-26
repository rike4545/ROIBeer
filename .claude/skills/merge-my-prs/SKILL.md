---
name: merge-my-prs
description: Merge the open ROIBeer PRs that were opened in this session by Claude or the user, and nothing else.
---
1. List open PRs in `rike4545/ROIBeer`. Keep only PRs opened by `rike4545` or Claude in the current session. Leave all other PRs alone, including dependency bumps and third-party PRs.
2. For each kept PR, show the number, title, draft state, mergeability, and CI status.
3. Stop and ask for the user's go-ahead before merging anything.
4. After the go-ahead, mark each draft ready for review, then merge it. Report the merge commit for each PR.
5. For any PR that is not mergeable or has failing CI, say what blocks it instead of merging.
