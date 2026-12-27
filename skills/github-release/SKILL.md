---
name: github-release
description: >-
  Releases a version on GitHub, from choosing the number and dating the
  changelog to the tag and the published release, or finishes a release left
  halfway. Use for "cut a release", "release this as 1.4.0", "ship a new
  version", "write the release notes", or "finish the release". To only create
  or push a tag use git-tag; to only merge a pull request use github-pr.
compatibility: Requires git 2.22 or later, the GitHub CLI (gh) logged in, and network access.
---

# Publish a release

The steps of a release follow the rules they have outside one: invoke `git-commit` to commit, invoke `github-pr` to open or merge a pull request, and invoke `git-tag` for the tag. Nothing a release leaves behind, its notes included, credits an AI tool or vendor unless the user asks, even when the agent tool adds a trailer or a generated-with line by default.

## One question

Prepare everything that is easy to undo without asking, the open pull request included. Then ask once, before the first step that is not: the merge, or the push of the tag when nothing is left to merge. Show the version and the reason for it, the notes, and the steps that follow.

A yes covers all of those steps, so run them to the end, and stop only when something no longer matches what was shown. Give the merge, the tag push, and the publication a command each, and read the result before the next: a script that runs on past a refused merge or a failed test publishes the wrong commit. Skip the question only when the user has already approved the notes or said not to ask; naming a version is not that, because a pushed tag cannot be taken back.

## Changelog

* **Where it lands**: when the work to release sits in an open pull request, the version bump and the dated section go into that pull request. A pull request of its own is for work that has already landed; otherwise it adds history that holds nothing but the release.
* **Links**: when the file ends with version links, the new one compares the previous tag with the new tag.
* **No changelog file**: group the notes of the GitHub release as [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) does.

## Report

The release URL, the version and why, the tagged commit, and anything merged without an approval. A fault found later is fixed by the next version.
