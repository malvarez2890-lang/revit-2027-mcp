# Instalador del MCP de Revit 2027 (complemento + servidor local).
# Descarga la última versión publicada en GitHub, instala el complemento en Revit 2027,
# deja el servidor en una carpeta fija y lo registra en Claude Code si está disponible.
#
#   .\instalar.ps1                # instala
#   .\instalar.ps1 -Probar        # descarga y verifica, pero NO instala nada
#   .\instalar.ps1 -SinRegistrar  # no ejecuta "claude mcp add"
param(
  [string]$Repo = 'malvarez2890-lang/revit-2027-mcp',
  [string]$CarpetaServidor = (Join-Path $env:LOCALAPPDATA 'revit-2027-mcp'),
  [switch]$Probar,
  [switch]$SinRegistrar
)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function Paso($t) { Write-Host "`n==> $t" -ForegroundColor Cyan }

# 1. Revit debe estar cerrado (si no, los archivos del complemento están bloqueados)
if (-not $Probar -and (Get-Process Revit -ErrorAction SilentlyContinue)) {
  Write-Host 'Revit está abierto. Guarda tu trabajo, ciérralo y vuelve a ejecutar este instalador.' -ForegroundColor Yellow
  exit 1
}

# 2. Buscar la última versión
Paso 'Buscando la última versión'
$rel = Invoke-RestMethod "https://api.github.com/repos/$Repo/releases/latest" -Headers @{ 'User-Agent' = 'revit-2027-mcp-installer' }
$addinAsset  = $rel.assets | Where-Object { $_.name -like 'revit-2027-mcp-addin-*.zip' }  | Select-Object -First 1
$serverAsset = $rel.assets | Where-Object { $_.name -like 'revit-2027-mcp-server-*.zip' } | Select-Object -First 1
$sumsAsset   = $rel.assets | Where-Object { $_.name -eq 'SHA256SUMS.txt' } | Select-Object -First 1
if (-not $addinAsset -or -not $serverAsset) { throw "La versión $($rel.tag_name) no tiene los archivos esperados." }
Write-Host "Versión: $($rel.tag_name)"

