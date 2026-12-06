import assert from "node:assert/strict";
import test from "node:test";
import {
  buildPrivateClawSetupPlan,
  detectLocalOpenClawStatus,
  EFFECTIVELY_PERMANENT_SESSION_TTL_MS,
  parseOpenClawHostVersion,
  parsePrivateClawSessionDurationPreset,
  renderPrivateClawSetupGuidance,
  resolveOpenClawInstallFlagsFromVersion,
  isOpenClawHostSupportedForInstall,
  resolveOpenClawNpmSourcePrefixFromVersion,
  resolvePrivateClawSetupSelection,
  runPrivateClawSetup,
} from "./setup.js";

test("detectLocalOpenClawStatus uses the privateclaw help probe to confirm command availability", async () => {
  const status = await detectLocalOpenClawStatus(async (_command, args) => {
    if (args.length === 1 && args[0] === "--version") {
      return {
        stdout: "OpenClaw 2026.3.22\n",
        stderr: "",
        combined: "OpenClaw 2026.3.22\n",
      };
    }
    if (
      args[0] === "privateclaw" &&
      args[1] === "pair" &&
      args[2] === "--help"
    ) {
      return {
        stdout: "Usage: openclaw privateclaw pair [options]\n",
        stderr: "",
        combined: "Usage: openclaw privateclaw pair [options]\n",
      };
    }
    if (args[0] === "plugins" && args[1] === "info" && args[2] === "privateclaw") {
      throw new Error("Plugin not found");
    }
    throw new Error(`Unexpected command args: ${args.join(" ")}`);
  });

  assert.deepEqual(status, {
    openClawAvailable: true,
    privateClawCommandAvailable: true,
    privateClawPluginPresent: false,
    openClawVersion: "2026.3.22",
  });
});

test("detectLocalOpenClawStatus does not trust commands-list mentions when the privateclaw help probe fails", async () => {
  const status = await detectLocalOpenClawStatus(async (_command, args) => {
    if (args.length === 1 && args[0] === "--version") {
      return {
        stdout: "OpenClaw 2026.3.22\n",
        stderr: "",
        combined: "OpenClaw 2026.3.22\n",
      };
    }
    if (
      args[0] === "privateclaw" &&
      args[1] === "pair" &&
      args[2] === "--help"
    ) {
      throw new Error(
        "Command `openclaw privateclaw pair --help` exited with code 1: error: unknown command 'privateclaw'",
      );
    }
    if (args[0] === "plugins" && args[1] === "info" && args[2] === "privateclaw") {
      throw new Error("Plugin not found");
    }
    throw new Error(`Unexpected command args: ${args.join(" ")}`);
  });

  assert.deepEqual(status, {
    openClawAvailable: true,
    privateClawCommandAvailable: false,
    privateClawPluginPresent: false,
    openClawVersion: "2026.3.22",
  });
});

test("detectLocalOpenClawStatus does not trust generic root help output for unknown commands", async () => {
  const status = await detectLocalOpenClawStatus(async (_command, args) => {
    if (args.length === 1 && args[0] === "--version") {
      return {
        stdout: "OpenClaw 2026.3.22\n",
        stderr: "",
        combined: "OpenClaw 2026.3.22\n",
      };
    }
    if (
      args[0] === "privateclaw" &&
      args[1] === "pair" &&
      args[2] === "--help"
    ) {
      return {
        stdout: "Usage: openclaw [options] [command]\nCommands:\n  help  Display help for command\n",
        stderr: "",
        combined:
          "Usage: openclaw [options] [command]\nCommands:\n  help  Display help for command\n",
      };
    }
    if (args[0] === "plugins" && args[1] === "info" && args[2] === "privateclaw") {
      throw new Error("Plugin not found");
    }
    throw new Error(`Unexpected command args: ${args.join(" ")}`);
  });

  assert.deepEqual(status, {
    openClawAvailable: true,
    privateClawCommandAvailable: false,
    privateClawPluginPresent: false,
    openClawVersion: "2026.3.22",
  });
});

