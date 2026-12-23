---
name: hf-setup
description: Guides a user from large files that do not belong in git to a working Hugging Face Hub model or dataset repo, and wires manifest-pinned downloads into the consuming repo, also for a repo that already exists. Use for hosting model weights, sharing trained checkpoints, a git LFS alternative, files over ~50 MB, or pinning a consumer repo to an HF commit.
compatibility: Requires network access to huggingface.co, a POSIX shell (Git Bash on Windows), Python with the huggingface_hub library 1.17 or later (checked on 1.17 and 2.6), and the hf CLI; the user completes account, token, and web UI steps in a browser.
---

# Goal

Walk a user from "I have large files that don't belong in git" to a working Hugging Face Hub repository that hosts those files, with optional code-side glue for reproducible downloads at build or runtime. Most actions happen in the HF web UI or via the `hf` CLI on the user's machine; the skill detects existing state first, recommends defaults, and scaffolds the integration when wanted.

# When NOT to use

* Files under ~50 MB that churn infrequently: plain `git` with a binary entry in `.gitattributes` is simpler.
* The user needs storage without git semantics, such as an HF Bucket: this skill family supports only Model and Dataset repos, whose commit SHAs allow pinning; use a Bucket by hand, or S3, R2, B2, or GitHub Releases.
* The files must not leave a self-hosted boundary: HF is hosted; consider self-hosted Forgejo or Gitea plus LFS, or DVC with a private remote.
* The repo and auth already exist and the user wants an upload or a one-off download: invoke `hf-upload` or `hf-download` instead. Wiring manifest-pinned downloads into a consumer for an existing repo stays here, as a **wire-only** run (Phase 0c).

# Procedure

Terms such as choice question, independent reads, invoke, and suggest follow `references/terms.md`; in a non-interactive session every gate ends this skill.

