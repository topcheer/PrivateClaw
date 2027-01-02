# App Review host for Hearth Room (PrivateClaw macOS)

Temporary session host for App Store reviewers: a container that runs two `privateclaw-provider pair`
sessions (one-to-one + group) against the production relay, with an OpenAI-compatible GLM assistant
behind the bridge and **no tools**. Created for the 0.1.22 resubmission (2027-01-01); delete it when
the review is over.

## Where it runs (Railway)

| Item | Value |
|---|---|
| Workspace / project | topcheer's Projects → `privateclaw-review-host` (`697444bd-debe-4e40-bdd9-1be6d9fc8a50`, env `production` `81949b29-ad44-4a21-8356-3f1b36e9b152`) |
| Service | `hearth-review-host` (`ecf55d2d-1073-4cf5-8c1c-844f1267e1a6`), image `node:22-bookworm-slim`, us-west2 ×1 |
| Start command | `npm i -g @privateclaw/privateclaw@0.1.62`, then two `privateclaw-provider pair --foreground --ttl-ms 604800000` (direct + `--group`), `OPENCLAW_STATE_DIR=/data/openclaw-state` |
| Bridge env (exported in the start command) | `PRIVATECLAW_BRIDGE_MODE=openai-compatible`, `PRIVATECLAW_GATEWAY_CHAT_COMPLETIONS_URL=https://open.bigmodel.cn/api/coding/paas/v4/chat/completions`, `PRIVATECLAW_GATEWAY_MODEL=glm-5`, `PRIVATECLAW_GATEWAY_API_KEY=<owner's Zhipu key>`, `PRIVATECLAW_GATEWAY_SYSTEM_PROMPT=<review persona>` |
| Secret hygiene | The API key sits in the start command only because the Railway MCP was believed to have no variable tool. It does (`mcp__railway__set-variables` / `list-variables`) — for the next host put `PRIVATECLAW_GATEWAY_API_KEY` in a service variable (masked in the console) and keep the start command key-free. Any variable/start-command change redeploys the service → new sessions.
| Relay | default production `https://relay.privateclaw.us` |
| Sessions | created at container start, valid 7 days; invite URIs are in the service logs (`Invite URI:` lines) |

A container restart creates **new** sessions, so the review notes must be updated whenever the host is
restarted/redeployed. There is no volume: the QR PNGs the provider writes live only inside the container.

Check whether it restarted while a review is in flight (read-only, Railway MCP `railql-query` on the
project/environment above — there is no plain `logs` tool):

```
logs{service="hearth-review-host" message:session_created}     # startDate = last check
```

Any `session_created` row newer than the boot that produced the invites in App Store Connect means the
invites are dead: redo steps 1–4 and update the notes + attachment on the **same** review submission.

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
themselves when the host is gone. Do this once the version is approved and released — the start command
still contains the gateway key, so the project should not outlive the review.

If the submission is **rejected**, do not create a new review submission: resolve the items on the
existing `UNRESOLVED_ISSUES` submission (`reviewSubmissionItems_updateInstance {resolved:true}`) and
re-submit that same submission. A 409 "Version is not ready" means the version item is not yet
`READY_FOR_REVIEW`, not that Resolution Center needs a reply.

## Gotcha learned on 2027-01-01

The relay registers the app's message listener only after `attachApp` finishes and sends
`relay:attached`; on the production relay that takes 3–5 s (cross-region Redis round trips). Any app
frame sent before `relay:attached` is dropped silently — a headless test client must wait for it
(`e2e-check.mjs` does). Symptoms look exactly like "the host never answers".
