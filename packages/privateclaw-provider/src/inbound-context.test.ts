import assert from "node:assert/strict";
import { afterEach, test } from "node:test";

import {
  buildFinalizedInboundContext,
  resetChannelInboundEventContextBuilderCacheForTests,
  setChannelInboundEventContextBuilderForTests,
} from "./inbound-context.js";
import type {
  OpenClawMsgContextCompat,
  OpenClawPluginRuntimeChannelCompat,
  OpenClawResolvedAgentRouteCompat,
} from "./compat/openclaw.js";

const baseCtx: OpenClawMsgContextCompat = {
  Body: "hello",
  BodyForAgent: "hello",
  RawBody: "hello",
  CommandBody: "hello",
  BodyForCommands: "hello",
  From: "privateclaw:app-1",
  To: "sess-1",
  AccountId: "privateclaw",
  MessageSid: "m-1",
  MessageSidFull: "m-1",
  Timestamp: 1_700_000_000_000,
  ChatType: "direct",
  ConversationLabel: "PrivateClaw",
  SenderId: "app-1",
  SenderName: "App One",
  Provider: "privateclaw",
  Surface: "privateclaw",
  CommandAuthorized: true,
  NativeChannelId: "sess-1",
  OriginatingChannel: "privateclaw",
  OriginatingTo: "sess-1",
  ExplicitDeliverRoute: true,
};

const mainRoute: OpenClawResolvedAgentRouteCompat = {
  agentId: "main",
  sessionKey: "agent:main:main",
  mainSessionKey: "agent:main:main",
};

const subRoute: OpenClawResolvedAgentRouteCompat = {
  agentId: "main",
  sessionKey: "agent:main:sess-1",
  mainSessionKey: "agent:main:main",
};

type Finalize = OpenClawPluginRuntimeChannelCompat["reply"]["finalizeInboundContext"];

function createRuntime(finalize: Finalize): OpenClawPluginRuntimeChannelCompat {
  return {
    reply: {
      finalizeInboundContext: finalize,
      dispatchReplyWithBufferedBlockDispatcher: async () => ({}),
    },
    routing: { resolveAgentRoute: () => mainRoute },
    session: {
      resolveStorePath: () => "/tmp/store.sqlite",
      recordInboundSession: () => {},
      updateLastRoute: () => {},
    },
    updateLastRoute: () => {},
  } as unknown as OpenClawPluginRuntimeChannelCompat;
}

/** Legacy finalize spy: records every call, returns a plausible ctx. */
function legacySpy(): { runtime: OpenClawPluginRuntimeChannelCompat; calls: Array<{ ctx: Record<string, unknown>; opts?: Record<string, unknown> }> } {
  const calls: Array<{ ctx: Record<string, unknown>; opts?: Record<string, unknown> }> = [];
  const runtime = createRuntime((ctx, opts) => {
    calls.push({ ctx, opts });
    return { ...ctx, CommandAuthorized: true } as ReturnType<Finalize>;
  });
  return { runtime, calls };
}

afterEach(() => {
  resetChannelInboundEventContextBuilderCacheForTests();
});

test("modern path: uses the channel-inbound builder and maps route keys", async () => {
  const seen: Array<Record<string, unknown>> = [];
  setChannelInboundEventContextBuilderForTests((params) => {
    seen.push(params as Record<string, unknown>);
    return {
      SessionKey: "agent:main:main",
      BodyForAgent: "hello",
      InboundEventKind: "user_request",
      InboundAccessAuthorized: true,
    };
  });
  const { runtime, calls } = legacySpy();

  const result = await buildFinalizedInboundContext({ runtime, baseCtx, route: mainRoute });

  assert.equal(result.path, "channel-inbound");
  assert.equal(result.builderError, undefined);
  assert.equal(calls.length, 0, "legacy finalize must not run on the modern path");

  // The output ctx merges builder fields over the base ctx.
  assert.equal(result.ctx.SessionKey, "agent:main:main");
  assert.equal(result.ctx.InboundEventKind, "user_request");
  assert.equal(result.ctx.From, "privateclaw:app-1");
  assert.equal(result.ctx.CommandAuthorized, true);

  // Route mapping: resolveAgentRoute's sessionKey/mainSessionKey -> the
  // builder's routeSessionKey/dispatchSessionKey, with no parent for main.
  assert.deepEqual(seen[0]?.route, {
    agentId: "main",
    routeSessionKey: "agent:main:main",
    dispatchSessionKey: "agent:main:main",
  });
  const params = seen[0] as {
    message: Record<string, unknown>;
    conversation: Record<string, unknown>;
    sender: Record<string, unknown>;
    access: { commands: { authorized: boolean } };
    channel: string;
    messageId: string;
  };
  assert.equal(params.message.body, "hello");
  assert.equal(params.message.rawBody, "hello");
  assert.equal(params.message.bodyForAgent, "hello");
  assert.equal(params.conversation.kind, "direct");
  assert.equal(params.conversation.label, "PrivateClaw");
  assert.equal(params.conversation.id, "sess-1");
  assert.equal(params.sender.id, "app-1");
  assert.equal(params.sender.name, "App One");
  assert.equal(params.access.commands.authorized, true);
  assert.equal(params.channel, "privateclaw");
  assert.equal(params.messageId, "m-1");
});

