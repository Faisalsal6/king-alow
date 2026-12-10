import http from "node:http";
import dgram from "node:dgram";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
// Minimal .env loader so "npm start" works without an extra dependency.
const envPath = path.join(__dirname, ".env");
if (fs.existsSync(envPath)) {
  for (const rawLine of fs.readFileSync(envPath, "utf8").split(/\r?\n/)) {
    const line = rawLine.trim();
    if (!line || line.startsWith("#")) continue;
    const separator = line.indexOf("=");
    if (separator < 1) continue;
    const key = line.slice(0, separator).trim();
    const value = line.slice(separator + 1).trim().replace(/^["']|["']$/g, "");
    if (!(key in process.env)) process.env[key] = value;
  }
}
const publicDir = path.join(__dirname, "public");
const PORT = Number(process.env.PORT || 3000);
const SAMP_HOST = process.env.SAMP_HOST || "127.0.0.1";
const SAMP_PORT = Number(process.env.SAMP_PORT || 7803);
const QUERY_TIMEOUT = Number(process.env.SAMP_QUERY_TIMEOUT_MS || 2500);
const OWNER = process.env.GITHUB_OWNER || "Faisalsal6";
const REPO = process.env.GITHUB_REPO || "king-alow";
const BRANCH = process.env.GITHUB_BRANCH || "main";

function json(res, status, data) {
  res.writeHead(status, { "Content-Type": "application/json; charset=utf-8", "Cache-Control": "no-store", "Access-Control-Allow-Origin": "same-origin" });
  res.end(JSON.stringify(data));
}
function readBody(req, max = 12000) {
  return new Promise((resolve, reject) => {
    let body = "";
    req.on("data", chunk => {
      body += chunk;
      if (body.length > max) { reject(new Error("Request terlalu besar.")); req.destroy(); }
    });
    req.on("end", () => {
      try { resolve(JSON.parse(body || "{}")); } catch { reject(new Error("Format JSON tidak valid.")); }
    });
    req.on("error", reject);
  });
}
function sampPacket(opcode) {
  const parts = SAMP_HOST.split(".").map(Number);
  if (parts.length !== 4 || parts.some(n => !Number.isInteger(n) || n < 0 || n > 255)) throw new Error("SAMP_HOST harus berupa alamat IPv4.");
  const header = Buffer.from([83, 65, 77, 80, ...parts, SAMP_PORT & 255, (SAMP_PORT >> 8) & 255, opcode.charCodeAt(0)]);
  return header;
}
function querySampInfo() {
  return new Promise((resolve, reject) => {
    const socket = dgram.createSocket("udp4");
    const packet = sampPacket("i");
    const timer = setTimeout(() => { socket.close(); reject(new Error("Server tidak merespons query SA-MP.")); }, QUERY_TIMEOUT);
    socket.once("error", err => { clearTimeout(timer); socket.close(); reject(err); });
    socket.once("message", msg => {
      clearTimeout(timer);
      socket.close();
      try {
        if (msg.length < 15 || msg.subarray(0, 4).toString() !== "SAMP" || msg[10] !== 105) throw new Error("Respons query SA-MP tidak valid.");
        let offset = 11;
        const passworded = msg.readUInt8(offset) === 1; offset += 1;
        const players = msg.readUInt16LE(offset); offset += 2;
        const maxPlayers = msg.readUInt16LE(offset); offset += 2;
        const hostnameLength = msg.readUInt8(offset); offset += 1;
        const hostname = msg.subarray(offset, offset + hostnameLength).toString("utf8"); offset += hostnameLength;
        const modeLength = msg.readUInt8(offset); offset += 1;
        const gamemode = msg.subarray(offset, offset + modeLength).toString("utf8"); offset += modeLength;
        const languageLength = msg.readUInt8(offset);
        const language = msg.subarray(offset + 1, offset + 1 + languageLength).toString("utf8");
        resolve({ online: true, players, maxPlayers, hostname, gamemode, language, passworded, host: SAMP_HOST, port: SAMP_PORT, checkedAt: new Date().toISOString() });
      } catch (err) { reject(err); }
    });
    socket.send(packet, SAMP_PORT, SAMP_HOST, err => {
      if (err) { clearTimeout(timer); socket.close(); reject(err); }
    });
  });
}
async function githubFile(filePath) {
  const url = `https://api.github.com/repos/${OWNER}/${REPO}/contents/${filePath}?ref=${encodeURIComponent(BRANCH)}`;
  const headers = { "Accept": "application/vnd.github+json", "User-Agent": "RepublikRoleplay-Monitor" };
  if (process.env.GITHUB_TOKEN) headers.Authorization = `Bearer ${process.env.GITHUB_TOKEN}`;
  const response = await fetch(url, { headers, signal: AbortSignal.timeout(8000) });
  if (!response.ok) throw new Error(`GitHub API: ${response.status}`);
  const data = await response.json();
  if (data.encoding !== "base64" || !data.content) throw new Error("Konten file GitHub tidak dapat dibaca.");
  return Buffer.from(data.content.replace(/\n/g, ""), "base64").toString("utf8").slice(0, 18000);
}
const aiRateLimits = new Map();
function allowAiRequest(req) {
  const now = Date.now();
  const forwarded = String(req.headers["x-forwarded-for"] || "").split(",")[0].trim();
  const address = forwarded || req.socket.remoteAddress || "unknown";
  const current = aiRateLimits.get(address);
  if (!current || now >= current.resetAt) {
    aiRateLimits.set(address, { count: 1, resetAt: now + 10 * 60 * 1000 });
    if (aiRateLimits.size > 1000) {
      for (const [key, value] of aiRateLimits) if (now >= value.resetAt) aiRateLimits.delete(key);
      if (aiRateLimits.size > 1000) aiRateLimits.delete(aiRateLimits.keys().next().value);
    }
    return true;
  }
  if (current.count >= 8) return false;
  current.count += 1;
  return true;
}
function authorized(req) {
  const expected = process.env.DASHBOARD_TOKEN;
  if (!expected) return false;
  return req.headers.authorization === `Bearer ${expected}`;
}
const server = http.createServer(async (req, res) => {
  res.setHeader("X-Content-Type-Options", "nosniff");
  res.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");
  res.setHeader("X-Frame-Options", "DENY");
  res.setHeader("Permissions-Policy", "camera=(), microphone=(), geolocation=()");
  const url = new URL(req.url, `http://${req.headers.host || "localhost"}`);
  if (req.method === "OPTIONS") { res.writeHead(204, { "Access-Control-Allow-Methods": "GET,POST,OPTIONS", "Access-Control-Allow-Headers": "Content-Type,Authorization" }); return res.end(); }
  if (req.method === "GET" && url.pathname === "/api/health") return json(res, 200, { ok: true, service: "REPUBLIK ROLEPLAY Monitor", time: new Date().toISOString() });
  if (req.method === "GET" && url.pathname === "/api/server") {
    try { return json(res, 200, await querySampInfo()); }
    catch (err) { return json(res, 200, { online: false, players: 0, maxPlayers: 0, host: SAMP_HOST, port: SAMP_PORT, checkedAt: new Date().toISOString(), error: err.message }); }
  }
  if (req.method === "POST" && url.pathname === "/api/ai") {
    if (!allowAiRequest(req)) return json(res, 429, { error: "Terlalu banyak permintaan AI. Coba lagi beberapa menit." });
    if (!authorized(req)) return json(res, 401, { error: "Akses admin diperlukan. Isi DASHBOARD_TOKEN di konfigurasi server." });
    if (!process.env.OPENAI_API_KEY) return json(res, 503, { error: "OPENAI_API_KEY belum dikonfigurasi di server." });
    try {
      const body = await readBody(req);
      const question = String(body.message || "").trim().slice(0, 4000);
      if (!question) return json(res, 400, { error: "Pertanyaan tidak boleh kosong." });
      let context = "";
      if (body.includeGithub === true) {
        const filePath = String(body.file || "README.md").replace(/^\/+/, "");
        if (filePath.includes("..")) return json(res, 400, { error: "Path file tidak valid." });
        try { context = `\n\nKONTEKS GITHUB (${OWNER}/${REPO}, ${BRANCH}, ${filePath}):\n${await githubFile(filePath)}`; }
        catch (err) { context = `\n\nKonteks GitHub gagal diambil: ${err.message}`; }
      }
      const response = await fetch("https://api.openai.com/v1/chat/completions", {
        method: "POST",
        headers: { "Authorization": `Bearer ${process.env.OPENAI_API_KEY}`, "Content-Type": "application/json" },
        body: JSON.stringify({
          model: process.env.OPENAI_MODEL || "gpt-4.1-mini",
          messages: [
            { role: "system", content: "Kamu adalah asisten teknis REPUBLIK ROLEPLAY, server GTA SA-MP berbasis Pawn. Bantu analisis log, source Pawn, konfigurasi, dan monitoring. Jangan mengklaim telah mengubah repository atau server. Berikan langkah aman dan minta backup sebelum perubahan berisiko." },
            { role: "user", content: question + context }
          ],
          temperature: 0.2
        }),
        signal: AbortSignal.timeout(45000)
      });
      const result = await response.json();
      if (!response.ok) return json(res, 502, { error: result.error?.message || "Permintaan AI gagal." });
      return json(res, 200, { answer: result.choices?.[0]?.message?.content || "AI tidak mengembalikan jawaban." });
    } catch (err) { return json(res, 500, { error: err.message || "Terjadi kesalahan." }); }
  }
  if (req.method === "GET") {
    const requested = url.pathname === "/" ? "index.html" : decodeURIComponent(url.pathname.slice(1));
    const safe = path.resolve(publicDir, requested);
    if (!safe.startsWith(publicDir + path.sep)) return json(res, 403, { error: "Forbidden" });
    fs.readFile(safe, (err, data) => {
      if (err) return json(res, 404, { error: "File tidak ditemukan." });
      const ext = path.extname(safe);
      const types = { ".html": "text/html; charset=utf-8", ".css": "text/css; charset=utf-8", ".js": "text/javascript; charset=utf-8", ".webmanifest": "application/manifest+json; charset=utf-8", ".svg": "image/svg+xml" };
      res.writeHead(200, { "Content-Type": types[ext] || "application/octet-stream" }); res.end(data);
    });
    return;
  }
  return json(res, 404, { error: "Endpoint tidak ditemukan." });
});
server.listen(PORT, process.env.HOST || "0.0.0.0", () => console.log(`REPUBLIK ROLEPLAY Monitor berjalan di port ${PORT}`));