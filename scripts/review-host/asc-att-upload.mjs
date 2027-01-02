// Finish a reserved App Store Connect review attachment upload: fetch uploadOperations, PUT the bytes,
// wait for COMPLETE, read back the review detail. Usage: node asc-att-upload.mjs <attachmentId> <zip> <versionId>
import fs from "node:fs";
import crypto from "node:crypto";
import os from "node:os";
import path from "node:path";
const { api } = await import(process.env.ASC_LIB ?? path.join(os.homedir(), ".ggcode", "asc-e2e", "asc-lib.mjs"));

const [attId, zipPath, versionId] = process.argv.slice(2);
if (!attId || !zipPath) throw new Error("usage: asc-att-upload.mjs <attachmentId> <zip> [versionId]");
const zip = fs.readFileSync(zipPath);

const g = await api("GET", `/v1/appStoreReviewAttachments/${attId}?fields[appStoreReviewAttachments]=fileName,fileSize,assetDeliveryState,uploadOperations`);
if (!g.ok) { console.log("GET attachment ->", g.status, g.text?.slice(0, 300)); process.exit(2); }
const att = g.json.data;
console.log("attachment", att.id, att.attributes.fileName, att.attributes.fileSize, "state:", att.attributes.assetDeliveryState?.state);
const ops = att.attributes.uploadOperations || att.attributes.assetDeliveryState?.uploadOperations || [];
console.log("uploadOperations:", ops.length, ops.map((o) => ({ method: o.method, offset: o.offset, length: o.length, headerKeys: Object.keys(o.requestHeaders || {}) })).join(" "));
if (att.attributes.assetDeliveryState?.state === "COMPLETE") { console.log("already COMPLETE"); process.exit(0); }
if (!ops.length) { console.log("no upload operations available (state may be WAITING_FOR_UPLOAD but ops expired); inspect manually"); process.exit(3); }

for (const op of ops) {
  const raw = op.requestHeaders || [];
  const headers = {};
  if (Array.isArray(raw)) { for (const h of raw) headers[h.name] = String(h.value); }
  else { for (const [k, v] of Object.entries(raw)) headers[k] = Array.isArray(v) ? v.join(",") : String(v); }
  console.log("  headers:", Object.keys(headers).join(","));
  const chunk = zip.subarray(op.offset ?? 0, (op.offset ?? 0) + (op.length ?? zip.length));
  const up = await fetch(op.url, { method: op.method || "PUT", headers, body: chunk, signal: AbortSignal.timeout(60000) });
  console.log("upload", op.method, "offset", op.offset, "len", chunk.length, "->", up.status, up.ok ? "" : (await up.text()).slice(0, 200));
  if (!up.ok) process.exit(4);
}

// commit the upload the way fastlane does; without this the state stays AWAITING_UPLOAD
const commit = await api("PATCH", `/v1/appStoreReviewAttachments/${attId}`, { data: { type: "appStoreReviewAttachments", id: attId, attributes: { uploaded: true, sourceFileChecksum: crypto.createHash("md5").update(zip).digest("hex") } } });
console.log("commit PATCH ->", commit.status, commit.ok ? "" : (commit.text || "").slice(0, 300));

let state = "UNKNOWN";
for (let i = 0; i < 30; i++) {
  const r = await api("GET", `/v1/appStoreReviewAttachments/${attId}?fields[appStoreReviewAttachments]=fileName,assetDeliveryState`);
  state = r.ok ? r.json.data.attributes.assetDeliveryState?.state : `GET ${r.status}`;
  if (state === "COMPLETE" || state === "FAILED") break;
  await new Promise((res) => setTimeout(res, 2000));
}
console.log("final state:", state);

if (versionId) {
  const rb = await api("GET", `/v1/appStoreVersions/${versionId}/appStoreReviewDetail?fields[appStoreReviewDetails]=notes&include=appStoreReviewAttachments&fields[appStoreReviewAttachments]=fileName,fileSize,assetDeliveryState`);
  const list = (rb.json?.included || []).filter((x) => x.type === "appStoreReviewAttachments");
  console.log("READ BACK notes", rb.json?.data?.attributes?.notes?.length, "chars; attachments:", list.map((a) => `${a.attributes.fileName} ${a.attributes.fileSize}B ${a.attributes.assetDeliveryState?.state}`).join(" | "));
  const subs = await api("GET", `/v1/apps/6760531637/reviewSubmissions?fields[reviewSubmissions]=state,submittedDate&limit=20`);
  const newest = (subs.ok ? subs.json.data : []).filter((s) => s.attributes.submittedDate).sort((a, b) => String(b.attributes.submittedDate).localeCompare(String(a.attributes.submittedDate)))[0];
  console.log("submission:", newest?.id, newest?.attributes?.state);
}