test("parsePrivateClawSessionDurationPreset supports the permanent preset", () => {
  const preset = parsePrivateClawSessionDurationPreset("permanent");
  assert.equal(preset.ttlMs, EFFECTIVELY_PERMANENT_SESSION_TTL_MS);
  assert.match(preset.label, /Permanent/);
});

test("parseOpenClawHostVersion extracts calendar versions from --version output", () => {
  assert.equal(
    parseOpenClawHostVersion("OpenClaw 2026.10.9 (8b18b55)\n"),
    "2026.10.9",
  );
  assert.equal(parseOpenClawHostVersion("OpenClaw 2026.3.22"), "2026.3.22");
  assert.equal(
    parseOpenClawHostVersion("OpenClaw 2026.10.10-beta.5"),
    "2026.10.10-beta.5",
  );
  assert.equal(parseOpenClawHostVersion("something else"), undefined);
});

test("resolveOpenClawInstallFlagsFromVersion always returns the modern flags (no legacy branch)", () => {
  // There is no installable legacy branch: --dangerously-force-unsafe-install is
  // a no-op everywhere and --accept-capabilities is rejected before 2026.8.1,
  // so pre-2026.8 hosts are gated by isOpenClawHostSupportedForInstall instead.
  for (const version of [
    "2026.11.6",
    "2026.10.9",
    "2026.8.1",
    "2026.4.24",
    "2026.3.31",
    "2026.3.22",
    undefined,
    "garbage",
  ]) {
    assert.deepEqual(resolveOpenClawInstallFlagsFromVersion(version), [
      "--force",
      "--accept-capabilities",
    ]);
  }
});

test("isOpenClawHostSupportedForInstall gates at OpenClaw 2026.8.1", () => {
  // Measured on real binaries: --accept-capabilities is rejected through 7.35.
  assert.equal(isOpenClawHostSupportedForInstall("2026.8.1"), true);
  assert.equal(isOpenClawHostSupportedForInstall("2026.12.3"), true);
  assert.equal(isOpenClawHostSupportedForInstall("2027.1.2"), true);
  assert.equal(isOpenClawHostSupportedForInstall("2026.7.35"), false);
  assert.equal(isOpenClawHostSupportedForInstall("2026.7.1"), false);
  assert.equal(isOpenClawHostSupportedForInstall("2026.4.24"), false);
  assert.equal(isOpenClawHostSupportedForInstall("2026.3.22"), false);
  // An undetectable version must not block setup.
  assert.equal(isOpenClawHostSupportedForInstall(undefined), true);
  assert.equal(isOpenClawHostSupportedForInstall("garbage"), true);
});

test("buildPrivateClawSetupPlan uses modern install flags on OpenClaw 2026.10+ hosts", () => {
  const plan = buildPrivateClawSetupPlan({
    packageSpec: "@privateclaw/privateclaw@0.1.26",
    packageRoot: "/tmp/privateclaw-package",
    status: {
      openClawAvailable: false,
      privateClawCommandAvailable: false,
      openClawVersion: "2026.10.9",
    },
    selection: {
      groupMode: true,
      ttlMs: 2 * 60 * 60 * 1000,
      durationLabel: "2 小时 / 2 hours",
    },
  });

  const guidance = renderPrivateClawSetupGuidance(plan);
  assert.match(
    guidance,
    /openclaw plugins install --force --accept-capabilities \/tmp\/privateclaw-package/,
  );
  assert.match(
    guidance,
    /openclaw plugins install --force --accept-capabilities npm:@privateclaw\/privateclaw@0\.1\.26/,
  );
  assert.doesNotMatch(guidance, /dangerously-force-unsafe-install/u);
});

