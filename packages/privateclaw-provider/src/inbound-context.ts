/**
 * Builds the finalized inbound MsgContext for a PrivateClaw app message on the
 * OpenClaw host runtime.
 *
 * Two host generations exist:
 *
 * - >= 2026.6.1 exposes `buildChannelInboundEventContext` from
 *   `openclaw/plugin-sdk/channel-inbound`. This is the canonical path: it
 *   carries inbound event metadata into reply dispatch. The legacy
 *   `runtime.reply.finalizeInboundContext` is marked `@deprecated` on these
 *   hosts (the marker appeared in 2026.7.1).
 * - Hosts before 2026.6.1 (e.g. 2026.4.24 .. 2026.5.7) only expose
 *   `runtime.reply.finalizeInboundContext`, which is NOT deprecated there, so
 *   they take the legacy path. The installable floor is >=2026.8.1 (see
 *   MIN_OPENCLAW_HOST_FOR_INSTALL in setup.ts): those hosts can no longer install
 *   this plugin fresh, so this branch only matters for hosts that already had
 *   the plugin before the capability-consent gate existed.
 *
 * The modern path is resolved by a runtime dynamic import (never a static
 * `openclaw` import, which would break plugin loading on hosts that lack the
 * subpath export). Import failures mean "host too old" and fall back.
 */

import type {
  OpenClawFinalizedMsgContextCompat,
  OpenClawMsgContextCompat,
  OpenClawPluginRuntimeChannelCompat,
  OpenClawResolvedAgentRouteCompat,
} from "./compat/openclaw.js";

const CHANNEL_INBOUND_SDK_SPECIFIER = "openclaw/plugin-sdk/channel-inbound";

/** Params shape accepted by every host >= 2026.6.1 (verified 6.1 .. 12.3). */
interface BuildChannelInboundEventContextParamsCompat {
  message: {
    body: string;
    rawBody?: string;
    bodyForAgent?: string;
    commandBody?: string;
    inboundEventKind?: string;
  };
  route: {
    agentId: string;
    routeSessionKey: string;
    dispatchSessionKey: string;
    parentSessionKey?: string;
    accountId?: string;
  };
  conversation: {
    kind: "direct" | "group" | "channel" | "thread" | string;
    id: string;
    label: string;
    nativeChannelId?: string;
  };
  sender: {
    id: string;
    name: string;
  };
  reply: {
    to: string;
    replyToId?: string;
    originatingTo?: string;
    nativeChannelId?: string;
  };
  access: {
    commands?: { authorized?: boolean };
  };
  from: string;
  channel: string;
  provider?: string;
  surface?: string;
  accountId?: string;
  messageId: string;
  messageIdFull: string;
  timestamp: number;
}

type BuildChannelInboundEventContextCompat = (
  params: BuildChannelInboundEventContextParamsCompat,
) => Record<string, unknown>;

export type InboundContextPath =
  | "channel-inbound"
  | "legacy-finalize"
  | "legacy-finalize-after-builder-error";

export interface BuiltInboundContext {
  ctx: OpenClawFinalizedMsgContextCompat;
  path: InboundContextPath;
  /** Set when the modern builder threw and we fell back to the legacy path. */
  builderError?: string;
}

export type BuildInboundContextCompat = (params: {
  runtime: OpenClawPluginRuntimeChannelCompat;
  baseCtx: OpenClawMsgContextCompat;
  route: OpenClawResolvedAgentRouteCompat;
}) => Promise<BuiltInboundContext>;

interface LoadedChannelInboundSdk {
  buildChannelInboundEventContext?: unknown;
}

let cachedChannelInboundBuilder:
  | BuildChannelInboundEventContextCompat
  | null
  | undefined;

/**
 * Resolve `buildChannelInboundEventContext` from the host that is running this
 * plugin. The peer `openclaw` package is resolved from the plugin's own
 * location, so this always targets the host that loaded us. Returns `null` on
 * hosts that do not export the SDK subpath (before 2026.6.1) or when the
 * export is missing; the caller then uses the legacy path.
 */