# 3. Descargar y verificar
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('revit2027mcp_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory $tmp | Out-Null
try {
  Paso 'Descargando'
  $zipAddin  = Join-Path $tmp $addinAsset.name
  $zipServer = Join-Path $tmp $serverAsset.name
  Invoke-WebRequest $addinAsset.browser_download_url  -OutFile $zipAddin  -UseBasicParsing
  Invoke-WebRequest $serverAsset.browser_download_url -OutFile $zipServer -UseBasicParsing

  if ($sumsAsset) {
    $sumsRaw = (Invoke-WebRequest $sumsAsset.browser_download_url -UseBasicParsing).Content
    $sums = if ($sumsRaw -is [byte[]]) { [Text.Encoding]::UTF8.GetString($sumsRaw) } else { [string]$sumsRaw }
    foreach ($z in $zipAddin, $zipServer) {
      $nombre = Split-Path $z -Leaf
      $linea = ($sums -split "`n") | Where-Object { $_ -match [regex]::Escape($nombre) } | Select-Object -First 1
      if (-not $linea) { throw "No hay suma de control para $nombre" }
      $esperado = ($linea.Trim() -split '\s+')[0].ToLower()
      if ((Get-FileHash $z -Algorithm SHA256).Hash.ToLower() -ne $esperado) { throw "La suma de control de $nombre no coincide. No se instala." }
    }
    Write-Host 'Sumas de control verificadas.'
  } else {
    Write-Host 'Esta versión no publica sumas de control; se omite la verificación.' -ForegroundColor Yellow
  }

  Expand-Archive $zipAddin  (Join-Path $tmp 'addin')  -Force
  Expand-Archive $zipServer (Join-Path $tmp 'server') -Force

  if ($Probar) { Write-Host "`nModo prueba: descarga y verificación correctas. No se instaló nada." -ForegroundColor Green; return }

  # 4. Complemento en Revit 2027 (con respaldo de lo anterior)
  Paso 'Instalando el complemento en Revit 2027'
  $dest = Join-Path $env:APPDATA 'Autodesk\Revit\Addins\2027'
  New-Item -ItemType Directory -Force $dest | Out-Null
  $resp = Join-Path ([Environment]::GetFolderPath('MyDocuments')) ('respaldo_mcp_revit\' + (Get-Date -Format 'yyyyMMdd_HHmmss'))
  foreach ($n in 'revit_mcp_plugin', 'mcp-servers-for-revit.addin') {
    $o = Join-Path $dest $n
    if (Test-Path $o) { New-Item -ItemType Directory -Force $resp | Out-Null; Move-Item $o $resp }
  }
  Copy-Item (Join-Path $tmp 'addin\revit_mcp_plugin') $dest -Recurse
  Copy-Item (Join-Path $tmp 'addin\mcp-servers-for-revit.addin') $dest
  Get-ChildItem $dest -Recurse -File | Unblock-File
  if (Test-Path $resp) { Write-Host "Versión anterior guardada en: $resp" }

  # 5. Servidor local
  Paso "Instalando el servidor en $CarpetaServidor"
  if (Test-Path $CarpetaServidor) { Remove-Item $CarpetaServidor -Recurse -Force }
  New-Item -ItemType Directory -Force $CarpetaServidor | Out-Null
  Copy-Item (Join-Path $tmp 'server\*') $CarpetaServidor -Recurse
  Get-ChildItem $CarpetaServidor -Recurse -File | Unblock-File
  $node = Join-Path $CarpetaServidor 'server\node\node.exe'
  $js   = Join-Path $CarpetaServidor 'server\build\index.js'
  if (-not (Test-Path $node) -or -not (Test-Path $js)) { throw 'El servidor no quedó completo.' }

  # 6. Registro en Claude
  Paso 'Registrando en Claude'
  $registrado = $false
  if (-not $SinRegistrar -and (Get-Command claude -ErrorAction SilentlyContinue)) {
    # En PowerShell 5.1, un comando nativo que escribe en stderr se convierte en error si
    # $ErrorActionPreference = 'Stop'; por eso aquí se usa 'Continue' y se mira el código de salida.
    $ErrorActionPreference = 'Continue'
    & claude mcp remove revit-2027 --scope user *> $null
    & claude mcp add --scope user revit-2027 -- $node $js
    $registrado = ($LASTEXITCODE -eq 0)
    $ErrorActionPreference = 'Stop'
  }
  if ($registrado) { Write-Host 'Registrado en Claude Code como "revit-2027".' -ForegroundColor Green }
  elseif ($SinRegistrar) { Write-Host 'Registro en Claude Code omitido (-SinRegistrar).' -ForegroundColor Yellow }
  elseif (-not (Get-Command claude -ErrorAction SilentlyContinue)) { Write-Host 'Claude Code no está instalado o no está en el PATH; usa la configuración de Claude Desktop de abajo.' -ForegroundColor Yellow }
  else { Write-Host 'No se pudo registrar en Claude Code. Ejecuta a mano: claude mcp add --scope user revit-2027 -- "<node.exe>" "<index.js>" (rutas abajo).' -ForegroundColor Yellow }

  Write-Host "`nPara Claude Desktop, agrega esto a claude_desktop_config.json (Configuración > Desarrollador > Editar configuración):" -ForegroundColor Cyan
  @{ mcpServers = @{ 'revit-2027' = @{ command = $node; args = @($js) } } } | ConvertTo-Json -Depth 5 | Write-Host

  Write-Host "`nListo. Falta lo siguiente:" -ForegroundColor Green
  Write-Host '  1. Abre Revit 2027 (si pregunta por el complemento, elige "Cargar siempre").'
  Write-Host '  2. En la pestaña "mcp-servers-for-revit" pulsa el botón de conexión: debe decir "Open Server (port 8027)".'
  Write-Host '  3. Reinicia Claude.'
}
finally {
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
