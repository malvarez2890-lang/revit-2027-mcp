# mcp-servers-for-revit · multiversión (Revit 2020 – 2027)

Conecta asistentes de IA (Claude y otros clientes MCP) con Autodesk Revit mediante el
[Model Context Protocol](https://modelcontextprotocol.io). **Derivación** de
[mcp-servers-for-revit](https://github.com/mcp-servers-for-revit/mcp-servers-for-revit) (MIT):
ver [NOTICE.md](NOTICE.md) para el origen y la lista de cambios.

*Fork of mcp-servers-for-revit adding **Revit 2027** support and **one port per Revit version**, so
several Revit versions can be open at the same time. English summary at the end.*

## Qué agrega esta versión

- **Soporte para Revit 2027** (compilado contra su API, .NET 10).
- **Un puerto por versión de Revit**: `8000 + año` → 2025 = **8025**, 2026 = **8026**, 2027 = **8027**.
  Puedes tener Revit 2026 y 2027 abiertos a la vez, cada uno con su propia conexión.
- El complemento solo acepta conexiones **desde el mismo PC** (127.0.0.1).
- Si el puerto está ocupado, Revit lo avisa al activar la conexión.

## Requisitos

- Revit 2020 – 2027.
- [Node.js](https://nodejs.org) 18 o superior (para el servidor MCP).
- Un cliente MCP (Claude Code, Claude Desktop, etc.).

## Instalación

### 1. Complemento de Revit (uno por cada versión que uses)

1. En [Releases](../../releases) descarga `mcp-servers-for-revit-vX.Y.Z-Revit<año>.zip` de **tu** versión.
2. Clic derecho al zip → *Propiedades* → marca **Desbloquear** → *Aceptar* (si no, Revit puede no cargarlo).
3. Descomprime el contenido en `%AppData%\Autodesk\Revit\Addins\<año>\`. Debe quedar:
   ```
   Addins\2027\
   ├── mcp-servers-for-revit.addin
   └── revit_mcp_plugin\
   ```
4. Abre Revit y, si pregunta, elige **Cargar siempre**.
5. En la pestaña **mcp-servers-for-revit** pulsa el botón de conexión. Debe decir
   `Open Server (port 8027)` (el puerto depende de la versión). Hay que hacerlo cada vez que abras Revit.

### 2. Servidor MCP

1. En [Releases](../../releases) descarga `mcp-server-for-revit-multiversion-vX.Y.Z-server.zip` y
   descomprímelo, por ejemplo en `C:\Herramientas\revit-mcp\`.
2. En esa carpeta `server`, instala las dependencias una vez:
   ```powershell
   cd C:\Herramientas\revit-mcp\server
   npm install --omit=dev
   ```
3. Regístralo en tu cliente. **Un servidor por versión de Revit** que quieras usar:

   **Claude Code**
   ```powershell
   claude mcp add revit-2026 -- node C:\Herramientas\revit-mcp\server\build\index.js --revit-version 2026
   claude mcp add revit-2027 -- node C:\Herramientas\revit-mcp\server\build\index.js --revit-version 2027
   ```

   **Claude Desktop** (`claude_desktop_config.json`)
   ```json
   {
     "mcpServers": {
       "revit-2026": {
         "command": "node",
         "args": ["C:\\Herramientas\\revit-mcp\\server\\build\\index.js", "--revit-version", "2026"]
       },
       "revit-2027": {
         "command": "node",
         "args": ["C:\\Herramientas\\revit-mcp\\server\\build\\index.js", "--revit-version", "2027"]
       }
     }
   }
   ```
   Reinicia el cliente después de cambiar la configuración.

> Si solo usas **una** versión de Revit puedes omitir `--revit-version`: el servidor prueba
> los puertos de todas las versiones y se conecta al que esté activo. Con varias abiertas a la vez,
> indica siempre la versión.

### Opciones del servidor

| Opción | Variable de entorno | Efecto |
|---|---|---|
| `--revit-version 2027` | `REVIT_VERSION` | Usa el puerto de esa versión (8000 + año). |
| `--port 9000` | `REVIT_MCP_PORT` | Puerto exacto (debe coincidir con el del complemento). |

Para forzar el puerto del complemento, define la variable de entorno `REVIT_MCP_PORT` (1024–65535)
antes de abrir Revit.

## Herramientas disponibles

Las mismas del proyecto original: lectura del modelo, creación de elementos (muros, puertas, pisos,
habitaciones, niveles, ejes…), cotas, etiquetas, colores, cuantificación y `send_code_to_revit`
(ejecuta código C# dentro de Revit). Ver la tabla completa en el
[README original](https://github.com/mcp-servers-for-revit/mcp-servers-for-revit#supported-tools).

> ⚠️ `send_code_to_revit` puede modificar y borrar elementos del modelo. **Guarda copia de tus
> proyectos** y revisa lo que se hace antes de guardar. Las herramientas fuera de `send_code_to_revit`
> no están todas probadas en Revit 2027.

## Solución de problemas

| Síntoma | Causa probable |
|---|---|
| `connect to revit client failed` | La conexión no está activada en Revit, o el servidor apunta a otra versión (revisa `--revit-version`). |
| `Could not open the server on port …` | Otro programa o Revit ya usa ese puerto. Cierra el otro o cambia `REVIT_MCP_PORT`. |
| No aparece la pestaña en Revit | El zip no se desbloqueó, o la carpeta no es la de tu versión. |
| `npm install` falla con error de certificado | Una red corporativa intercepta HTTPS. Pide a TI el certificado raíz y úsalo con `NODE_EXTRA_CA_CERTS`; no desactives la verificación. |

## Desarrollo

```powershell
# Servidor
cd server; npm install; npm run build

# Complemento + conjunto de comandos (Release R27 = Revit 2027, requiere .NET 10 SDK)
dotnet build mcp-servers-for-revit.sln -c "Release R27"
```
El resultado queda en `plugin/bin/AddIn <año> Release R<yy>/`.
Configuraciones: R20–R24 (.NET Framework 4.8), R25–R26 (.NET 8), R27 (.NET 10).

Para publicar una versión: `./scripts/release.ps1 -Version X.Y.Z` y `git push origin main --tags`
(el flujo de GitHub Actions compila todas las versiones y adjunta los zip).

## Licencia

[MIT](LICENSE). Derivado de mcp-servers-for-revit (ver [NOTICE.md](NOTICE.md)).

---

## English summary

Fork of *mcp-servers-for-revit* with **Revit 2027** support and **one TCP port per Revit version**
(`8000 + year`), so you can run several Revit versions side by side. Install the add-in zip for your
Revit version into `%AppData%\Autodesk\Revit\Addins\<year>\`, unblock the zip first, then install the
server zip, run `npm install --omit=dev` and register one MCP server per Revit version with
`--revit-version <year>`. The add-in listens on `127.0.0.1` only. Override ports with `--port` /
`REVIT_MCP_PORT`. See [NOTICE.md](NOTICE.md) for attribution and the full change list.
