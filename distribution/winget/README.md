# winget

Package identifier: `Omni.VerbNest`. Publisher: Omni Technical Solutions Pty Ltd. Licence: Apache-2.0 (`LICENSE` and `NOTICE` at the repo root) from 0.64.4; versions up to 0.64.3 were published under BSL-1.0 and their manifests say so. New manifests must use `License: Apache-2.0`.

Repositories (moved to the Omni-Technical-Solutions organisation on 2026-10-17): source `https://github.com/Omni-Technical-Solutions/VerbNest` (private), installers `https://github.com/Omni-Technical-Solutions/VerbNest-releases` (public), and the winget fork `https://github.com/Omni-Technical-Solutions/winget-pkgs` (the open PR #451601 now has its branch there). The old `bulhanb/...` addresses redirect, except the source repo.

Installers are hosted publicly on `https://github.com/Omni-Technical-Solutions/VerbNest-releases` (the source repo is private, and winget downloads anonymously). A release asset must never be replaced once a manifest points at it: winget pins its SHA-256.

`manifests/` mirrors the `microsoft/winget-pkgs` layout (`manifests/o/Omni/VerbNest/<version>/`) and keeps a copy of every submitted version.

## New version

1. Bump the app version (`/phase-commit`), then build: `scripts/package_windows.sh`.
2. Create release `v<version>` (or add to it if another platform already made it; never replace an asset) in `Omni-Technical-Solutions/VerbNest-releases` and upload the setup exe.
3. Submit (needs `wingetcreate`: `winget install Microsoft.WingetCreate`, and a GitHub token with `public_repo`):

   ```sh
   wingetcreate update Omni.VerbNest --version <version> \
     --urls "<installer URL>|x64|user" "<installer URL>|x64|machine" \
     --submit --token <token>
   ```

   Needs `gh` and a token: use git's stored credentials (`git credential fill` for github.com), never ask for one.

4. Copy the generated manifests into `manifests/o/Omni/VerbNest/<version>/` and commit them (`chore`), then push.

While the new-package PR is still open (the package is not yet in `microsoft/winget-pkgs`, so `wingetcreate update` fails with "not found"), update the PR instead: copy the previous manifest folder to the new version, change `PackageVersion`, the installer URL and `InstallerSha256` (`certutil -hashfile <exe> SHA256`), then in a clone of the fork's PR branch replace the old version folder with the new one, push, and retitle the PR (`gh api -X PATCH repos/microsoft/winget-pkgs/pulls/<n> -f title=...`; `gh pr edit` needs scopes the stored token lacks). Keep only the submitted version under `manifests/`. Do not add `DisplayVersion` to `AppsAndFeaturesEntries` while it equals `PackageVersion`: the winget reviewers reject it (PR #451601, 2026-12). Keep `ProductCode`.

winget versions are app versions. A rebuild with the same version cannot be resubmitted.
