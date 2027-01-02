// Update App Review notes + pairing attachment on the Hearth Room 0.1.22 version while its
// submission is WAITING_FOR_REVIEW - API only (fastlane deliver would reject the submission).
// Usage:
//   node asc-review-update.mjs <appStoreVersionId> <notes.txt> <attachment.zip> [--apply]
// Needs APP_STORE_CONNECT_ISSUER_ID / KEY_ID / P8_FILE in env (uses the shared asc-lib for the JWT).
// Prints no credentials; invite payloads are redacted from any notes excerpt.
import fs from "node:fs";
import crypto from "node:crypto";
import os from "node:os";
import path from "node:path";
const { api } = await import(process.env.ASC_LIB ?? path.join(os.homedir(), ".ggcode", "asc-e2e", "asc-lib.mjs"));

const [versionId, notesPath, zipPath, flag] = process.argv.slice(2);
if (!versionId || !notesPath || !zipPath) {
  throw new Error("usage: asc-review-update.mjs <versionId> <notes.txt> <zip> [--apply]");
}
const apply = flag === "--apply";
const redact = (s) => String(s).replace(/payload=[A-Za-z0-9_=-]+/g, "payload=<redacted>");
const notes = fs.readFileSync(notesPath, "utf8");
if (notes.length > 4000) throw new Error(`notes too long: ${notes.length} > 4000`);
const zip = fs.readFileSync(zipPath);
console.log(`notes ${notes.length} chars; zip ${zip.length} bytes (${zipPath.split("/").pop()})`);

// 1. review detail for the version
const d = await api("GET", `/v1/appStoreVersions/${versionId}/appStoreReviewDetail?fields[appStoreReviewDetails]=notes&include=appStoreReviewAttachments&fields[appStoreReviewAttachments]=fileName,fileSize,assetDeliveryState`);
if (!d.ok) { console.log("detail GET ->", d.status, redact(d.text).slice(0, 300)); process.exit(2); }
const detail = d.json.data;
const attachments = (d.json.included || []).filter((x) => x.type === "appStoreReviewAttachments");
console.log("detail", detail.id, "current notes", (detail.attributes.notes || "").length, "chars; attachments:",
  attachments.map((a) => `${a.id.slice(0, 8)} ${a.attributes.fileName} ${a.attributes.fileSize}B state=${a.attributes.assetDeliveryState?.state} removed=${a.attributes.removed}`).join(" | ") || "none");

// 2. submission state (must stay untouched)
const subs = await api("GET", `/v1/apps/6760531637/reviewSubmissions?fields[reviewSubmissions]=state,submittedDate&limit=20`);
if (!subs.ok || !subs.json?.data?.length) { console.log("submission lookup ->", subs.status, redact(subs.text).slice(0, 300)); }
const sub = (subs.ok ? subs.json.data : []).filter((s) => s.attributes.submittedDate).sort((a, b) => String(b.attributes.submittedDate).localeCompare(String(a.attributes.submittedDate)))[0];
console.log("latest submission", sub?.id, sub?.attributes?.state, sub?.attributes?.submittedDate);

if (!apply) { console.log("dry-run only (pass --apply to update notes + attachment)"); process.exit(0); }

// 3. notes
const pn = await api("PATCH", `/v1/appStoreReviewDetails/${detail.id}`, { data: { type: "appStoreReviewDetails", id: detail.id, attributes: { notes } } });
console.log("notes PATCH ->", pn.status, pn.ok ? `notes now ${pn.json.data.attributes.notes.length} chars` : redact(pn.text).slice(0, 300));
if (!pn.ok) process.exit(3);

// 4. remove old attachments (soft delete)
for (const a of attachments) {
  if (a.attributes.removed) continue;
  const del = await api("DELETE", `/v1/appStoreReviewAttachments/${a.id}`);
  console.log("delete", a.attributes.fileName, "->", del.status);
}

// 5. reserve + upload new attachment
const fileName = zipPath.split("/").pop();
const res = await api("POST", "/v1/appStoreReviewAttachments", {
  data: { type: "appStoreReviewAttachments", attributes: { fileName, fileSize: zip.length }, relationships: { appStoreReviewDetail: { data: { type: "appStoreReviewDetails", id: detail.id } } } },
});
if (!res.ok) { console.log("reserve POST ->", res.status, redact(res.text).slice(0, 300)); process.exit(4); }
const att = res.json.data;
const ops = att.attributes.uploadOperations || [];
console.log("reserved", att.id, "upload ops:", ops.length);
for (const op of ops) {
  const chunk = zip.subarray(op.offset, op.offset + op.length);
  const up = await fetch(op.url, { method: op.method, headers: op.requestHeaders, body: chunk, signal: AbortSignal.timeout(60000) });
  console.log("upload chunk", op.offset, op.length, "->", up.status);
  if (!up.ok) process.exit(5);
}
// 5b. commit the upload the way fastlane does (uploaded=true + MD5 of the bytes); without this the
// attachment stays AWAITING_UPLOAD forever even though the PUT returned 200.
const commit = await api("PATCH", `/v1/appStoreReviewAttachments/${att.id}`, { data: { type: "appStoreReviewAttachments", id: att.id, attributes: { uploaded: true, sourceFileChecksum: crypto.createHash("md5").update(zip).digest("hex") } } });
console.log("commit PATCH ->", commit.status, commit.ok ? "" : redact(commit.text).slice(0, 300));
if (!commit.ok) process.exit(7);
// 6. wait for COMPLETE
let state = "UNKNOWN";
for (let i = 0; i < 30; i++) {
  const g = await api("GET", `/v1/appStoreReviewAttachments/${att.id}?fields[appStoreReviewAttachments]=fileName,fileSize,assetDeliveryState`);
  state = g.ok ? g.json.data.attributes.assetDeliveryState?.state : `GET ${g.status}`;
  if (state === "COMPLETE" || state === "FAILED") break;
  await new Promise((r) => setTimeout(r, 2000));
}
console.log("attachment", att.id, fileName, "->", state);
if (state !== "COMPLETE") process.exit(6);

// 7. read back
const rb = await api("GET", `/v1/appStoreVersions/${versionId}/appStoreReviewDetail?fields[appStoreReviewDetails]=notes&include=appStoreReviewAttachments&fields[appStoreReviewAttachments]=fileName,fileSize,assetDeliveryState`);
const rAtt = (rb.json.included || []).filter((x) => x.type === "appStoreReviewAttachments");
console.log("READ BACK: notes", rb.json.data.attributes.notes.length, "chars; attachments:", rAtt.map((a) => `${a.attributes.fileName} ${a.attributes.fileSize}B ${a.attributes.assetDeliveryState?.state} removed=${a.attributes.removed}`).join(" | "));
console.log("READ BACK notes has new direct invite:", rb.json.data.attributes.notes.includes("e7b8f098") || /e7b8f098/.test(Buffer.from((rb.json.data.attributes.notes.match(/payload=([A-Za-z0-9_=-]+)/) || [])[1] || "", "base64").toString()), "(by session id in payload)");
const subs2 = await api("GET", `/v1/apps/6760531637/reviewSubmissions?fields[reviewSubmissions]=state,submittedDate&limit=20`);
const after = (subs2.ok ? subs2.json.data : []).filter((s) => s.attributes.submittedDate).sort((a, b) => String(b.attributes.submittedDate).localeCompare(String(a.attributes.submittedDate)))[0];
console.log("submission after update:", after?.id, after?.attributes?.state);
