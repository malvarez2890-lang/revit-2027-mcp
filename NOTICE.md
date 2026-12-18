# Aviso de origen / Attribution

Este repositorio es una **derivación (fork)** de
[mcp-servers-for-revit](https://github.com/mcp-servers-for-revit/mcp-servers-for-revit) v1.0.0,
publicado bajo licencia MIT. El texto original de la licencia se conserva sin cambios en
[`LICENSE`](LICENSE), como exige la propia licencia.

This repository is a **fork** of
[mcp-servers-for-revit](https://github.com/mcp-servers-for-revit/mcp-servers-for-revit) v1.0.0,
released under the MIT license. The original license text is kept unchanged in [`LICENSE`](LICENSE).

El proyecto original pertenece a sus autores (ver `LICENSE`) y a su vez deriva de
[revit-mcp](https://github.com/mcp-servers-for-revit/revit-mcp),
[revit-mcp-plugin](https://github.com/mcp-servers-for-revit/revit-mcp-plugin) y
[revit-mcp-commandset](https://github.com/mcp-servers-for-revit/revit-mcp-commandset).
Este fork **no está afiliado ni respaldado** por ellos. / This fork is **not affiliated with or endorsed by** them.

## Cambios respecto al original / Changes from the original

1. **Revit 2027**: nueva configuración de compilación `R27` (.NET 10) contra la API de Revit 2027.
   Se reemplaza `Curve.Intersect(..., out IntersectionResultArray)`, que Revit 2027 eliminó.
2. **Un puerto por versión de Revit** (`8000 + año`: 2025 → 8025, 2026 → 8026, 2027 → 8027) en lugar del
   puerto fijo 8080, para poder tener varios Revit abiertos a la vez. Se puede forzar con `REVIT_MCP_PORT`.
   *One port per Revit version instead of the fixed port 8080.*
3. **El servidor MCP elige a qué Revit hablar** con `--revit-version 2027` (o `REVIT_VERSION`), `--port` o
   `REVIT_MCP_PORT`. Sin configuración prueba 8080 y los puertos de todas las versiones.
4. **El complemento escucha solo en `127.0.0.1`** (antes en todas las interfaces de red), porque el servicio
   permite ejecutar código en Revit.
5. **Mensaje de error claro** si el puerto está ocupado al activar la conexión (antes fallaba en silencio).
6. **`send_code_to_revit`**: se evitan referencias duplicadas de ensamblados al compilar el código recibido
   (fallaba en Revit 2027 con `Autodesk.Http.JsonApi` / `Autodesk.Http.DevPortal` cargados dos veces).
7. El paquete del servidor se llama `mcp-server-for-revit-multiversion` para no chocar con el original.
8. Se elimina plugin/revit-mcp.addin: era un duplicado de mcp-servers-for-revit.addin con el mismo ClientId.
