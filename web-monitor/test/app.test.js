import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");

test("PWA manifest is valid and installable", () => {
  const manifest = JSON.parse(read("public/app.webmanifest"));
  assert.equal(manifest.name, "REPUBLIK ROLEPLAY");
  assert.equal(manifest.start_url, "/app.html");
  assert.equal(manifest.display, "standalone");
  assert.ok(manifest.icons.some(icon => icon.src === "/icon.svg"));
});

test("mobile app shell includes all five primary sections", () => {
  const html = read("public/app.html");
  for (const section of ["beranda", "komunitas", "akun", "layanan", "admin"]) {
    assert.match(html, new RegExp('id="page-' + section + '"'));
    assert.match(html, new RegExp('data-target="' + section + '"'));
  }
  assert.match(html, /name="viewport"/);
  assert.match(html, /app\.webmanifest/);
});

test("browser scripts and server have valid JavaScript syntax", () => {
  assert.doesNotThrow(() => new vm.Script(read("public/app.js")));
  assert.doesNotThrow(() => new vm.Script(read("public/sw.js")));
  assert.doesNotThrow(() => new vm.Script(read("server.js")));
});

test("mobile app reads only the public server status endpoint", () => {
  const app = read("public/app.js");
  assert.match(app, /fetch\("\/api\/server"/);
  assert.doesNotMatch(app, /RCON_PASSWORD|OPENAI_API_KEY|DASHBOARD_TOKEN/);
});

test("service worker never caches API responses", () => {
  const worker = read("public/sw.js");
  assert.match(worker, /url\.pathname\.startsWith\("\/api\/"\)/);
});

test("server protects AI endpoint and applies request limits", () => {
  const server = read("server.js");
  assert.match(server, /function allowAiRequest/);
  assert.match(server, /current\.count >= 8/);
  assert.match(server, /X-Content-Type-Options/);
  assert.match(server, /if \(!authorized\(req\)\)/);
});