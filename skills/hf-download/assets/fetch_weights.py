#!/usr/bin/env python3
"""Fetch manifest-pinned Hugging Face Hub files and verify their sha256.

Usage: python fetch_weights.py [--config MANIFEST] [--dest DIR]

Reads a manifest (hf_repo, hf_repo_type, hf_revision, weights.<name>.filename
and .sha256), downloads each file at the pinned 40-character revision into the
HF cache, copies it flat (by basename) into the destination directory, and
verifies its sha256. A file already present with the expected sha256 is
skipped. Prints "[fetch_weights] <name>: cached" or "... downloaded" per entry.
Exit codes: 0 all files present and verified; 1 bad manifest (one
"[fetch_weights] bad manifest: ..." line on stderr), download failure, or
sha256 drift. Never prompts: it runs unattended in CI and bootstrap.
Requires huggingface_hub and PyYAML. HF_TOKEN supplies the token for a
private repo.
"""
import argparse, hashlib, os, pathlib, re, shutil, sys
import yaml
from huggingface_hub import hf_hub_download
from huggingface_hub.errors import HfHubHTTPError, LocalEntryNotFoundError

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
# Defaults; the environment overrides them, and --config / --dest override both.
CONFIG_PATH = pathlib.Path(
    os.environ.get("FETCH_WEIGHTS_CONFIG", REPO_ROOT / "config" / "model_weights.yaml"))
DEST_DIR = pathlib.Path(os.environ.get("FETCH_WEIGHTS_DEST", REPO_ROOT / "models"))


def _sha256_of(path):
    digest = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Fetch manifest-pinned HF Hub files and verify sha256.")
    parser.add_argument("--config", type=pathlib.Path, default=CONFIG_PATH,
                        help="manifest YAML (default: %(default)s)")
    parser.add_argument("--dest", type=pathlib.Path, default=DEST_DIR,
                        help="download target directory (default: %(default)s)")
    args = parser.parse_args(argv)
    try:
        # Explicit encoding: the platform default (such as cp936) fails on
        # non-ASCII manifest comments.
        spec = yaml.safe_load(args.config.read_text(encoding="utf-8"))
        repo_id = spec["hf_repo"]
        revision = str(spec["hf_revision"])
        # Explicit: hf_hub_download defaults repo_type to model, so a dataset
        # repo 404s here in a way that looks exactly like a wrong filename.
        repo_type = spec.get("hf_repo_type", "model")
        # (name, in-repo filename, expected sha256); tolerate uppercase digests.
        entries = [(name, e["filename"], str(e["sha256"]).lower())
                   for name, e in spec["weights"].items()]
        for name, filename, _ in entries:
            if not isinstance(filename, str) or not pathlib.Path(filename.strip()).name:
                raise ValueError(f"weights.{name}.filename must be a non-empty file path, "
                                 f"got {filename!r}")
    except (OSError, ValueError, yaml.YAMLError, KeyError, TypeError, AttributeError) as err:
        # Missing or unreadable file, empty YAML, or a missing or mistyped key.
        detail = " ".join(str(err).split())  # one line, also for YAML parser errors
        print(f"[fetch_weights] bad manifest: {args.config}: {type(err).__name__}: {detail}",
              file=sys.stderr)
        return 1

    # The pin must be immutable: a branch name or short hash is a moving target.
    if not re.fullmatch(r"[0-9a-f]{40}", revision):
        print(f"[fetch_weights] bad manifest: hf_revision must be a full 40-character "
              f"lowercase commit SHA, got {revision!r}", file=sys.stderr)
        return 1

    # Basename collision guard: flat layout on disk means two manifest entries
    # with the same basename would silently overwrite each other.
    basenames = [pathlib.Path(filename).name for _, filename, _ in entries]
    dupes = sorted({b for b in basenames if basenames.count(b) > 1})
    if dupes:
        print(f"[fetch_weights] bad manifest: basename collisions: {dupes}", file=sys.stderr)
        return 1

    args.dest.mkdir(parents=True, exist_ok=True)
    token = os.environ.get("HF_TOKEN")
    for name, filename, expected in entries:
        target = args.dest / pathlib.Path(filename).name
        if target.exists() and _sha256_of(target) == expected:
            print(f"[fetch_weights] {name}: cached")
            continue
        try:
            src = hf_hub_download(
                repo_id=repo_id,
                filename=filename,
                revision=revision,
                repo_type=repo_type,
                token=token,
            )
        except HfHubHTTPError as err:
            # 404 often means the LFS object was purged on HF (Settings ->
            # Storage -> Manage LFS Files) even though the git commit itself
            # still resolves. Re-upload or pick a fresh revision.
            print(f"[fetch_weights] {name}: {err}", file=sys.stderr)
            return 1
        except (LocalEntryNotFoundError, OSError) as err:
            # Offline (no network, or HF_HUB_OFFLINE set) with the file not in
            # cache, or a local I/O failure; not an HfHubHTTPError subclass.
            print(f"[fetch_weights] {name}: {err}", file=sys.stderr)
            return 1
        shutil.copyfile(src, target)
        if _sha256_of(target) != expected:
            print(f"[fetch_weights] {name}: sha256 drift", file=sys.stderr)
            return 1
        print(f"[fetch_weights] {name}: downloaded")
    return 0


if __name__ == "__main__":
    sys.exit(main())
