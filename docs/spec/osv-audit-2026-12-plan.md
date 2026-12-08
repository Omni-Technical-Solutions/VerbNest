# Plan: the dependency audit failed on RUSTSEC-2026-0620 (2026-12-08)

Status 2026-12-08: phases A, B (step 1: re-review, extend to 2027-03-31) and C implemented. B step 2 (an issue on the `fjs` repository) is not filed; it is the owner's call. Type: `chore` (no version change, no release needed).

## What failed

The weekly `audit.yml` run (osv-scanner v2.7.0, `osv-scanner.toml`, `pubspec.lock` plus the `fjs` 3.3.2 `Cargo.lock`) reports one unreviewed advisory:

| Advisory | Package | Version in the lockfile | Fixed in | Published |
|---|---|---|---|---|
| RUSTSEC-2026-0620 | `curve25519-dalek` | 5.0.0 | 5.1.0 | 2026-11-29 |

The 29 reviewed advisories are filtered correctly; this one is new. It is the reason the audit failed on 2026-11-30 and 2026-12-07 (the last green run was 2026-11-16, and the scan I ran on 2026-11-27 passed because the advisory did not exist yet).

## What it is, and whether VerbNest reaches it

- Bug: scalar multiplication on an attacker-chosen Edwards or Ristretto point can give a wrong result, **only in the AVX-512 backend**. The serial, fiat and AVX2 backends are fine; x-only multiplication used by `x25519-dalek` is unaffected; `ed25519-dalek` at worst rejects a valid signature.
- The AVX-512 backend is off unless the crate is built with `--cfg curve25519_dalek_backend="avx512"` or `target_feature=+avx512ifma,+avx512vl` on rustc 1.89 or newer. A search of the `fjs` 3.3.2 package (`libfjs/Cargo.toml`, `.cargo`, `cargokit`) finds no such flag, and VerbNest builds with default flags.
- The only path to the crate in the lockfile is `fjs` -> `llrt_crypto` -> `x25519-dalek` -> `curve25519-dalek`. VerbNest enables no `fjs` builtins (`JsBuiltinOptions()` has none), so scripts have no crypto module. This is the same reasoning as the existing `llrt_crypto` exceptions (RUSTSEC-2026-0385 and -0387).
- Conclusion: not reachable, no user impact. It needs a reviewed exception, not a code change. `fjs` 3.3.2 (2026-09-30) is still the latest release, so there is no version to update to.

## Phase A: unblock the audit today (chore, small)

1. Add RUSTSEC-2026-0620 to `osv-scanner.toml` with the reason above, in the same form as the others. Expiry: the same date as the others (see Phase B), not a different one, so one review covers all.
2. Run `scripts/security_scan.sh`. It will still **fail check 3**, because all exceptions expire 2026-12-31, which is now 23 days away and inside the 30-day limit. That is the script working as designed; Phase B resolves it.
3. Commit as `chore(audit): review RUSTSEC-2026-0620 (curve25519-dalek AVX-512, unreachable) (build 76)`, push, and run the `audit.yml` workflow by hand (`gh workflow run audit.yml`) to confirm green.

## Phase B: the 24 exceptions expire on 2026-12-31 (decide before then)

All 24 `ignoreUntil` dates are 2026-12-31, and `fjs` has had no release since 2026-09-30. Options, in order of preference:

1. **Re-review and extend, with a fresh reason and a shorter horizon (recommended).** Check each advisory against the `fjs` changelog and the current lockfile, drop any that are fixed, and move the rest to a new date (for example 2027-03-31). Record the review date and the `fjs` version it was done against in the file header.
2. **Ask upstream.** Open an issue on the `fjs` repository listing the 30 advisories and the two that have fixes (`url` 2.5.9, `curve25519-dalek` 5.1.0), and ask for a release that refreshes `Cargo.lock`. Cheap, and removes the problem at its source.
3. **Override the lockfile locally.** Build `fjs` from a patched copy (`cargo update -p url -p curve25519-dalek` in its `libfjs`) through a `dependency_overrides` path. This fixes the two that have patches but not the unmaintained or unfixed ones, and adds a fork to maintain; only worth it if upstream does not respond.
4. **Remove `fjs`.** Out of scope; scripting depends on it.

Do not extend the exceptions without step 1: an expiry that is silently pushed forward defeats the point of the date.

## Phase C: stop finding out a week late (chore)

The audit was red on 2026-11-30 and 2026-12-07 and no release or session noticed until now, because the failure only shows on the Actions page.

1. `scripts/security_scan.sh`: add a fifth check that the latest `audit.yml` run on main is green, like check 4 does for `ci.yml`.
2. Add the audit result to the release checklist's "Before any release" section, next to the scan.
3. Optional: have `audit.yml` open or update a GitHub issue when it fails, so the failure reaches the owner by email without opening Actions. (Needs `issues: write` on that job; the workflow is currently read-only.)

## Order and effort

A first (about 15 minutes, includes a CI run), C next (small), B before 2026-12-31 and not later than 2026-12-24 so a failed review leaves a week. A, B step 1 and C can be one commit each; none changes the app, so no store build is needed.

## Not affected

The 0.73.4 store builds are fine to stay in review: the advisory is in a build-time dependency path that VerbNest does not enable, and the shipped code is unchanged by any step above.