This skill depends on two sibling skills installed beside it: `hf-upload`, invoked at Phase 5b, and `hf-download`, whose `../hf-download/assets/fetch_weights.py` (relative to this skill's directory) Phase 6b copies into the consumer. If either is missing, stop before the phase that needs it and report.

Seven phases, Phase 0 to Phase 6. Phase 0 is read-only probing plus user-driven prerequisite onboarding, and Phase 1 and Phase 2 settle the design without changing anything.

**Questions.** Design choices (the Phase 0c run scope, the Phase 1 context, owner, repo type, name, license, visibility, layout) are inferred from the request, the conversation, and the Phase 0 probes, using the defaults each phase states; never invent facts, though: a choice with neither an answer nor a safe default (for example which files to host) is asked, all such questions in one round. A run that creates a repo asks exactly one question, which is never skipped:

* Phase 3f: the spec question (**create** / **adjust** / **abort**), immediately before creating the repo. The repo name is hard to change once consumers pin it, and visibility decides who can read the files, so the defaulted design is confirmed here as a whole; reuse of an existing repo (3a) is offered in the same question.
* Phase 5b: `hf-upload` asks only under its own step-5 conditions; this skill invokes it rather than re-asking.
* Phase 6 writes consumer-repo files without asking: they are local and tracked by git, and the report shows each file's content or diff.

When the skill is agent-initiated (`references/terms.md`), ask once before Phase 3 with the whole plan.

Read each file under `references/` (in the skill directory) at the phase that names it, `references/cli-reference.md` also whenever rendering `hf` CLI commands, and `references/rationale.md` when the user asks why a default holds (token split, license, repo split, SHA pins, flatten, cache use, probe shape).

## Phase 0: Pre-flight checks and prerequisite onboarding

This phase NEVER changes a file, the local token cache, or any remote state. It detects what is already in place and walks the user through whatever is missing.

### 0a. Probe environment and account

Run these independent reads:

```bash
HF_HUB_DISABLE_UPDATE_CHECK=1 hf version --format agent 2>/dev/null || echo hf-missing
```
```bash
python3 -c 'import huggingface_hub as h; print("python3", h.__version__)' 2>/dev/null || python -c 'import huggingface_hub as h; print("python", h.__version__)' 2>/dev/null || echo lib-missing
```
```bash
HF_HUB_DISABLE_UPDATE_CHECK=1 hf auth whoami --format agent
```

Probe 1 prints `version=<version>`. Probe 2 prints the interpreter name that answered, then the library version; later snippets write it as `<python>`. Pass local paths to `<python>` as converted command-line arguments (`references/prerequisites.md`, Interpreter and local paths).

If probe 1 returns `hf-missing`, treat probe 3 as "not logged in" by definition and go to 0b for the CLI install.

Read probe 3 by exit status, never by piping it through `head` (that hides the status): exit 0 means logged in and prints `user=<name>` (plus `orgs=<...>` for organization members), non-zero means not logged in. Read `references/prerequisites.md` now for the full output shape and the `--format agent` pin.

Render the result inline as a checklist:

```
prereq check:
  [x|.] hf CLI installed     : <version> or hf-missing
  [x|.] huggingface_hub lib  : <version> or lib-missing
  [x|.] logged in            : user=<name> [orgs=<...>] or not logged in (<stderr line>)
```

Later phases reuse this `whoami` capture unless the user changed identity (logged out, switched org, swapped tokens).

### 0b. Guide the user through missing prerequisites

For each unchecked box, render the canonical fix the user runs on their own machine: for `hf-missing` and `lib-missing`, the fixes in `references/prerequisites.md`.

* **Not logged in** (non-zero probe 3): not a blocker; Phase 4 creates the token and the user logs in before anything needs a session. While logged out, Phase 3a lists public repos only and Phase 3f takes the web UI path; Phase 5b runs after Phase 4.
* **No HF account at all**: direct to `https://huggingface.co/join`. Wait for the user to confirm signup before re-running probe 0a; never assume signup completed because time passed.

If the CLI, the library, or the account is missing, STOP here, surface the missing-pieces list, and wait for the user to report each fix. Re-enter Phase 0 after each fix; never flip a box from `.` to `[x]` without a fresh probe. Being logged out alone does not stop the run.

### 0c. Resolve the scope of this run from the request

Once 0a reports the CLI and library boxes checked and the user has an account (or the user explicitly opts in to a discovery-only pass despite gaps), pick the scope without asking:

* **full setup** when the request asks to set up, host, or upload (and ONLY when the CLI, the library, and the account are in place; the login box may be unchecked because Phase 4 performs the login): proceed through Phase 1 to Phase 6. It approves the *pipeline*; the Phase 3f spec question still fires.
* **configure-only** when the request asks how to set it up, or a prerequisite is still missing: run Phase 1 and Phase 2 only, then STOP before Phase 3. Refines the design without creating remote state or touching any file. Ends with a written recommendation.
* **wire-only** when the repo already exists and the request asks only to pin or wire its downloads into a consuming repo: follow the Wire-only run section of `references/manifest-integration.md` (it settles the repo type, consumer, files, and auth), with the snippets in `references/cli-reference.md`, then run Phase 6. It creates and uploads nothing, so the Phase 3f spec question does not fire.

Ask (**full setup** / **configure-only** / **wire-only** / **abort**) only when the request fits none of them.

## Phase 1: Establish context

This phase covers what is being hosted and at what scope. Answer these from the request, the conversation, and the files on disk; ask only those still open, all in one round:

1. **What files?** Approximate sizes, formats, count, churn rate. Affects repo type and quota planning.
2. **Consuming repo?** Where the files will be loaded from (a GitHub repo, a CI pipeline, a robot, an unrelated workstation). Decides whether Phase 6 runs.
3. **Who uses them?** Solo developer, small team, public release. Affects org-vs-personal and visibility.
4. **Scope of this setup?** Brand-new repo (Phase 3 creates), supplement to a repo the user already owns (Phase 3a reuses, Phase 5b adds to it), or a fresh sibling in an existing per-project family. Default: brand-new, unless 3a finds a repo for this purpose. Decides whether Phase 3f creates anything.
5. **Which module(s) and artifact(s)?** The named components being hosted (`perception/button_cls`, `arm/grip_policy`, `voice/wakeword`). Drives the Phase 3c name candidate and the Phase 6a manifest keys. Capture every module in scope now.

## Phase 2: Resolve owner (user vs organization)

Reuse Phase 0a's `whoami` capture; re-probe only if the user changed identity since. If Phase 0 reported not logged in, the ownership decision proceeds against the username and org names the user states; Phase 4c's `whoami` confirms them before any upload.

Pick the owner without asking: an organization the user named (or that the request's project clearly belongs to, among the `whoami` orgs), otherwise **Personal account `<username>`**. Read `references/repo-design.md` now (owner tradeoffs, org naming, membership check). A new organization is created only when the user asks for one; confirm its name with the user, and do not auto-create.

## Phase 3: Create or reuse the HF repo

### 3a. Detect existing repos

Check both listings under the owner, since either type could already exist, with the two list commands in `references/cli-reference.md` (Probe HF state without a browser). Logged out, these calls return public repos only, so a private repo for this purpose stays invisible: ask the user whether one exists before treating the namespace as empty.

If a repo for this purpose already exists, offer reuse in the Phase 3f spec question (**reuse `<owner>/<name>`** beside **create**). Never silently push into an existing repo; its contents could be unrelated.

### 3b. Choose repo type

Read `references/repo-design.md` now; it holds the type table and the option lists for 3b to 3e. Repo type is immutable after creation; pick Model or Dataset (the only types this skill family supports) from the Phase 1 file list, and show it in the Phase 3f spec. Binary weights or checkpoints: **Model**. Training data, rosbags, large CSVs: **Dataset**. Ask only when the files are an even mix. Never offer Space or Bucket (`references/repo-design.md` says why).

### 3c. Pick a name

The Phase 1 Q5 module list is the primary input: collapse it into a `<scope>` and apply the `<scope>-<purpose>` convention and character rules in `references/repo-design.md` (lowercase ASCII letters, digits, and `-` only).

Pick the best candidate for the Phase 3f spec; when two are equally good, offer the runner-up as an option of that question. Never invent a `<scope>` that does not trace back to a Q5 module name unless the user explicitly approves a custom value.

### 3d. License

Set a license at creation, even for private repos. Default, unless the user named one, per the options in `references/repo-design.md`: **Apache-2.0** for model weights, **CC-BY-4.0** for datasets; **MIT** on request, and **Other** only on explicit request, with its compatibility quirk flagged in the spec.

### 3e. Visibility

Default **Private**, unless the user asked for a public release; the options and the private-storage quota note are in `references/repo-design.md`. Every consuming machine of a private repo needs a read token, which becomes Phase 4 and Phase 6e work.

### 3f. Create the repo

Render the resolved spec inline as a fenced block, marking each defaulted value `(default)`:

```
owner   : <owner>
name    : <name>
type    : model | dataset
license : <license-id>
visible : public | private
layout  : flat | subdirs
```

Then ask the spec question: **create** (via the CLI, or the user clicks through `https://huggingface.co/new` on the web UI path and confirms back) / **adjust** (apply free-text changes, re-render, re-ask) / **abort**, plus **reuse `<owner>/<name>`** when 3a found one. A wrong name is costly: see the slug note in `references/repo-design.md`.

Offer the CLI path only when probe 3 succeeded and the token check in `references/repo-design.md` (3f) shows a token allowed to create repos under `<owner>`; otherwise use the web UI. Render the CLI command from that file's template with `--private`, or `--public` only when the confirmed spec says public; never omit both (the Hub then applies the owner's default, public unless set otherwise).

Confirm the result at `https://huggingface.co/<owner>/<name>`. The CLI path sets NO license (`hf repos create` has no license flag); apply the Phase 3d choice afterwards as described in `references/repo-design.md`. Do not report Phase 3 complete while the license field is still empty, or before the visibility check in `references/repo-design.md` (3f) prints `private=True` for a private spec or `private=False` for a public one. Any other value, `None` included, is a mismatch: have the user fix it in the repo's Settings before any upload.

## Phase 4: Authentication

### 4a. Token strategy

Read `references/auth.md` now and recommend its two-token split from the start: a Write dev token for this workstation (4b) and a separate Read-only deploy token (Phase 6e).

### 4b. Create the dev token

Walk the user through creating a **Fine-grained** token (never classic) with Write access to contents and settings of the new repo only, named `<repo-name>-dev`, following the 4b step list in `references/auth.md`. The value is shown only once, on creation.

### 4c. Log in on the workstation

Have the user run `hf auth login --force --format human` in their own interactive terminal (never from the agent; see Hard rules) and paste the 4b token; `references/auth.md` (4c) gives the prompts each `hf` version shows and the answers, git credentials, and CI.

Verify with the Phase 0a probe 3 command; expect exit 0 and `user=<username>`, plus `orgs=<list>` when the account belongs to an organization. Confirm that the owner chosen in Phase 2 is the user or one of the listed orgs, then that the active token is the dev token, with the token check in `references/auth.md` (4c). On a non-zero exit whose stderr contains `Invalid user token` the paste failed; have the user run `hf auth login --force --format human` again.

### 4d. CLI rename note

`huggingface-cli` is the former name of `hf` and no longer works. See `references/auth.md` (4d) and the mapping in `references/cli-reference.md`.

## Phase 5: First upload

### 5a. Decide HF in-repo layout

Use the layout shown in the Phase 3f spec: **Flat** `<repo>/<filename>` by default, **Subdirs** `<repo>/<group>/<filename>` when the files group naturally (several modules in one repo) or two share a basename. Read the layout notes in `references/repo-design.md` first (flatten and basename collisions).

### 5b. Upload via atomic commit

Invoke the `hf-upload` skill, passing forward `repo_id` (3c), `repo_type` (3b), current auth (4c), the layout (5a), and `manifest-pinned` when Phase 6 will run (Phase 1 Q2 named a consuming repo): it then computes each file's sha256 for Phase 6a and leaves the first manifest write to Phase 6a. `hf-upload` owns the commit, sha256 timing, its own step-5 question, and failure handling.

### 5c. Record the commit SHA

`hf-upload` prints `info.oid` and `info.commit_url`; record both. The OID becomes the `hf_revision` pin in Phase 6a.

If the user reused an existing repo in 3a and skipped 5b entirely, recover the current SHA of `main` retroactively with the main-tip snippet in `references/cli-reference.md` (Probe HF state without a browser).

## Phase 6 (optional): Manifest-pinned integration

Read `references/manifest-integration.md` now and follow it (manifest, downloader, runtime verification, `.gitignore`, deploy token and CI); at 6b, copy `../hf-download/assets/fetch_weights.py` (relative to this skill's directory) into the consumer.

Run the phase when Phase 1 Q2 named a consuming repo or in a **wire-only** run; skip it entirely when the user only wants to host files for manual browsing or ad-hoc download.

# Hard rules

* NEVER enter Phase 3 or later unless Phase 0 reported the CLI, library, and account in place (the login may still be pending for Phase 4) AND Phase 0c resolved to **full setup**; a **configure-only** run stops after Phase 2, and a **wire-only** run enters only its Wire-only run section and Phase 6. Green probes never imply **full setup** on their own: the request must ask for setup.
* NEVER invoke `pip install`, `pipx`, `uv tool`, `brew`, the standalone `hf` installer, `hf auth login`, or any HF web signup from inside this skill. Phase 0b only renders the command for the user to run; the user re-confirms each fix before 0a re-probes. The skill must never modify the user's interpreter, shell profile, or token cache without an in-person decision.
* NEVER display, log, or write a user-pasted HF token into chat, scratch files, or committed configs. It lives only in the HF token files (`$HF_HOME/token` and `stored_tokens` beside it, both plaintext; `HF_TOKEN_PATH` relocates the first) and in CI secret stores.
* NEVER create a repo without the Phase 3f spec question, whatever the run scope or the request said. NEVER write a consumer-repo file without listing its content or diff in the report, and edit an existing file in place, never overwriting it wholesale.
* NEVER suggest `git lfs install` in the consumer code repo. HF Hub uses LFS on its own side; the consumer does not need LFS configured to use `hf_hub_download`.
* NEVER pin `hf_revision` to `main`, a branch name, or a short SHA. Full 40-character commit SHA only.
* NEVER let project content (`references/terms.md`) name a user-level skill or path the project does not hold.
* NEVER commit downloaded artifacts into the consumer repo. Add the download target to `.gitignore` at the same time as wiring up the fetcher; never one without the other.
* NEVER repurpose a Write token for deployment. Create a separate fine-grained Read token even when it feels like an extra step.
* NEVER trigger an HF download from a consumer node's runtime startup path. Build-time `fetch_weights.py` (network, recoverable) and runtime `verify_pinned_weight` (fatal on missing, no fallback) stay separate; collapsing them masks a skipped bootstrap step and blocks startup on network I/O.
* When the user has an existing HF account, org, or repo, detect it first (Phase 0a and 3a) and offer reuse in the Phase 3f spec question. Do not suggest a new name on top of unknown existing state.
