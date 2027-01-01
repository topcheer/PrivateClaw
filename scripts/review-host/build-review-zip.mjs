// Build the App Review pairing attachment: two invites as text + QR PNG, zipped.
//
// Usage (from the repo root; needs the one-off `qrcode` package, e.g. `npm i --no-save qrcode`):
//   APP_VERSION=0.1.22 node scripts/review-host/build-review-zip.mjs "<direct invite>" "<group invite>" /tmp/hearth-app-review-pairing.zip
// Upload the zip with fastlane (`DELIVER_APP_REVIEW_ATTACHMENT_FILE`) and mention its file names in
// apps/privateclaw_app/macos/fastlane/metadata/review_information/notes.txt.
import { writeFileSync, rmSync, mkdtempSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { decodeInviteString } from "@privateclaw/protocol";
import { toFile as qrToFile } from "qrcode";

const [directUri, groupUri, outZip] = process.argv.slice(2);
if (!directUri || !groupUri || !outZip) {
  throw new Error("usage: node build-review-zip.mjs <direct invite> <group invite> <out.zip>");
}
const direct = decodeInviteString(directUri);
const group = decodeInviteString(groupUri);

const dir = mkdtempSync(join(tmpdir(), "hearth-review-pairing-"));
const version = process.env.APP_VERSION ?? "";
writeFileSync(
  join(dir, "README.txt"),
  `Hearth Room ${version} App Review pairing invites

Two ready-to-use invites for PrivateClaw / Hearth Room. Each is provided as text and as a QR image:
- direct-pairing.txt / direct-pairing-qr.png : one-to-one room (the default flow). Valid until ${direct.expiresAt.slice(0, 10)}.
- group-pairing.txt / group-pairing-qr.png   : group room; join it from two devices to see shared-room behaviour. Valid until ${group.expiresAt.slice(0, 10)}.

In the Mac app: open the QR image on another screen and scan it with the pairing camera, or paste the
invite text into the invite field and press Join. The rooms are hosted on an isolated, sandboxed Linux
container running a GLM assistant behind PrivateClaw's OpenAI-compatible bridge. It has no tools and no
access to any computer, file or network beyond answering your messages.
`,
);
for (const [name, uri] of [
  ["direct-pairing", directUri],
  ["group-pairing", groupUri],
]) {
  writeFileSync(join(dir, `${name}.txt`), `${uri}\n`);
  await qrToFile(join(dir, `${name}-qr.png`), uri, { width: 1024, margin: 2, errorCorrectionLevel: "M" });
}
rmSync(outZip, { force: true });
execFileSync("zip", ["-q", "-r", outZip, "."], { cwd: dir });
console.log(`wrote ${outZip} (sources in ${dir})`);
