# Several named targets

Loaded by `git-branch-delete` when the request names more than one branch.
The merged-branch sweep is a different path: it runs
`scripts/merged-branches.sh`, not these steps.

* Run steps 1 to 3 for every named target before asking anything. A target
  that stops there is reported with its reason and left out, and the rest
  continue.
* A target whose stop asks a question (step 1's exact name, step 2's base)
  does not block the others: collect those questions and ask them together
  once steps 1 to 3 have run for every target. An answered target re-runs
  from step 1 and rejoins the set; an unanswered one stays out with its
  reason.
* Step 4 renders every target's findings together in one block.
* Opt-ins stay per branch: step 5 needs one naming each unmerged branch,
  and the step-6 remote-commits opt-in names each remote. Every question
  steps 5 and 6 still need goes into one round for the whole set.
* Step 7 executes branch by branch and stops the whole run at the first
  failure; step 8 reports each branch, including those left out or not
  reached.
