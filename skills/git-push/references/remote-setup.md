# Recommending a transport when origin is missing

Loaded by `git-push`, `git-pull`, and `git-fetch` when a fetch fails with
`'origin' does not appear to be a git repository`: the repository has no
origin remote. Suggest `git remote add origin <url>` for the user to run
themselves, recommend a transport as below, and stop.

Both transports are fully supported; recommend whichever the machine is
already set up for instead of holding a fixed preference. Take `<host>` from
the URL the user supplies (for example `github.com` from
`git@github.com:owner/repo.git` or `https://github.com/owner/repo.git`);
when no URL is known yet, ask for it.

Run these independent reads:

* `git config --get credential.helper`: any non-empty value, such as
  `manager`, `osxkeychain`, `libsecret`, `store`, or `cache`, means the
  HTTPS form has a helper to authenticate through.
* `ssh -o BatchMode=yes -o ConnectTimeout=5 -T git@<host> 2>&1`: exit 255
  is ssh's own failure, such as `Permission denied`, `Host key verification
  failed`, or a timeout, and means the SSH form is not ready; any other
  exit, typically 0 or 1 with a greeting from the host, means the key
  authenticated. `BatchMode` makes it fail fast without prompting.

Then recommend:

* Exactly one ready: that form.
* Both ready: either works; let the user pick. SSH needs no browser or
  token prompts and suits headless use; HTTPS rides port 443 and needs no
  key management.
* Neither: HTTPS is usually the lower-setup path once a credential helper
  is configured (Git Credential Manager ships with Git for Windows and is
  available for macOS and Linux; `osxkeychain` ships with git on macOS);
  otherwise generate an SSH key and register it with the host.
