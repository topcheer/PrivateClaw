// End-to-end check for a PrivateClaw session host: join as a (headless) app through the real relay
// using a real invite, send one encrypted user message, and print the assistant reply.
//
// Usage (from the repo root, after `npm run build --workspace @privateclaw/protocol`):
//   node scripts/review-host/e2e-check.mjs "<privateclaw://connect?payload=...>" ["question"]
// Exit 0 = assistant_message received; 2 = timeout (90 s); 3 = session closed by relay; 4 = socket error.
//
// Note: the relay only starts reading app frames after it sends `relay:attached` (on the production
// relay that takes a few seconds because of cross-region Redis round trips), so this client waits for
// `relay:attached` before sending anything. Frames sent earlier are dropped silently.
const { decodeInviteString, encryptPayload, decryptPayload } = await import("@privateclaw/protocol");

const invite = decodeInviteString(process.argv[2] ?? "");
const question =
  process.argv[3] ?? "Hello! In one sentence, what is Hearth Room and can you run commands on a computer?";
const ws = new WebSocket(invite.appWsUrl);
const started = Date.now();

const finish = (code, message) => {
  console.log(message);
  try {
    ws.close();
  } catch {
    // the socket may already be closed; nothing to do
  }
  setTimeout(() => process.exit(code), 200);
};

setTimeout(
  () => finish(2, `TIMEOUT no assistant_message within 90 s (sessionId=${invite.sessionId})`),
  90_000,
);

const send = (payload) =>
  ws.send(
    JSON.stringify({
      type: "app:frame",
      envelope: encryptPayload({ sessionId: invite.sessionId, sessionKey: invite.sessionKey, payload }),
    }),
  );

ws.addEventListener("open", () =>
  console.log(`open ${invite.appWsUrl} groupMode=${invite.groupMode ?? false} expiresAt=${invite.expiresAt}`),
);

ws.addEventListener("message", (event) => {
  const frame = JSON.parse(String(event.data));
  if (frame.type === "relay:attached") {
    send({
      kind: "client_hello",
      appVersion: "e2e-check",
      appId: "e2e-check",
      deviceLabel: "e2e",
      displayName: "E2E check",
      sentAt: new Date().toISOString(),
    });
    setTimeout(
      () =>
        send({
          kind: "user_message",
          text: question,
          clientMessageId: `e2e-${Date.now()}`,
          appId: "e2e-check",
          displayName: "E2E check",
          sentAt: new Date().toISOString(),
        }),
      800,
    );
    return;
  }
  if (frame.type !== "relay:frame") {
    console.log(`[${Date.now() - started}ms] ${frame.type} ${JSON.stringify(frame).slice(0, 200)}`);
    return;
  }
  const payload = decryptPayload({
    sessionId: invite.sessionId,
    sessionKey: invite.sessionKey,
    envelope: frame.envelope,
  });
  const brief =
    payload.kind === "assistant_message" ||
    payload.kind === "server_welcome" ||
    payload.kind === "system_message"
      ? JSON.stringify(payload.text ?? payload.message).slice(0, 300)
      : "";
  console.log(`[${Date.now() - started}ms] ${payload.kind} ${brief}`);
  if (payload.kind === "assistant_message" && !payload.pending) {
    finish(0, "OK assistant_message received");
  }
  if (payload.kind === "session_close") {
    finish(3, `session_close: ${JSON.stringify(payload).slice(0, 200)}`);
  }
});

ws.addEventListener("error", (event) => finish(4, `WS error ${event.message ?? ""}`));
ws.addEventListener("close", (event) => console.log(`closed code=${event.code} reason=${event.reason}`));
