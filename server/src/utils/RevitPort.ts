/**
 * Puerto del complemento de Revit 2027: 8027 por defecto.
 * Solo se conecta a ese puerto (nunca prueba otros, para no hablar con el MCP de otro Revit).
 * Cambiar con --port 9000 o la variable de entorno REVIT_MCP_PORT (debe coincidir con la del complemento).
 */
export const DEFAULT_REVIT_PORT = 8027;

function readOption(name: string): string | undefined {
  const args = process.argv.slice(2);
  for (let i = 0; i < args.length; i++) {
    if (args[i] === `--${name}`) return args[i + 1];
    if (args[i].startsWith(`--${name}=`)) return args[i].substring(name.length + 3);
  }
  return undefined;
}

export function getRevitPort(): number {
  const port = Number(readOption("port") ?? process.env.REVIT_MCP_PORT);
  return Number.isInteger(port) && port >= 1024 && port <= 65535 ? port : DEFAULT_REVIT_PORT;
}
