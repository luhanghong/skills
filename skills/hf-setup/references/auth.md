# Phase 4: Token creation, login, and CLI rename

Loaded from `hf-setup/SKILL.md` Phase 4. Read this file at Phase 4a, before recommending the token split, and keep it at hand for the Phase 4b dev token and the Phase 4c login. The Hard rules in `SKILL.md` remain in force throughout; the user runs every command here on their own machine.

## 4a. Token strategy

HF supports fine-grained tokens. Recommend a two-token split from the start:

* **Dev token (Write)**: scoped to the new repo, persisted on the workstation via `hf auth login`. Used for pushing files, updating README, managing settings. Created in 4b.
* **Deploy token (Read-only)**: scoped to the same repo, distributed to CI, robots, or teammates. Used for downloads only. Created in Phase 6e, kept separate so leaked deploy credentials cannot push.

## 4b. Create the dev token

Direct the user to `https://huggingface.co/settings/tokens` -> `Create new token`:

* Type: **Fine-grained** (not classic; classic tokens read every repo the user can read).
* Permissions -> Organization permissions (if org) or Repo permissions (if personal): select the new repo.
* Check `Write access to contents/settings of selected repos` (this auto-checks Read).
* Name: `<repo-name>-dev` (for example `acme-foo-bot-models-dev`); names are operator-facing labels, so pick something searchable.
* Save the `hf_...` value once; the UI shows it only on creation.

If the user belongs to an org but the org does not appear in the fine-grained permissions UI, the org admin must enable fine-grained tokens for that org under org settings. Surface this before they retry.

## 4c. Login options

The user runs `hf auth login --force --format human` in their own interactive terminal (`hf version` shows which version they have). Both 1.x and 2.x accept `--force`: on 1.17 it is required, since without it the command keeps any cached token and never asks for the dev token; on 2.6 it is a hidden no-op, since the command always logs in again and keeps earlier tokens. The prompts differ:

* **1.17**: `Enter your token` (hidden input): paste the 4b token. Then `Add token as git credential?`: answer `n`.
* **2.6**: `How would you like to log in?`: choose `Paste an access token`, then paste the 4b token. The default, `Log in with your browser`, runs an OAuth device flow that saves an account-wide token named `oauth-<user>` in place of the fine-grained dev token. A session without a terminal goes straight to that flow, and so does the CLI's agent output mode, which 2.6 picks by itself when an agent-harness variable such as `AI_AGENT` or `AGENT` is set; `--format human` forces the menu. 1.17 accepts `--format human` too. The pasted-token login never writes git credentials.

Git credentials are not needed: the `hf` CLI and the Python library read the token from the HF token files, and only a `git clone https://huggingface.co/<owner>/<repo>` over git HTTPS would use them, which this skill family never does.

Then confirm the active token is the dev token. `hf auth whoami --raw` exists only on 2.x, and `--format json` prints only `user`, `orgs`, and `endpoint` on both versions, so use the library, which returns the same record on both and prints the token's name, role, and permissions, not its value:

```bash
<python> -c 'from huggingface_hub import HfApi; a = HfApi().whoami().get("auth", {}).get("accessToken", {}); print("name=%s role=%s" % (a.get("displayName"), a.get("role"))); print("fineGrained=%s" % a.get("fineGrained"))'
```

`name` must equal `<repo-name>-dev`, with a fine-grained `role`. Another name means the browser flow or an older token is active: have the user run `hf auth login --force --format human` again and paste the dev token, or run `hf auth switch` to select it.

The CLI's own help advertises `hf auth login --token $HF_TOKEN`. Do NOT recommend that form: it puts the token into shell history and into the process list where any local user can read it. CI needs no login at all: export the deploy token from the secret store as `HF_TOKEN`, which the library and the CLI read directly (Phase 6e).

## 4d. CLI rename note

`huggingface_hub` renamed `huggingface-cli` to `hf`. In 1.17 the `huggingface-cli` command only prints a deprecation notice and exits 1; 2.6 no longer installs it. Older tutorials and Stack Overflow answers still use the old name; substitute `hf` when reading them. The Python API is unchanged. The CLI commands in this skill were checked against `huggingface_hub` 1.17 and 2.6; on another version, when a command misbehaves, check its `--help` before assuming the skill is right.
