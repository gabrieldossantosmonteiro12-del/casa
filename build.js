// Roda na Vercel: gera dist/ com o site + config.js usando variáveis de ambiente.
const fs = require("fs");
const u = process.env.SUPABASE_URL, k = process.env.SUPABASE_ANON_KEY;
if (!u || !k) { console.error("Defina SUPABASE_URL e SUPABASE_ANON_KEY nas Environment Variables da Vercel."); process.exit(1); }
let secret = k.startsWith("sb_secret_");
try { secret = secret || JSON.parse(Buffer.from(k.split(".")[1], "base64").toString()).role === "service_role"; } catch {}
if (secret) { console.error("ERRO: isto é uma chave SECRETA (service_role/secret). Use somente a chave PÚBLICA (anon/publishable)."); process.exit(1); }
fs.rmSync("dist", { recursive: true, force: true }); fs.mkdirSync("dist");
fs.copyFileSync("index.html", "dist/index.html");
fs.writeFileSync("dist/config.js", `const SB_URL=${JSON.stringify(u)};\nconst SB_KEY=${JSON.stringify(k)};\n`);
console.log("Build OK");
