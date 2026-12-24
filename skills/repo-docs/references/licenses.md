# Licenses

The user picks; this is guidance, not legal advice.

| Situation | Common choice | Files |
|---|---|---|
| Widest adoption | `MIT`, or `Apache-2.0` for its patent grant | `LICENSE` |
| Dual license, as in Rust | `MIT OR Apache-2.0` | `LICENSE-MIT`, `LICENSE-APACHE` |
| Derivatives stay open | `GPL-3.0-or-later`, `AGPL-3.0-or-later` (network services), `MPL-2.0` (per file) | `LICENSE` |
| Research code | the institution's rule first, else a permissive one | `LICENSE` |
| Data, documents, figures | `CC-BY-4.0`, `CC-BY-SA-4.0`, `CC0-1.0` | `LICENSE`, or `LICENSE-DATA` beside code |
| Model weights | the license they were released under | `LICENSE-MODEL`, with any use policy |
| Internal, commercial | proprietary | `LICENSE` from `assets/license-proprietary.txt` |

With several licenses, the README's Legal section says which part each covers.

## Writing it

```
sh "<this skill's directory>/scripts/fetch-license.sh" <SPDX id> <temporary file>
```

One id per call. Without its `fetched` line, stop. GitHub detects a license by its exact text, so change nothing except the copyright notice at the top:

* Fill `[year]` and `[fullname]` in the short permissive texts, or the same kind of placeholder in a notice from the SPDX list.
* Leave the placeholders in the appendix of Apache-2.0, MulanPSL-2.0, and the GNU licenses: they belong to the instructions.
* Name the file `LICENSE`, even if the source suggests `COPYING` or `UNLICENSE`.
* `LGPL-3.0` is the exception: the LGPL text as `COPYING.LESSER` and `GPL-3.0-only` as `COPYING`, with no `LICENSE` and no other license file, or GitHub reports "Other".
* The GNU `-only` and `-or-later` variants share one text. Record the choice in the README and its badge.

## Holder and year

A new license uses the current year and the holder the user confirms; `git config user.name` is a suggestion. The project's own license keeps its holder and first year.

## Changing a license

Relicensing needs the consent of every copyright holder, and earlier releases keep the old terms. Say so, and require an answer that names the old and the new license; the same goes for removing another party's copyright line. Code received under another license keeps that license and its notices, even in a proprietary project.
