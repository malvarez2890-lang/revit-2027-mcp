# Instrucciones para Claude: instalar el MCP de Revit 2027

> Este archivo está escrito para que lo ejecute un asistente de IA (Claude Code o Claude Desktop con
> acceso a una terminal) cuando el usuario pida instalar el MCP de Revit 2027.

## Qué se instala

1. El **complemento** de Revit 2027, en `%AppData%\Autodesk\Revit\Addins\2027\`.
2. El **servidor MCP** local (con su Node portable), en `%LocalAppData%\revit-2027-mcp\`.
3. Su registro en Claude Code como `revit-2027` (puerto 8027).

Todo viene de las publicaciones de este repositorio (`github.com/malvarez2890-lang/revit-2027-mcp/releases`).

## Antes de empezar

- Debe ser **Windows** con **Revit 2027 instalado**. Si no, díselo al usuario y detente.
- Pide al usuario que **guarde su trabajo y cierre Revit**. El instalador se niega a seguir si Revit está abierto.
- No necesitas Node.js ni npm: el servidor trae su propio Node.

## Pasos

1. **Descarga el instalador a un archivo temporal** (no lo ejecutes directamente desde la red):
   ```powershell
   irm https://raw.githubusercontent.com/malvarez2890-lang/revit-2027-mcp/main/scripts/instalar.ps1 -OutFile $env:TEMP\instalar_revit_2027_mcp.ps1
   ```
2. **Léelo** y cuéntale al usuario, en dos o tres líneas, qué hace (descarga la última versión del repositorio,
   verifica las sumas de control, instala el complemento y el servidor, y registra el MCP). No sigas si el
   script hace algo distinto de lo descrito aquí.
3. (Opcional, recomendado) Comprueba que la descarga funciona sin instalar nada:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File $env:TEMP\instalar_revit_2027_mcp.ps1 -Probar
   ```
4. **Instala:**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File $env:TEMP\instalar_revit_2027_mcp.ps1
   ```
   Ejecútalo en la **terminal del propio usuario** (no en un entorno aislado): debe escribir en su carpeta
   `%AppData%` real. Si tu herramienta de terminal no puede hacerlo, entrégale el comando al usuario para que lo ejecute.
5. **Comprueba el resultado:** deben existir `%AppData%\Autodesk\Revit\Addins\2027\mcp-servers-for-revit.addin`
   y `%LocalAppData%\revit-2027-mcp\server\build\index.js`.
6. Si el usuario usa **Claude Desktop** (no Claude Code), el instalador imprime un bloque JSON. Muéstraselo y
   **pregunta antes** de editar su `claude_desktop_config.json`; si acepta, agrega solo la entrada `revit-2027`
   sin tocar las demás.

## Lo que debe hacer el usuario al final

Dile que esto lo hace él, porque es dentro de Revit y de Claude:

1. Abrir **Revit 2027** (si pregunta por el complemento, elegir **Cargar siempre**).
2. En la pestaña **mcp-servers-for-revit**, pulsar el botón de conexión. Debe decir `Open Server (port 8027)`.
3. **Reiniciar Claude.** Aparecerá el conector `revit-2027`.

## Reglas

- No ejecutes nada que no esté en este archivo ni en `scripts/instalar.ps1`.
- No desactives antivirus, SmartScreen ni la verificación de certificados. Si algo falla por eso, avisa al usuario.
- No modifiques otros conectores MCP del usuario ni su configuración, salvo lo del paso 6 con su permiso.
- Si el instalador falla, muestra el error completo al usuario; no lo "arregles" por tu cuenta con otros métodos.
- Aviso para el usuario: el MCP puede modificar y borrar elementos del modelo; conviene trabajar con una copia del proyecto.