test("resolveOpenClawNpmSourcePrefixFromVersion gates the npm: prefix at OpenClaw 2026.4", () => {
  assert.equal(resolveOpenClawNpmSourcePrefixFromVersion("2026.11.6"), "npm:");
  assert.equal(resolveOpenClawNpmSourcePrefixFromVersion("2027.1.2"), "npm:");
  assert.equal(resolveOpenClawNpmSourcePrefixFromVersion("2026.10.33"), "npm:");
  assert.equal(resolveOpenClawNpmSourcePrefixFromVersion("2026.4.24"), "npm:");
  assert.equal(resolveOpenClawNpmSourcePrefixFromVersion("2026.3.31"), "");
  assert.equal(resolveOpenClawNpmSourcePrefixFromVersion("2026.3.22"), "");
  assert.equal(resolveOpenClawNpmSourcePrefixFromVersion(undefined), "");
  assert.equal(resolveOpenClawNpmSourcePrefixFromVersion("garbage"), "");
});

test("buildPrivateClawSetupPlan prefixes the registry spec with npm: on OpenClaw 2026.11+ hosts", () => {
  const plan = buildPrivateClawSetupPlan({
    packageSpec: "@privateclaw/privateclaw@0.1.26",
    packageRoot: "/tmp/privateclaw-package",
    status: {
      openClawAvailable: false,
      privateClawCommandAvailable: false,
      openClawVersion: "2026.11.6",
    },
    selection: {
      groupMode: true,
      ttlMs: 2 * 60 * 60 * 1000,
      durationLabel: "2 小时 / 2 hours",
    },
  });

  const guidance = renderPrivateClawSetupGuidance(plan);
  assert.match(
    guidance,
    /openclaw plugins install --force --accept-capabilities npm:@privateclaw\/privateclaw@0\.1\.26/,
  );
  assert.match(
    guidance,
    /openclaw plugins install --force --accept-capabilities \/tmp\/privateclaw-package/,
  );
});

test("resolvePrivateClawSetupSelection prompts for missing mode and duration", async () => {
  const prompts: string[] = [];
  const selection = await resolvePrivateClawSetupSelection({
    promptForChoice: async (question, _choices, defaultValue) => {
      prompts.push(question);
      if (question.includes("session type")) {
        return "group";
      }
      assert.equal(defaultValue, "24h");
      return "1w";
    },
  });

  assert.equal(selection.groupMode, true);
  assert.equal(selection.ttlMs, 7 * 24 * 60 * 60 * 1000);
  assert.match(selection.durationLabel, /1 week/);
  assert.equal(prompts.length, 2);
});

test("buildPrivateClawSetupPlan prints manual OpenClaw commands when openclaw is unavailable", () => {
  const plan = buildPrivateClawSetupPlan({
    packageSpec: "@privateclaw/privateclaw@0.1.26",
    packageRoot: "/tmp/privateclaw-package",
    status: {
      openClawAvailable: false,
      privateClawCommandAvailable: false,
    },
    selection: {
      groupMode: true,
      ttlMs: 2 * 60 * 60 * 1000,
      durationLabel: "2 小时 / 2 hours",
    },
    relayBaseUrl: "https://relay.example.com",
    label: "hello",
    openInBrowser: true,
  });

  assert.equal(plan.localOpenClaw, false);
  assert.equal(plan.manualSteps.length, 7);
  assert.match(
    renderPrivateClawSetupGuidance(plan),
    /openclaw plugins install --force --accept-capabilities \/tmp\/privateclaw-package/,
  );
  assert.match(
    renderPrivateClawSetupGuidance(plan),
    /openclaw plugins install --force --accept-capabilities @privateclaw\/privateclaw@0\.1\.26/,
  );
  assert.doesNotMatch(renderPrivateClawSetupGuidance(plan), /npm pack/u);
  assert.match(renderPrivateClawSetupGuidance(plan), /GitHub Releases/i);
  assert.equal(
    plan.pairingCommand.display,
    "openclaw privateclaw pair --ttl-ms 7200000 --group --label hello --relay https://relay.example.com --open",
  );
});

