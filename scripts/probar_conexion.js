// Prueba la conexión con el complemento de Revit 2027, sin dependencias.
// Uso: node probar_conexion.js        (puerto 8027 por defecto; o: node probar_conexion.js 9000)
const net = require("net");
const port = Number(process.argv[2] || 8027);
const s = net.connect(port, "127.0.0.1");
let buf = "";
const t = setTimeout(() => { console.log(`Sin respuesta en el puerto ${port}.`); process.exit(1); }, 15000);
s.on("connect", () => s.write(JSON.stringify({ jsonrpc: "2.0", method: "get_current_view_info", params: {}, id: "t1" })));
s.on("data", d => { buf += d; try { const r = JSON.parse(buf); clearTimeout(t); console.log(`Puerto ${port}: OK`); console.log(JSON.stringify(r.result ?? r.error, null, 1).slice(0, 600)); s.end(); } catch {} });
s.on("error", e => { clearTimeout(t); console.log(`Puerto ${port}: no responde (${e.code}). ¿Está activada la conexión en Revit 2027?`); process.exit(1); });