export async function resolveChannelInboundEventContextBuilder(): Promise<BuildChannelInboundEventContextCompat | null> {
  if (cachedChannelInboundBuilder !== undefined) {
    return cachedChannelInboundBuilder;
  }
  let loaded: LoadedChannelInboundSdk;
  try {
    loaded = (await import(
      /* @vite-ignore */ CHANNEL_INBOUND_SDK_SPECIFIER
    )) as LoadedChannelInboundSdk;
  } catch {
    // ERR_PACKAGE_PATH_NOT_EXPORTED / ERR_MODULE_NOT_FOUND: host is older than
    // 2026.6.1. Remember the miss so we do not retry on every message.
    cachedChannelInboundBuilder = null;
    return null;
  }
  const candidate = loaded?.buildChannelInboundEventContext;
  if (typeof candidate !== "function") {
    cachedChannelInboundBuilder = null;
    return null;
  }
  cachedChannelInboundBuilder = candidate as BuildChannelInboundEventContextCompat;
  return cachedChannelInboundBuilder;
}

/** Test hook: forget the cached SDK lookup. */
export function resetChannelInboundEventContextBuilderCacheForTests(): void {
  cachedChannelInboundBuilder = undefined;
}

/**
 * Test hook: inject a fake host builder (or `null` to simulate a host without
 * the SDK) so unit tests can drive each path without a real `openclaw` peer.
 * Not used at runtime; production always goes through the dynamic import.
 */
export function setChannelInboundEventContextBuilderForTests(
  builder: BuildChannelInboundEventContextCompat | null,
): void {
  cachedChannelInboundBuilder = builder;
}

/**
 * `resolveAgentRoute` returns `{ agentId, sessionKey, mainSessionKey }`, but
 * `buildChannelInboundEventContext` derives the context `SessionKey` from
 * `route.dispatchSessionKey ?? route.routeSessionKey` and the parent from
 * `route.parentSessionKey`. Passing the route object through unchanged yields
 * `SessionKey: undefined`, so the fields must be mapped explicitly.
 */
function toChannelInboundRoute(route: OpenClawResolvedAgentRouteCompat): BuildChannelInboundEventContextParamsCompat["route"] {
  const isMain = route.mainSessionKey === route.sessionKey;
  return {
    agentId: route.agentId,
    routeSessionKey: route.mainSessionKey,
    dispatchSessionKey: route.sessionKey,
    // Mirror the legacy ParentSessionKey rule: only set when dispatching to a
    // non-main session.
    ...(isMain ? {} : { parentSessionKey: route.mainSessionKey }),
  };
}

function buildChannelInboundParams(
  baseCtx: OpenClawMsgContextCompat,
  route: OpenClawResolvedAgentRouteCompat,
): BuildChannelInboundEventContextParamsCompat {
  const senderId = readStringField(baseCtx, "SenderId") ?? "";
  const senderName = readStringField(baseCtx, "SenderName") ?? "PrivateClaw user";
  const to = readStringField(baseCtx, "To") ?? "";
  const channel =
    readStringField(baseCtx, "Provider") ??
    readStringField(baseCtx, "Surface") ??
    "privateclaw";
  const accountId = readStringField(baseCtx, "AccountId");
  const messageSid = readStringField(baseCtx, "MessageSid") ?? "";
  const messageSidFull = readStringField(baseCtx, "MessageSidFull") ?? messageSid;
  const body = readStringField(baseCtx, "Body") ?? "";
  const rawBody = readStringField(baseCtx, "RawBody") ?? body;
  const bodyForAgent = readStringField(baseCtx, "BodyForAgent") ?? body;
  const commandBody = readStringField(baseCtx, "CommandBody") ?? rawBody;
  const chatType = readStringField(baseCtx, "ChatType") ?? "direct";
  const conversationLabel =
    readStringField(baseCtx, "ConversationLabel") ?? "PrivateClaw";
  const nativeChannelId = readStringField(baseCtx, "NativeChannelId") ?? to;
  const timestamp = readNumberField(baseCtx, "Timestamp") ?? Date.now();
  const replyToId = readStringField(baseCtx, "ReplyToID");

  return {
    message: {
      body,
      rawBody,
      bodyForAgent,
      commandBody,
    },
    route: toChannelInboundRoute(route),
    conversation: {
      kind: chatType,
      id: to,
      label: conversationLabel,
      nativeChannelId,
    },
    sender: {
      id: senderId,
      name: senderName,
    },
    reply: {
      to,
      // Reply threading follows the inbound message id when the host provided
      // one; otherwise the dispatcher falls back to the client message id.
      ...(replyToId ? { replyToId } : {}),
      originatingTo: to,
      nativeChannelId,
    },
    access: {
      // PrivateClaw messages are authorized by the encrypted session itself.
      commands: { authorized: true },
    },
    from: readStringField(baseCtx, "From") ?? "",
    channel,
    provider: channel,
    surface: channel,
    ...(accountId ? { accountId } : {}),
    messageId: messageSid,
    messageIdFull: messageSidFull,
    timestamp,
  };
}

