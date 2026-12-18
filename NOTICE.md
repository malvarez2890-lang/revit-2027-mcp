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

1. **Revit 2027**: configuración de compilación `R27` (.NET 10) contra su API. Se reemplaza
   `Curve.Intersect(..., out IntersectionResultArray)`, que Revit 2027 eliminó.
2. **Puerto propio 8027** en vez del 8080 fijo, para no cruzarse con otros MCP de Revit
   (configurable con `REVIT_MCP_PORT`). El servidor solo se conecta a ese puerto.
3. **El complemento escucha solo en `127.0.0.1`** (antes en todas las interfaces), porque permite ejecutar código en Revit.
4. **Mensaje de error claro** si el puerto está ocupado al activar la conexión.
5. **`send_code_to_revit`**: evita referencias duplicadas de ensamblados al compilar (fallaba en Revit 2027).
6. Se elimina `plugin/revit-mcp.addin` (duplicado con el mismo ClientId).
7. El flujo de publicación solo compila Revit 2027 y no publica en npm. El paquete se llama
   `mcp-server-for-revit-2027` para no chocar con el original.