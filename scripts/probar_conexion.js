// Prueba la conexión con el complemento de Revit, sin dependencias.
// Uso: node probar_conexion.js 2027      (o un puerto exacto: node probar_conexion.js 8027)
const net = require("net");
const arg = process.argv[2] || "2027";
const n = Number(arg);
const port = n >= 2000 && n <= 2099 ? 8000 + (n % 100) : n;
const s = net.connect(port, "127.0.0.1");
let buf = "";
const t = setTimeout(() => { console.log(`Sin respuesta en el puerto ${port}.`); process.exit(1); }, 15000);
s.on("connect", () => s.write(JSON.stringify({ jsonrpc: "2.0", method: "get_current_view_info", params: {}, id: "t1" })));
s.on("data", d => { buf += d; try { const r = JSON.parse(buf); clearTimeout(t); console.log(`Puerto ${port}: OK`); console.log(JSON.stringify(r.result ?? r.error, null, 1).slice(0, 600)); s.end(); } catch {} });
s.on("error", e => { clearTimeout(t); console.log(`Puerto ${port}: no responde (${e.code}). ¿Está activada la conexión en ese Revit?`); process.exit(1); });