/**
 * Puerto(s) en los que buscar el complemento de Revit.
 *
 * El complemento abre un puerto por versión de Revit: 8000 + año (2026 -> 8026, 2027 -> 8027),
 * de modo que se pueden tener varias versiones abiertas a la vez. Cada servidor MCP se
 * configura para una versión:
 *
 *   --revit-version 2027        o   REVIT_VERSION=2027
 *   --port 9000                 o   REVIT_MCP_PORT=9000   (puerto exacto)
 *
 * Sin ninguna de las dos se prueban, en orden, el puerto antiguo 8080 y los de las
 * versiones 2020-2039. Con un solo Revit abierto funciona sin configurar nada; con
 * varios, hay que indicar la versión.
 */

const LEGACY_PORT = 8080;

function readOption(name: string): string | undefined {
  const args = process.argv.slice(2);
  for (let i = 0; i < args.length; i++) {
    if (args[i] === `--${name}`) return args[i + 1];
    if (args[i].startsWith(`--${name}=`)) return args[i].substring(name.length + 3);
  }
  return undefined;
}

function toPort(value: string | undefined): number | undefined {
  const port = Number(value);
  return Number.isInteger(port) && port >= 1024 && port <= 65535 ? port : undefined;
}

function toVersionPort(value: string | undefined): number | undefined {
  const year = Number(value?.substring(0, 4));
  return Number.isInteger(year) && year >= 2000 && year <= 2099 ? 8000 + (year % 100) : undefined;
}

/** Ordered list of ports to try. */
export function getRevitPorts(): number[] {
  const exact = toPort(readOption("port") ?? process.env.REVIT_MCP_PORT);
  if (exact !== undefined) return [exact];

  const byVersion = toVersionPort(readOption("revit-version") ?? process.env.REVIT_VERSION);
  if (byVersion !== undefined) return [byVersion];

  const ports = [LEGACY_PORT];
  for (let year = 2020; year <= 2039; year++) ports.push(8000 + (year % 100));
  return ports;
}

/** True when the port was chosen explicitly (so a failure should say which one). */
export function isPortConfigured(): boolean {
  return getRevitPorts().length === 1;
}