test("runPrivateClawSetup installs, enables, restarts, then starts pairing", async () => {
  const executed: string[] = [];
  const pairings: string[] = [];
  const logs: string[] = [];
  let detectCalls = 0;

  await runPrivateClawSetup({
    packageSpec: "@privateclaw/privateclaw@0.1.26",
    packageRoot: "/tmp/privateclaw-package",
    selection: {
      groupMode: true,
      ttlMs: 8 * 60 * 60 * 1000,
      durationLabel: "8 小时 / 8 hours",
    },
    relayBaseUrl: "https://relay.example.com",
    label: "demo",
    verbose: true,
    onLog: (line) => {
      logs.push(line);
    },
    detectLocalOpenClawStatus: async () => {
      detectCalls += 1;
      if (detectCalls === 1) {
        return {
          openClawAvailable: true,
          privateClawCommandAvailable: false,
          privateClawPluginPresent: false,
        };
      }
      return {
        openClawAvailable: true,
        privateClawCommandAvailable: true,
        privateClawPluginPresent: true,
      };
    },
    runStep: async (step) => {
      executed.push(step.display);
    },
    runPairingCommand: async (step) => {
      pairings.push(step.display);
      return {
        stdout: "",
        stderr: "",
        combined: "",
      };
    },
    verificationTimeoutMs: 10,
    verificationPollMs: 0,
  });

  assert.deepEqual(executed, [
    "openclaw plugins install --force --accept-capabilities /tmp/privateclaw-package",
    "openclaw plugins enable privateclaw",
    "openclaw gateway restart",
  ]);
  assert.deepEqual(pairings, [
    "openclaw privateclaw pair --ttl-ms 28800000 --group --label demo --relay https://relay.example.com --verbose",
  ]);
  assert.match(logs.join("\n"), /Verified command availability/);
  assert.match(logs.join("\n"), /GitHub Releases/i);
});

test("runPrivateClawSetup propagates OPENCLAW_STATE_DIR and OPENCLAW_CONFIG_PATH when configPath is provided", async () => {
  const executed: string[] = [];
  const stepEnvs: Array<NodeJS.ProcessEnv | undefined> = [];
  const pairingEnvs: Array<NodeJS.ProcessEnv | undefined> = [];
  let detectCalls = 0;

  await runPrivateClawSetup({
    packageSpec: "@privateclaw/privateclaw@0.1.26",
    packageRoot: "/tmp/privateclaw-package",
    configPath: "/tmp/openclaw-test/openclaw.json",
    selection: {
      groupMode: false,
      ttlMs: 30 * 60 * 1000,
      durationLabel: "30 分钟 / 30 minutes",
    },
    detectLocalOpenClawStatus: async () => {
      detectCalls += 1;
      if (detectCalls === 1) {
        return {
          openClawAvailable: true,
          privateClawCommandAvailable: false,
          privateClawPluginPresent: false,
        };
      }
      return {
        openClawAvailable: true,
        privateClawCommandAvailable: true,
        privateClawPluginPresent: true,
      };
    },
    runStep: async (step) => {
      executed.push(step.display);
      stepEnvs.push(step.env);
    },
    runPairingCommand: async (step) => {
      pairingEnvs.push(step.env);
      return {
        stdout: "",
        stderr: "",
        combined: "",
      };
    },
    verificationTimeoutMs: 10,
    verificationPollMs: 0,
  });

  assert.equal(
    executed[0],
    "OPENCLAW_STATE_DIR=/tmp/openclaw-test OPENCLAW_CONFIG_PATH=/tmp/openclaw-test/openclaw.json openclaw plugins install --force --accept-capabilities /tmp/privateclaw-package",
  );
  assert.deepEqual(executed, [
    "OPENCLAW_STATE_DIR=/tmp/openclaw-test OPENCLAW_CONFIG_PATH=/tmp/openclaw-test/openclaw.json openclaw plugins install --force --accept-capabilities /tmp/privateclaw-package",
    "OPENCLAW_STATE_DIR=/tmp/openclaw-test OPENCLAW_CONFIG_PATH=/tmp/openclaw-test/openclaw.json openclaw plugins enable privateclaw",
    "OPENCLAW_STATE_DIR=/tmp/openclaw-test OPENCLAW_CONFIG_PATH=/tmp/openclaw-test/openclaw.json openclaw config set gateway.mode local",
  ]);
  assert.equal(stepEnvs[0]?.OPENCLAW_STATE_DIR, "/tmp/openclaw-test");
  assert.equal(
    stepEnvs[0]?.OPENCLAW_CONFIG_PATH,
    "/tmp/openclaw-test/openclaw.json",
  );
  assert.equal(pairingEnvs[0]?.OPENCLAW_STATE_DIR, "/tmp/openclaw-test");
  assert.equal(
    pairingEnvs[0]?.OPENCLAW_CONFIG_PATH,
    "/tmp/openclaw-test/openclaw.json",
  );
});

