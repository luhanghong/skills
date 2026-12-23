# Licenses

Loaded from `repo-docs/SKILL.md` at the license step. This is guidance for picking and writing the file, not legal advice; say so when the user asks which license is right for a commercial or legal situation.

## Choosing

| SPDX id | In one line |
|---|---|
| `MIT` | Short and permissive; keep the notice. The common default for open source. |
| `Apache-2.0` | Permissive with an explicit patent grant and patent-retaliation clause; changes must be marked; NOTICE files carried along. |
| `BSD-3-Clause` | Permissive like MIT, plus no use of the holder's name for endorsement. |
| `MPL-2.0` | File-level copyleft: changed files stay open, the larger work may be closed. |
| `GPL-3.0-only` / `GPL-3.0-or-later` | Strong copyleft: distributed derivatives must be GPL with source. |
| `AGPL-3.0-only` / `AGPL-3.0-or-later` | GPL plus network use: offering it as a service triggers source sharing. |
| `Unlicense` | Public-domain dedication; no conditions. |
| Proprietary | All rights reserved; no rights granted without a separate agreement. Not open source. |

Other licenses the user names are fine: choosealicense.com carries the common ones (`BSD-2-Clause`, `ISC`, `LGPL-2.1-only`, `LGPL-3.0-or-later`, `BSL-1.0`, `EPL-2.0`, `0BSD`, `CC0-1.0`, `MulanPSL-2.0`, and more), and the SPDX License List carries every other SPDX id (`CC-BY-NC-4.0`, for example). Use non-deprecated SPDX ids; the bare `GPL-3.0`, `LGPL-2.1`, and similar forms are deprecated.

## Scenarios

| Scenario | Common choice | Files |
|---|---|---|
| Library or tool, maximum adoption | `MIT`, or `Apache-2.0` when a patent grant matters | `LICENSE` |
| Rust-style dual license | `MIT OR Apache-2.0` | `LICENSE-MIT` and `LICENSE-APACHE`; GitHub then shows "Apache-2.0, MIT licenses found" and two license tabs; the README Legal line states the expression |
| Keep derivatives open | `GPL-3.0-or-later`, `AGPL-3.0-or-later` (network services), `MPL-2.0` (file level), `LGPL-3.0-or-later` (libraries) | `LICENSE`; for `LGPL-3.0`, `COPYING.LESSER` and `COPYING` instead (below) |
| Research code | the institution's or funder's requirement first; otherwise `MIT`, `Apache-2.0`, or `BSD-3-Clause` | `LICENSE`; data and weights licensed separately (below) |
| Documentation, data, figures | `CC-BY-4.0`, `CC-BY-SA-4.0`, or `CC0-1.0` (choosealicense carries all three) | for a data-only repository `LICENSE`; for data inside a code repository, a second file named for its scope, for example `LICENSE-DATA` or `data/LICENSE` |
| Model weights | the license the weights were released under (OpenRAIL variants, Llama community licenses, `Apache-2.0`); fetch it from the releasing project, never from memory | `LICENSE-MODEL` or the weights' own `LICENSE`, plus any use policy they ship; on the Hugging Face Hub the license id goes in the model card |
| Internal or commercial | Proprietary (below) | `LICENSE` |

