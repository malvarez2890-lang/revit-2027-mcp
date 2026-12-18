import { RevitClientConnection } from "./SocketClient.js";
import { getRevitPorts, isPortConfigured } from "./RevitPort.js";

// Mutex to serialize all Revit connections - prevents race conditions
// when multiple requests are made in parallel
let connectionMutex: Promise<void> = Promise.resolve();

/**
 * 连接到Revit客户端并执行操作
 * @param operation 连接成功后要执行的操作函数
 * @returns 操作的结果
 */
export async function withRevitConnection<T>(
  operation: (client: RevitClientConnection) => Promise<T>
): Promise<T> {
  // Wait for any pending connection to complete before starting a new one
  const previousMutex = connectionMutex;
  let releaseMutex: () => void;
  connectionMutex = new Promise<void>((resolve) => {
    releaseMutex = resolve;
  });
  await previousMutex;

  let revitClient: RevitClientConnection | undefined;

  try {
    // Conectar al Revit que corresponda (un puerto por versión de Revit)
    // Connect to the matching Revit (one port per Revit version)
    revitClient = await connectToRevit();

    // 执行操作
    return await operation(revitClient);
  } finally {
    // 断开连接
    revitClient?.disconnect();
    // Release the mutex so the next request can proceed
    releaseMutex!();
  }
}

/** Intenta conectarse a un puerto; devuelve null si no hay nadie escuchando. */
function tryConnect(port: number): Promise<RevitClientConnection | null> {
  return new Promise((resolve) => {
    const client = new RevitClientConnection("127.0.0.1", port);
    let finished = false;

    const finish = (ok: boolean) => {
      if (finished) return;
      finished = true;
      clearTimeout(timer);
      client.socket.removeListener("connect", onConnect);
      client.socket.removeListener("error", onError);
      if (!ok) client.socket.destroy();
      resolve(ok ? client : null);
    };
    const onConnect = () => finish(true);
    const onError = () => finish(false);
    const timer = setTimeout(() => finish(false), 1500);

    client.socket.on("connect", onConnect);
    client.socket.on("error", onError);
    client.connect();
  });
}

async function connectToRevit(): Promise<RevitClientConnection> {
  const ports = getRevitPorts();
  for (const port of ports) {
    const client = await tryConnect(port);
    if (client) return client;
  }
  throw new Error(
    isPortConfigured()
      ? `connect to revit client failed (port ${ports[0]}). Is the MCP connection active in that Revit?`
      : "connect to revit client failed. Activate the MCP connection in Revit (or set --revit-version / REVIT_VERSION)."
  );
}
