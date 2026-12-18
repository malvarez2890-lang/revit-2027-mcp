# Revit 2027 MCP · puerto propio (8027)

Conecta Claude (u otro cliente MCP) con **Autodesk Revit 2027** mediante el
[Model Context Protocol](https://modelcontextprotocol.io). Derivado de
[mcp-servers-for-revit](https://github.com/mcp-servers-for-revit/mcp-servers-for-revit) (MIT);
ver [NOTICE.md](NOTICE.md).

**Solo para Revit 2027.** Para otras versiones de Revit usa el proyecto original.

## Por qué existe

El proyecto original no tiene versión para Revit 2027 y todas sus versiones usan el puerto fijo **8080**.
Esta versión usa el puerto **8027**, de modo que **no se cruza** con otros MCP de Revit (ni con el
mismo proyecto instalado para Revit 2025/2026) que sigan en el 8080.

- El complemento escucha en `127.0.0.1:8027`, solo en tu propio PC.
- El servidor MCP **solo** se conecta al puerto 8027; nunca prueba otros puertos, así que no puede
  hablar por error con el Revit de otro MCP.
- Si ese puerto estuviera ocupado, Revit lo avisa al activar la conexión.

## Requisitos

- Revit 2027
- Un cliente MCP (Claude Code, Claude Desktop…)

## Instalación

### 1. Complemento de Revit

1. En [Releases](../../releases) descarga `revit-2027-mcp-addin-vX.Y.Z.zip`.
2. Clic derecho al zip → *Propiedades* → marca **Desbloquear** → *Aceptar* (si no, Revit puede no cargarlo).
3. Descomprime en `%AppData%\Autodesk\Revit\Addins\2027\`. Debe quedar:
   ```
   Addins\2027\
   ├── mcp-servers-for-revit.addin
   └── revit_mcp_plugin\
   ```
4. Abre Revit 2027 (si pregunta, elige **Cargar siempre**).
5. En la pestaña **mcp-servers-for-revit** pulsa el botón de conexión: debe decir
   `Open Server (port 8027)`. Hay que hacerlo cada vez que abras Revit.

### 2. Servidor MCP (local, sin instalar nada)

El zip del servidor es **autocontenido**: trae sus dependencias y un Node.js portable, así que **no
necesita `npm`, ni internet, ni tener Node instalado** (funciona también en redes corporativas que
bloquean npm).

1. Descarga `revit-2027-mcp-server-vX.Y.Z.zip` y descomprímelo en una carpeta fija, por ejemplo
   `C:\Herramientas\revit-2027-mcp\` (no la muevas después: Claude guarda la ruta).
2. Regístralo en tu cliente. Lo más fácil, desde esa carpeta:
   ```powershell
   .\registrar_en_claude.ps1              # muestra la configuración para Claude Desktop y Claude Code
   .\registrar_en_claude.ps1 -Registrar   # además ejecuta "claude mcp add revit-2027 ..."
   ```
   O a mano, **Claude Code**:
   ```powershell
   claude mcp add revit-2027 -- C:\Herramientas\revit-2027-mcp\server\node\node.exe C:\Herramientas\revit-2027-mcp\server\build\index.js
   ```
   **Claude Desktop** (`claude_desktop_config.json`):
   ```json
   {
     "mcpServers": {
       "revit-2027": {
         "command": "C:\\Herramientas\\revit-2027-mcp\\server\\node\\node.exe",
         "args": ["C:\\Herramientas\\revit-2027-mcp\\server\\build\\index.js"]
       }
     }
   }
   ```
3. Reinicia el cliente.

> Alternativa si ya tienes Node.js 18+ y acceso a npm: compila desde el código (ver *Desarrollo*) y
> ejecuta `node server\build\index.js`.
### Cambiar el puerto (opcional)

Si el 8027 lo usa otro programa, define la variable de entorno `REVIT_MCP_PORT` (1024–65535) **antes de abrir
Revit** y usa el mismo valor en el servidor: `--port 9000` o la misma variable `REVIT_MCP_PORT`.

### Probar la conexión

```powershell
node scripts\probar_conexion.js        # prueba el puerto 8027
node scripts\probar_conexion.js 9000   # o uno concreto
```

## Herramientas

Las mismas del proyecto original: lectura del modelo, creación de elementos (muros, puertas, pisos,
habitaciones, niveles, ejes…), cotas, etiquetas, colores, cuantificación y `send_code_to_revit`
(ejecuta código C# dentro de Revit). Lista completa en el
[README original](https://github.com/mcp-servers-for-revit/mcp-servers-for-revit#supported-tools).

> ⚠️ `send_code_to_revit` puede modificar y borrar elementos. **Guarda copia de tus proyectos.**
> No todas las herramientas están probadas en Revit 2027.

## Solución de problemas

| Síntoma | Causa probable |
|---|---|
| `connect to revit client failed (port 8027)` | La conexión no está activada en Revit 2027. |
| `Could not open the server on port …` | Otro programa ya usa ese puerto; cambia `REVIT_MCP_PORT`. |
| No aparece la pestaña en Revit | El zip no se desbloqueó, o la carpeta no es `Addins\2027`. |
| `npm install` falla por certificado (solo si compilas desde el código) | Una red corporativa intercepta HTTPS. Usa el zip del servidor autocontenido, o pide a TI el certificado raíz y úsalo con `NODE_EXTRA_CA_CERTS`. No desactives la verificación. |

## Desarrollo

```powershell
cd server; npm install; npm run build
dotnet build mcp-servers-for-revit.sln -c "Release R27"   # requiere .NET 10 SDK
```
Para publicar: `git tag vX.Y.Z; git push origin main --tags` (GitHub Actions compila y adjunta los zip).

## Licencia

[MIT](LICENSE). Derivado de mcp-servers-for-revit (ver [NOTICE.md](NOTICE.md)).
