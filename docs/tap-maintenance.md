# Tap maintainer setup

## Bootstrap

For a new tap, start with Homebrew’s [tap creation guide](https://docs.brew.sh/How-to-Create-and-Maintain-a-Tap) and `brew tap-new --github-packages OWNER/TAP`. Do not run `tap-new` against this existing repository. To inspect this tap locally, use `brew tap chenrui333/tap`; use `chenrui333/tap/<formula>` when the short name may resolve elsewhere. Review tap code before trusting it.

For this repository, configure `HOMEBREW_GITHUB_API_TOKEN` as a GitHub Actions repository secret. The workflows that use it need a bot identity authorized to read Actions artifacts, maintain PR and branch state, and publish to this tap’s GHCR packages. For GHCR authentication from outside a package's linked workflow, see [GitHub Packages authentication](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry#authenticating-to-the-container-registry). Do not copy the secret into Git, local recipe files, or logs. Do not grant a fork or untrusted PR access to the publisher credential.

## Validate the formula publication path

For a **new, bottle-free, single added formula** on a ready, same-repository PR to main, use the source-first lane below. Existing formula updates, forks, mixed changes, existing publication markers and explicit published-head review holds do **not** enter it. For the existing lane:

1. Open one formula PR. [Build and Test Formulae](https://github.com/chenrui333/homebrew-tap/actions/workflows/tests.yml) tests the source head for its supported platforms. Check both the workflow conclusion and the actual build/test results, including uploaded failure artifacts if present.
2. After qualification, the [publisher](https://github.com/chenrui333/homebrew-tap/actions/workflows/publish.yml) uses `pr-pull` to publish bottles and push a bottle metadata commit. Check the `homebrew-tap/published-bottle-head` status on that commit; a successful run on the source head alone is not publication proof.
3. Wait for the [formula merge workflow](https://github.com/chenrui333/homebrew-tap/actions/workflows/formula-merge.yml). Confirm the PR merged and the recipe on `main` contains the expected bottle metadata. Do not manually add bottle hashes or merge a bottle-producing PR ahead of publication.
4. From a clean session without GHCR credentials, run `brew fetch --force --force-bottle chenrui333/tap/<formula>` on a platform with a published bottle. A successful authenticated upload does not make a new GHCR package public. If anonymous access fails, inspect the package visibility and obtain authorization before changing it.

## Source-first intake and recovery

1. Let the full current source matrix run. Its routing job adds `CI-first-bottle`, not `pr-pull`. Source merge requires the original PR-specific successful run, complete supported jobs from one attempt, exact archive digests, matching recipe blob in the tested checkout, per-platform bottle bytes, normal checks and no hold. Partial reruns with inherited platforms need a full rerun. `in progress` stops admission; request `CI-hold-published-head` **before routing** for the old publication-before-merge path. If holds or scope change later, rerun the full current source CI to reroute. Never remove a hold on somebody else's behalf.
2. The normal exact-head merge stores the receipt in its merge message, sealed separately by an immutable artifact from the exact default-branch controller run/attempt. This is **intent**, not publication success, and is not an approval. GitHub rules and any requested independent human review still apply. Source merge does not check GHCR or wait for a package upload. Until metadata lands users can install from source.
3. [Publish first bottle](https://github.com/chenrui333/homebrew-tap/actions/workflows/first-bottle.yml) checks the merged PR, merge parents, source blob, immutable run/attempt and archive identities again. The branch may already be deleted. A read-only job renders Homebrew's OCI image; the write job constrains its recipe diff and complete layer set before writing one package. Duplicate identical tags are acceptable; conflicting bytes, unauthorized responses, expired archives and changes to the source recipe stop publication. No visibility setting is changed. An authenticated upload to a private package is **not** anonymous availability.
4. Only after anonymous retrieval of the exact index and layer bytes does the worker propose a draft, one-formula `automation/first-bottle/` metadata PR. Neither legacy automation nor the worker merges it. Independently review the final head and confirm that the **current main formula blob** still matches the receipt. Close a stale proposal instead of rebasing it over any source change. Use normal reviewed PR integration; do not force a merge, add publication labels or push directly to main. The source PR's worker status links the attempt. A successful worker means a review PR exists, not that metadata was merged.
5. The pending label is durable. The close event and half-hourly sweep share a single worker; each sweep claims at most one closed PR. Three automatic claims per original merge (including interrupted runs) are allowed. On terminal failure look for `bottle-publish-issue` and the failing run/status on the merge commit. Investigate wrong or expired artifacts and changed recipes instead of selecting today's latest run. If the exact artifacts no longer exist, use a reviewed one-formula revision/rebuild PR. For private packages obtain owner authorization to fix visibility separately; then explicitly dispatch `gh workflow run first-bottle.yml --ref main -f pr=<original-PR>`. Each manual dispatch permits one more verified attempt, never a replacement receipt. If an open source PR lost its merge event, the existing pr-pull sweep rechecks it; maintainers can also dispatch formula-merge for that PR.

## Rebuild a bottle

Use the [Rebottle workflow](https://github.com/chenrui333/homebrew-tap/actions/workflows/rebottle.yml) on `main`. It opens a revision PR and does not bypass source CI, publishing or merging. For a controlled validation, use the `hello` formula (see [the completed fixture rebuild](https://github.com/chenrui333/homebrew-tap/pull/14175)). Do not dispatch a new rebuild while a PR for that formula is already active.

```sh
gh workflow run rebottle.yml --repo chenrui333/homebrew-tap --ref main -f formula=hello
```

For a stalled publisher, use the [tap’s recovery policy](https://github.com/chenrui333/homebrew-tap/blob/main/AGENTS.md#publish-and-ci-recovery) and verify the exact head before dispatching anything.
