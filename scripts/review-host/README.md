# App Review host for Hearth Room (PrivateClaw macOS)

Temporary session host for App Store reviewers: a container that runs two `privateclaw-provider pair`
sessions (one-to-one + group) against the production relay, with an OpenAI-compatible GLM assistant
behind the bridge and **no tools**. Created for the 0.1.22 resubmission (2027-01-01); delete it when
the review is over.

## Where it runs (Railway)

| Item | Value |
|---|---|
| Workspace / project | topcheer's Projects → `privateclaw-review-host` (`697444bd-debe-4e40-bdd9-1be6d9fc8a50`, env `production` `81949b29-ad44-4a21-8356-3f1b36e9b152`) |
| Service | `hearth-review-host-2` (`c89b9e3c-bff5-4f2a-ab83-b3eaf8d7b2d7`), image `node:22-bookworm-slim`, us-west2 ×1. (Replaced `hearth-review-host` on 2026-01-02, see the rate-limit gotcha below.) |
| Start command (no secrets) | `npm install -g @privateclaw/privateclaw@0.1.62`, then two `privateclaw-provider pair --foreground --ttl-ms 604800000` (direct + `--group`); `OPENCLAW_STATE_DIR=/data/openclaw-state` and all bridge env come from **Railway service variables** (`mcp__railway__set-variables`), so the console never shows the key. |
| Bridge env (service variables) | `PRIVATECLAW_BRIDGE_MODE=openai-compatible`, `PRIVATECLAW_GATEWAY_CHAT_COMPLETIONS_URL=https://open.bigmodel.cn/api/paas/v4/chat/completions` (**pay-as-you-go pool**, not the coding-plan endpoint the ggcode fleet saturates), `PRIVATECLAW_GATEWAY_MODEL=glm-5`, `PRIVATECLAW_GATEWAY_API_KEY=<owner's Zhipu key>`, `PRIVATECLAW_GATEWAY_SYSTEM_PROMPT=<review persona>` |
| Relay | default production `https://relay.privateclaw.us` |
| Sessions | created at container start, valid 7 days; invite URIs are in the service logs (`Invite URI:` lines). Current pair: direct `e7b8f098-30c4-47ef-a5d0-a8c7e3d5b9ee`, group `34d6c7b1-ea9e-4f12-93d3-f31fce7f540a`, created 2027-01-02T02:30:57Z, expire 2027-01-09T02:30:59Z |

A container restart creates **new** sessions, so the review notes must be updated whenever the host is
restarted/redeployed. There is no volume: the QR PNGs the provider writes live only inside the container.

Check whether it restarted while a review is in flight (read-only, Railway MCP `railql-query` on the
project/environment above — there is no plain `logs` tool):

```
logs{service="hearth-review-host-2" message:session_created}     # startDate = last check
```

Any `session_created` row newer than the boot that produced the invites in App Store Connect means the
invites are dead: redo steps 1–4 and update the notes + attachment on the **same** review submission.

### Updating a submission that is already Waiting for Review

Never run `fastlane mac upload_build` for this: its `reject_if_possible` pulls the submission back to
DEVELOPER_REJECTED and loses the queue position. Update in place through the API instead:

```
APP_STORE_CONNECT_KEY_ID=… APP_STORE_CONNECT_ISSUER_ID=… APP_STORE_CONNECT_P8_FILE=… \
  node scripts/review-host/asc-review-update.mjs 579174f0-0907-4d53-a15b-03ea68def294 \
  apps/privateclaw_app/macos/fastlane/metadata/review_information/notes.txt <zip> --apply
```

(The credentials are the `GGCODE_MCP_APPSTORE_CONNECT_APP_STORE_CONNECT_*` values from `~/.ggcode/keys.env`;
the scripts reuse `~/.ggcode/asc-e2e/asc-lib.mjs` for the JWT - override with `ASC_LIB=`. If the upload
step is interrupted, finish it with `node scripts/review-host/asc-att-upload.mjs <attachmentId> <zip> <versionId>`.)
It PATCHes the review-detail notes, soft-deletes the old
attachment, reserves + uploads the new zip and waits for `assetDeliveryState=COMPLETE`; the submission
itself is untouched. Raw-API pitfalls seen on 2027-01-02: `sort` is rejected on `reviewSubmissions`,
`removed` is not a selectable attachment field, `requestHeaders` is an **array of `{name,value}`**
(not an object), and the upload must be committed with `PATCH {uploaded: true, sourceFileChecksum: <md5>}`
(as fastlane's spaceship does) — the PUT alone returns 200 but leaves the attachment `AWAITING_UPLOAD`.

## Procedure for a new submission

1. (Re)start the host, then read the two `Invite URI:` lines from the service logs.
2. Verify end to end before writing anything into App Store Connect:
   `node scripts/review-host/e2e-check.mjs "<invite uri>" "Reply with exactly: PONG"` — it must print
   `assistant_message "PONG"`. Do this for both invites.
3. Build the review attachment (two invites as text + QR PNG, zipped) and point
   `DELIVER_APP_REVIEW_ATTACHMENT_FILE` at it; put the same URIs in
   `apps/privateclaw_app/macos/fastlane/metadata/review_information/notes.txt` (≤ 4000 chars).
4. `fastlane mac upload_build` (pkg + metadata + attachment), wait for the build to process, then
   `fastlane mac upload_release`.

## Teardown

Delete the Railway project `privateclaw-review-host` (or just the service). The relay sessions expire by
themselves when the host is gone. Do this once the version is approved and released - the gateway key
lives in the service variables, so the project should not outlive the review.

If the submission is **rejected**, do not create a new review submission: resolve the items on the
existing `UNRESOLVED_ISSUES` submission (`reviewSubmissionItems_updateInstance {resolved:true}`) and
re-submit that same submission. A 409 "Version is not ready" means the version item is not yet
`READY_FOR_REVIEW`, not that Resolution Center needs a reply.

## Gotcha learned on 2027-01-01

The relay registers the app's message listener only after `attachApp` finishes and sends
`relay:attached`; on the production relay that takes 3–5 s (cross-region Redis round trips). Any app
frame sent before `relay:attached` is dropped silently — a headless test client must wait for it
(`e2e-check.mjs` does). Symptoms look exactly like "the host never answers".

## Gotcha learned on 2026-01-02: shared LLM quota

The first host used Zhipu's **coding-plan** endpoint (`/api/coding/paas/v4`) with the same account the
ggcode fleet runs on. When the fleet burst (e.g. after an `@all` wake), the bridge got `429 您的账户已达到速率限制`
and — because `openai-compatible-bridge.ts` has **no retry** — surfaced it straight to the app as a
`system_message` error. The relay path was fine (attach, capabilities, participant frames), only the
model reply failed. Fix: run the host on the **pay-as-you-go** endpoint (`/api/paas/v4`, separate quota
pool, GLM-5 still answers `PONG`), keep the key in a service variable, and always confirm with
`e2e-check.mjs` before touching App Store Connect. Doing this as a second service and swapping the
notes/attachment in place avoided any window with dead invites.

A `Relay provider socket disconnected. Retrying in 1000ms.` line is benign on its own: the provider
reconnects with the same `providerId`, and the relay's `attachProvider` re-binds every session from the
store (`listProviderSessions`), so invites survive relay restarts.