Several licenses in one repository: keep the main `LICENSE` simple and say in the README Legal section which parts each license covers, as GitHub recommends. For per-file precision, the REUSE specification (https://reuse.software/spec-3.3/) puts every license text in `LICENSES/<SPDX-id>.txt` and marks files with `SPDX-FileCopyrightText:` and `SPDX-License-Identifier:` headers (or a `REUSE.toml`); suggest it, do not apply it, since it touches every file. SPDX expressions use `OR`, `AND`, and `WITH` (`GPL-2.0-or-later WITH Classpath-exception-2.0`).

## Writing an open-source license

Fetch the canonical text; never write it from memory. GitHub identifies a license by exact text, so a paraphrase shows as "Other" in the repository sidebar and license tab.

Both GNU suffixes (`-only`, `-or-later`) share one license text; the choice between them is recorded in the README Legal line and the file notices, not in the license file, and the License badge uses the static form with the full SPDX id (`badge/license-GPL--3.0--or--later-blue`), because the dynamic GitHub badge cannot show the suffix.

Fetch each text into the scratch directory, one SPDX id per call (an expression such as `MIT OR Apache-2.0` is one call per license):

```sh
ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; D="${TMPDIR:-/tmp}/repo-docs-$(printf %s "$ROOT" | cksum | cut -d' ' -f1)"
sh "<skill-dir>/scripts/fetch-license.sh" <SPDX id> "$D/<file name>"
```

The script tries choosealicense.com first (lowercased id, GNU suffix dropped, front matter removed), then the SPDX License List for the exact id, and writes the text verbatim: a license text is never edited, so typographic quotes and non-ASCII text (MulanPSL-2.0 is bilingual) stay as served. It prints `fetched <id> from choosealicense` or `from spdx`, `non-ASCII lines: <n>` when there are any, and `placeholders:` with the bracketed tokens it found. Without the `fetched` line, report its error and stop; do not fall back to a remembered text. Otherwise:

* From choosealicense, fill the notice placeholders `[year]` and `[fullname]` with the year and holder settled below, and `[project]` in `BSD-4-Clause` with the project name. This applies to MIT, MIT-0, BSD, ISC, 0BSD, and the other short permissive texts.
* From the SPDX list, fill only a placeholder in the copyright notice at the top (such as `<year> <copyright holders>`); most such texts have none.
* Leave the appendix placeholders of Apache-2.0 (`[yyyy]`, `[name of copyright owner]`), MulanPSL-2.0 (`[Software Name]`, `[Year]`, `[name of copyright holder]`), and the GNU family (`<year>`, `<name of author>`, `<program>`, `<signature of Ty Coon>`) unchanged: they belong to the "how to apply" instructions, and editing them breaks license detection.
* MPL-2.0 and the Unlicense have no placeholders.
* `LGPL-3.0` is a set of additional permissions on top of GPL-3.0, so the project ships both texts: the LGPL text as `COPYING.LESSER` and the GPL-3.0 text (`GPL-3.0-only`) as `COPYING`, and no `LICENSE`. GitHub detects LGPL only from exactly that pair of license files; a `LICENSE` beside them, or any other license file such as `LICENSE-DATA`, makes it report "Other". The README Legal line and License badge link `COPYING.LESSER`. `LGPL-2.1` is a standalone license: a single `LICENSE`.
* Every other main text is written as `LICENSE`, even where choosealicense suggests `COPYING` or `UNLICENSE`: GitHub's license detection scores `LICENSE` highest. A second license file (`LICENSE-APACHE`, `LICENSE-DATA`) is fetched the same way under its own name. The write step moves the fetched files into place; nothing is written to the repository before that.

Apache-2.0 projects may add a `NOTICE` file (`<Project Name>` plus `Copyright <year> <holder>`); offer it, never require it.

## Holder and year

* **Residue LICENSE** (a template copy; see `SKILL.md` step 2, Scope and modes): the template author's copyright line is replaced. The holder defaults to `git config user.name`, which the user confirms or corrects; the year is the current year.
* **A project's own LICENSE**: keep its holder and first year. Adding a holder or extending the year range (`2024-2026`) is an ordinary gated edit; removing or replacing another holder needs an explicit in-turn opt-in naming the old and new line, because it rewrites someone else's copyright notice.
* **New LICENSE**: the holder defaults to `git config user.name`, confirmed by the user; the year is the current year.

## Proprietary

Write `assets/license-proprietary.txt` as `LICENSE`, filling `<year>` and `<holder>`.

A proprietary repository usually drops the Contributing section's open invitation and the Code of Conduct; ask rather than assume. Its README license badge is the static form `badge/license-Proprietary-red`, and its README omits Star History.

## Changing an existing license

A residue LICENSE is not the project's license yet, so replacing it is an ordinary gated choice. Any other existing LICENSE is the project's: relicensing needs the consent of every copyright holder, and earlier releases stay under their old license. Changing it requires an explicit in-turn opt-in that names the old and new license; mention the consent issue in the question. Code received under Apache-2.0 or another license keeps that license and its notices (including `NOTICE`) even when the project turns proprietary; say so when the old license is a permissive or copyleft one and the new one is proprietary.
