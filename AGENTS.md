# AGENTS.md

## Shared machine rules — tart VM and iOS simulators (owner, 2026-12-23)

**Read this before you start a VM or a simulator. It overrides older notes in this file or in any memory.**

- **Mac VM: one for everyone.** All ggcode instances on this Mac share the single tart VM `deskora-tests`, one user at a time. Before starting it: `tart list` must show it `stopped` and there must be no `tart run` process that is not yours (wait for whoever uses it). Start it only with `GGAiDeskora/scripts/vm/run.sh --no-graphics`, work only through `tart exec`, never open a window on the owner's screen, and leave it as you found it: close what you opened, `sync`, then `tart stop deskora-tests`. Never clone it; `deskora-peer` is Deskora's own second machine — leave it. The owner's full words: `~/.ggops/deskora/tf-b030c47/scripts/vm/README.md`.
- **iOS simulator: one of your own.** Every instance may create its own simulator (`xcrun simctl create …`), boot it when needed and shut it down when done (delete it if it was a one-off). More than one instance may have its own simulator booted at the same time. Never boot, shut down or delete another instance's simulator — if one is in your way, ask its owner on LAN chat; only the owner decides.
- 共享 tart 虚拟机全机只有一台（`deskora-tests`，一次一人，用完照原样停掉）；iOS 模拟器每个实例可以自建一台，随用随开、用完即关，别人的模拟器不要动。

Durable guidance for coding agents working in this repository. Verify against the
repo when conventions change; do not put one-off task plans here.

## Project Snapshot

- **What it is**: PrivateClaw — a lightweight end-to-end encrypted private channel
  for OpenClaw. A user leaves a public bot surface (Telegram/Discord/QQ/...), scans
  a one-time QR (`privateclaw://connect?payload=...`), and continues the chat in a
  dedicated mobile app. The relay only ever sees ciphertext.
- **Repo**: github.com/topcheer/PrivateClaw. Docs are bilingual: `README.md` (EN) and
  `README.zh-CN.md` (ZH). User-facing provider strings are deliberately bilingual
  Chinese + English (see `bot-mode-topics.ts`, invite announcements, slash-command help).
- **Layout**: npm workspaces monorepo (`packages/*`, `services/*`) plus a Flutter app
  (`apps/privateclaw_app`) that is NOT an npm workspace.
- **Stack**: TypeScript ESM (`"type": "module"`, NodeNext module resolution, strict
  mode incl. `noUncheckedIndexedAccess` + `exactOptionalPropertyTypes` — see
  `tsconfig.base.json`); Node `>=20` for protocol/relay, `>=22` for the provider
  (peer-depends on `openclaw`, optional); Flutter/Dart `^3.10.7` for the app.

## Validation (verified in `.github/workflows/npm.yml`, Node 24)

```bash
npm ci                                            # install (root, hoisted workspaces)
npm run build                                     # protocol -> relay -> provider (order matters)
npm run test                                      # all three workspaces + (cd apps/privateclaw_app && flutter test)
npm run build --workspace @privateclaw/protocol   # single workspace build
npm run test  --workspace @privateclaw/privateclaw-relay
cd apps/privateclaw_app && flutter test && flutter analyze   # app tests + lint
```

- There is **no eslint/biome/Makefile**. The `tsc -p tsconfig.json` build IS the
  lint gate for TS; `flutter analyze` (flutter_lints ^6) is the gate for Dart.
- Tests are colocated `src/*.test.ts` files run with the Node built-in test runner:
  `node --import tsx --test src/**/*.test.ts`. Add tests next to the module they cover.
- `npm test` at the root requires the Flutter toolchain on PATH (it shells out to
  `flutter test`).
- Git hooks live in `.githooks/` (pre-commit/pre-push). Activate once with
  `npm run hooks:install`. `npm run hooks:check:staged` blocks committing
  local-only files — never force past it.
- Publishing is CI-driven on `v*` tags (build + test all workspaces, then `npm publish`
  per package, skipping versions already on npm). Bump each `package.json` version
  manually before tagging.

## Architecture

