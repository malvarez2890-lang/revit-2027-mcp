# Registra el servidor MCP de Revit 2027 en Claude Code, usando el Node portable incluido.
# Uso:  .\registrar_en_claude.ps1            (solo muestra la configuración)
#       .\registrar_en_claude.ps1 -Registrar (ejecuta "claude mcp add")
param([switch]$Registrar)
$aqui = Split-Path -Parent $MyInvocation.MyCommand.Path
$node = Join-Path $aqui 'server\node\node.exe'
$js   = Join-Path $aqui 'server\build\index.js'
if (-not (Test-Path $node) -or -not (Test-Path $js)) { Write-Host 'No encuentro server\node\node.exe o server\build\index.js. Ejecuta este script desde la carpeta descomprimida.' -ForegroundColor Red; exit 1 }

Write-Host "`n--- Claude Desktop: agrega esto a claude_desktop_config.json ---" -ForegroundColor Cyan
$cfg = @{ mcpServers = @{ 'revit-2027' = @{ command = $node; args = @($js) } } } | ConvertTo-Json -Depth 5
Write-Host $cfg

Write-Host "`n--- Claude Code ---" -ForegroundColor Cyan
$cmd = "claude mcp add revit-2027 -- `"$node`" `"$js`""
Write-Host $cmd
if ($Registrar) { Invoke-Expression $cmd }