test("buildPrivateClawSetupPlan uses gateway run guidance instead of restart when configPath is provided", () => {
  const plan = buildPrivateClawSetupPlan({
    packageSpec: "@privateclaw/privateclaw@0.1.26",
    packageRoot: "/tmp/privateclaw-package",
    configPath: "/tmp/openclaw-test/openclaw.json",
    status: {
      openClawAvailable: true,
      privateClawCommandAvailable: false,
      privateClawPluginPresent: false,
    },
    selection: {
      groupMode: false,
      ttlMs: 30 * 60 * 1000,
      durationLabel: "30 分钟 / 30 minutes",
    },
  });

  assert.deepEqual(
    plan.automaticSteps.map((step) => step.display),
    [
      "OPENCLAW_STATE_DIR=/tmp/openclaw-test OPENCLAW_CONFIG_PATH=/tmp/openclaw-test/openclaw.json openclaw plugins install --force --accept-capabilities /tmp/privateclaw-package",
      "OPENCLAW_STATE_DIR=/tmp/openclaw-test OPENCLAW_CONFIG_PATH=/tmp/openclaw-test/openclaw.json openclaw plugins enable privateclaw",
      "OPENCLAW_STATE_DIR=/tmp/openclaw-test OPENCLAW_CONFIG_PATH=/tmp/openclaw-test/openclaw.json openclaw config set gateway.mode local",
    ],
  );
  assert.match(
    renderPrivateClawSetupGuidance(plan),
    /OPENCLAW_STATE_DIR=\/tmp\/openclaw-test OPENCLAW_CONFIG_PATH=\/tmp\/openclaw-test\/openclaw\.json openclaw gateway run/,
  );
  assert.doesNotMatch(renderPrivateClawSetupGuidance(plan), /openclaw gateway restart/u);
});

test("runPrivateClawSetup prints guidance and fails when openclaw is unavailable locally", async () => {
  const logs: string[] = [];

  await assert.rejects(
    runPrivateClawSetup({
      selection: {
        groupMode: false,
        ttlMs: 30 * 60 * 1000,
        durationLabel: "30 分钟 / 30 minutes",
      },
      onLog: (line) => {
        logs.push(line);
      },
      detectLocalOpenClawStatus: async () => ({
        openClawAvailable: false,
        privateClawCommandAvailable: false,
      }),
    }),
    /cannot be installed automatically/i,
  );

  assert.match(logs.join("\n"), /Run these commands on the machine where OpenClaw is installed/i);
  assert.match(logs.join("\n"), /GitHub Releases/i);
});

test("runPrivateClawSetup refuses hosts older than 2026.8.1 before running any install step", async () => {
  const logs: string[] = [];
  const ranSteps: string[] = [];

  await assert.rejects(
    runPrivateClawSetup({
      selection: {
        groupMode: false,
        ttlMs: 30 * 60 * 1000,
        durationLabel: "30 分钟 / 30 minutes",
      },
      onLog: (line) => {
        logs.push(line);
      },
      runStep: async (step) => {
        ranSteps.push(step.display);
      },
      detectLocalOpenClawStatus: async () => ({
        openClawAvailable: true,
        privateClawCommandAvailable: false,
        openClawVersion: "2026.4.24",
      }),
    }),
    /too old/i,
  );

  // The upgrade hint names both the detected and the required version.
  assert.match(logs.join("\n"), /2026\.4\.24/u);
  assert.match(logs.join("\n"), /2026\.8\.1/u);
  // And nothing was installed / updated / enabled.
  assert.deepEqual(ranSteps, []);
});