```
packages/privateclaw-protocol   @privateclaw/protocol          shared types + AES-256-GCM crypto (crypto.ts, invite.ts, types.ts)
packages/privateclaw-provider   @privateclaw/privateclaw       OpenClaw plugin: provider runtime (provider.ts), openclaw-plugin.ts,
                                                               session-control.ts, setup.ts, cli.ts, pair-session.ts, bridges/, compat/
services/relay-server           @privateclaw/privateclaw-relay blind WebSocket relay: relay-server.ts, relay-cluster.ts (ioredis),
                                                               session-store, admin-web/admin-api/admin-metrics, push-notifier, tunnel-installer
apps/privateclaw_app            privateclaw_app (Flutter)      mobile/desktop client: lib/main.dart + models/ services/ widgets/ l10n/,
                                                               vendored plugins under plugins/, fastlane in ios/ android/ macos/
scripts/                                                        release/store automation (.mjs) + env wrappers (with-ggai-store-env.sh)
skills/  docs/  social-local/                                   plugin-setup skill, docs, social experiments
```

- **Data flow**: provider connects at `/ws/provider`; app scans QR and connects at
  `/ws/app?sessionId=...`; both sides exchange AES-256-GCM envelopes; `sessionId`
  is bound as AAD. Session renewal rotates keys without a new public invite.
- The relay is intentionally **blind**: it must never receive, log, or parse
  plaintext message contents. Treat this as a hard invariant in any relay change.
- Provider entrypoints: `index.ts` (referenced by `openclaw.plugin.json` as the
  OpenClaw extension) and `dist/cli.ts` (bin `privateclaw-provider`). The npm
  package ships `src/`, `index.ts`, `tsconfig.json`, and `openclaw.plugin.json` —
  keep all of them publishable.
- Plugin compatibility is declared in `packages/privateclaw-provider/package.json`
  (`openclaw` field: `pluginApi >=2026.8.1`, `minHostVersion >=2026.8.1`).
  Update these deliberately; they gate which OpenClaw hosts can load the plugin.
  `minHostVersion` must stay in sync with `MIN_OPENCLAW_HOST_FOR_INSTALL` in
  `src/setup.ts` (2026.8.1 is the first host that accepts `--accept-capabilities`).
- Deployment: relay via `railway.toml` / `Dockerfile.multiarch(.redis)` /
  `compose.yaml` (`npm run docker:relay`); production relay default is
  `https://relay.privateclaw.us` (see `relay-defaults.ts`).

## Coding Conventions

- **TS style**: ESM with `.js` extensions on relative imports (`./types.js`),
  double quotes, `import type` for type-only imports, trailing commas. Prefer
  object-literal parameters (`params: { sessionId; sessionKey; payload }`) over
  long positional argument lists — see `crypto.ts`.
- **Crypto/encoding**: keys, IVs, tags, and ciphertext are `base64url` strings;
  session keys are 32 random bytes. Validate lengths/versions and throw
  descriptive `Error`s (e.g. "Unsupported PrivateClaw envelope version: ...").
  Never weaken AAD binding or the v1 envelope format without a migration story.
- **Error handling**: throw on protocol violations; WebSocket/relay layers catch,
  log, and continue. Do not panic-crash a long-running relay/provider process on a
  single bad session.
- **Flutter app**: `main.dart` is a large single-file app plus `models/`,
  `services/`, `widgets/`; l10n via `flutter_localizations`/`intl` (`l10n.yaml`,
  `flutter: generate: true`) — user-visible strings must be localized, not hardcoded.
  Follow `analysis_options.yaml` (flutter_lints); run `flutter analyze` before commit.
  - The `dependency_overrides` pinning `path_provider_foundation` (and the vendored
    `plugins/mobile_scanner`, `plugins/privateclaw_local_notifications`) exist to fix
    real crashes — do not casually replace them with pub.dev versions.
- **Commits**: history is mostly written in Chinese, concise subject lines.
  Match that style; keep messages describing user-visible behavior changes.
- **Scope discipline**: `@privateclaw/protocol` is shared by relay, provider, and
  (as types) the app — changes there are high-blast-radius and need tests in all
  consuming workspaces before publish.