function readStringField(
  ctx: object,
  key: string,
): string | undefined {
  const value = (ctx as Record<string, unknown>)[key];
  return typeof value === "string" && value !== "" ? value : undefined;
}

function readNumberField(
  ctx: object,
  key: string,
): number | undefined {
  const value = (ctx as Record<string, unknown>)[key];
  return typeof value === "number" && Number.isFinite(value) ? value : undefined;
}

/**
 * Finalize the inbound context on the host runtime.
 *
 * Prefers the modern SDK builder (hosts >= 2026.6.1) and falls back to the
 * legacy `finalizeInboundContext` on older hosts or if the modern builder
 * throws. The returned context always carries `SessionKey` / `ParentSessionKey`
 * so the caller can hand it to `recordInboundSession` and the dispatcher.
 */
export const buildFinalizedInboundContext: BuildInboundContextCompat = async ({
  runtime,
  baseCtx,
  route,
}) => {
  const builder = await resolveChannelInboundEventContextBuilder();
  if (builder) {
    try {
      const built = builder(buildChannelInboundParams(baseCtx, route));
      const sessionKey = readStringField(built, "SessionKey");
      if (!sessionKey) {
        throw new Error(
          "buildChannelInboundEventContext returned a context without SessionKey",
        );
      }
      const parentSessionKey = readStringField(built, "ParentSessionKey");
      const ctx = {
        ...baseCtx,
        ...built,
        SessionKey: sessionKey,
        ...(parentSessionKey ? { ParentSessionKey: parentSessionKey } : {}),
      } as OpenClawFinalizedMsgContextCompat;
      return { ctx, path: "channel-inbound" };
    } catch (error) {
      // The host builder is not usable with this message shape; fall back to
      // the legacy path and report why.
      return {
        ctx: finalizeViaLegacy(runtime, baseCtx, route),
        path: "legacy-finalize-after-builder-error",
        builderError: formatError(error),
      };
    }
  }
  return {
    ctx: finalizeViaLegacy(runtime, baseCtx, route),
    path: "legacy-finalize",
  };
};

function finalizeViaLegacy(
  runtime: OpenClawPluginRuntimeChannelCompat,
  baseCtx: OpenClawMsgContextCompat,
  route: OpenClawResolvedAgentRouteCompat,
): OpenClawFinalizedMsgContextCompat {
  return runtime.reply.finalizeInboundContext(
    {
      ...baseCtx,
      SessionKey: route.sessionKey,
      ...(route.mainSessionKey !== route.sessionKey
        ? { ParentSessionKey: route.mainSessionKey }
        : {}),
    },
    {
      forceBodyForAgent: true,
      forceBodyForCommands: true,
      forceChatType: true,
      forceConversationLabel: true,
    },
  );
}

function formatError(error: unknown): string {
  return error instanceof Error ? error.message : String(error);
}
