# Void Canon development environment

This document defines the shared development area for Void Canon. It intentionally covers tooling, validation, checkpoints, and rollback only; it is not an application implementation plan.

## Repository baseline

- Repository: `sorrowscry86/Void-Canon`
- Default branch: `main`
- Current baseline: `v0.6.2`
- Working checkout: the repository root containing this file
- App source, private signing keys, API credentials, and local device data stay separate from the environment configuration

## Required toolchain

The project build declares Android API 35 and Java 17 language compatibility. Use a full JDK 17 or 21, Gradle through the committed wrapper, and Android SDK Platform 35 with Build Tools 35.0.0. The current Manus sandbox has JDK 21 and the Gradle wrapper; Android SDK availability is machine-specific.

The server-side test package uses Node.js and npm. Keep `server/package-lock.json` authoritative and install dependencies with `npm ci` from `server/` when server checks are needed.

Use `local.properties` only for an untracked local Android SDK path. Never commit signing keys, provider credentials, connection JSON, `.env` files, APKs, or device data.

## Safe setup checks

From the repository root:

```sh
java -version
./gradlew --version
./gradlew testDebugUnitTest
(cd server && npm ci && npm test)
```

When Android SDK Platform 35 and Build Tools 35.0.0 are installed, the broader validation is:

```sh
./gradlew assembleDebug testDebugUnitTest lintDebug assembleDebugAndroidTest
```

A missing SDK or emulator is an environment limitation, not a reason to modify application code. Record the exact limitation in the task handoff.

## Checkpoint and rollback policy

1. Work in small, reviewable commits. Environment and process changes must remain separate from application-feature changes.
2. Before a checkpoint, inspect `git status`, run `git diff --check`, and run the checks available on the current machine.
3. Checkpoints use an annotated version tag and are pushed together with the commit. The helper refuses to run with uncommitted changes unless explicitly overridden.
4. To inspect or recover a prior checkpoint:

   ```sh
   git tag --list 'checkpoint-*' --sort=-version:refname
   git show <checkpoint-tag>
   git switch --detach <checkpoint-tag>
   ```

   Prefer a new branch from the selected tag for recovery work; do not rewrite published history.
5. Never force-push from an automated pass. If a push is rejected, leave the local commit and report the exact failure for review.

## Automated development-pass boundary

Scheduled passes are limited to environment maintenance, documentation, validation, checkpointing, and explicitly authorized app work from another task. In this setup thread, scheduled passes must not implement application features, rewrite product behavior, rotate secrets, or replace a failed check with an unverified claim.

The scheduled pass should leave a concise handoff containing the commit, tag (if created), checks run, checks skipped and why, and any rollback point.