test("modern path: sets parentSessionKey only for non-main routes", async () => {
  const seen: Array<Record<string, unknown>> = [];
  setChannelInboundEventContextBuilderForTests((params) => {
    const p = params as { route: { dispatchSessionKey: string } };
    seen.push(params as Record<string, unknown>);
    return { SessionKey: p.route.dispatchSessionKey };
  });
  const { runtime } = legacySpy();

  await buildFinalizedInboundContext({ runtime, baseCtx, route: subRoute });
  assert.deepEqual(seen[0]?.route, {
    agentId: "main",
    routeSessionKey: "agent:main:main",
    dispatchSessionKey: "agent:main:sess-1",
    parentSessionKey: "agent:main:main",
  });
  assert.equal(seen[0]?.route && "parentSessionKey" in seen[0].route, true);

  seen.length = 0;
  await buildFinalizedInboundContext({ runtime, baseCtx, route: mainRoute });
  assert.equal("parentSessionKey" in (seen[0]?.route as object), false);
});

test("fallback: legacy path when the host has no channel-inbound SDK", async () => {
  // Simulates 2026.4.24 .. 2026.5.7: the resolver cached a miss (null).
  setChannelInboundEventContextBuilderForTests(null);
  const { runtime, calls } = legacySpy();

  const result = await buildFinalizedInboundContext({ runtime, baseCtx, route: subRoute });

  assert.equal(result.path, "legacy-finalize");
  assert.equal(result.builderError, undefined);
  assert.equal(calls.length, 1);
  const { ctx, opts } = calls[0]!;
  // Legacy behavior is preserved verbatim: SessionKey from route.sessionKey,
  // ParentSessionKey only when it differs from the main session.
  assert.equal(ctx.SessionKey, "agent:main:sess-1");
  assert.equal(ctx.ParentSessionKey, "agent:main:main");
  assert.equal(ctx.Body, "hello");
  assert.deepEqual(opts, {
    forceBodyForAgent: true,
    forceBodyForCommands: true,
    forceChatType: true,
    forceConversationLabel: true,
  });
});

test("fallback: legacy path when the modern builder throws", async () => {
  setChannelInboundEventContextBuilderForTests(() => {
    throw new Error("host builder exploded");
  });
  const { runtime, calls } = legacySpy();

  const result = await buildFinalizedInboundContext({ runtime, baseCtx, route: mainRoute });

  assert.equal(result.path, "legacy-finalize-after-builder-error");
  assert.equal(result.builderError, "host builder exploded");
  assert.equal(calls.length, 1);
  assert.equal(result.ctx.SessionKey, "agent:main:main");
});

test("fallback: rejects builder output without SessionKey", async () => {
  setChannelInboundEventContextBuilderForTests(() => ({ BodyForAgent: "hello" }));
  const { runtime } = legacySpy();

  const result = await buildFinalizedInboundContext({ runtime, baseCtx, route: mainRoute });

  assert.equal(result.path, "legacy-finalize-after-builder-error");
  assert.match(result.builderError ?? "", /without SessionKey/);
  assert.equal(result.ctx.SessionKey, "agent:main:main");
});
