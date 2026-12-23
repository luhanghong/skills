# Rationale

Why `git-tag` works the way it does. Read this when the user asks why; the steps and Hard rules in SKILL.md are the rules.

* **Annotated only.** An annotated tag carries author, date, and message, which is what a release pin needs; lightweight tags are local bookmarks and invisible to `git describe` by default.
* **Only the push asks.** A local tag is deleted with one command before publication, so creating it runs without a prompt; pushing it makes it a public promise every clone sees, so the push always asks once, even when requested.
* **Resolving the target to a SHA before tagging** removes the race where the branch tip moves between the plan render and the execution.
* **A tag push waits for its commit to be on an origin branch.** `git push` of a tag uploads the commits it points at, so without the step-7 check a tag on a local-only merge would publish that merge while bypassing the protected-branch gate that `git-push` applies to the branch itself.
* **The containment check is a script.** The candidate branches come from origin, where anyone with push access can create a branch named, for example, `x$(touch${IFS}pwned)`. Pasting such a name into a command template would run the embedded command; the script reads each name into a variable and passes it quoted.
* **A split push URL asks by name.** The containment check fetches from origin's fetch URL; a `pushurl` or `pushInsteadOf` setting can send the push to another server, which the check never read, so the question names that server.
* **Reword only while origin lacks the tag, by exit code.** `git ls-remote` prints nothing both when the tag is absent and when the network fails; `--exit-code` tells them apart (2 for no match, 0 for a match, another status for an error), so a failed probe never clears a delete.
