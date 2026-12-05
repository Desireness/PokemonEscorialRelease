param(
  [string]$GameDir = (Split-Path -Parent $MyInvocation.MyCommand.Path),
  [int]$WaitPid = 0
)
# Actualizador de Pokemon Escorial: descarga solo los archivos que han cambiado.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$base = 'https://raw.githubusercontent.com/Desireness/PokemonEscorialRelease/main/'
$Host.UI.RawUI.WindowTitle = 'Actualizador - Pokemon Escorial'

function Get-Url([string]$rel) {
  $parts = $rel -split '/' | ForEach-Object { [Uri]::EscapeDataString($_) }
  return $base + ($parts -join '/')
}

try {
  Write-Host ''
  Write-Host '  Actualizando Pokemon Escorial...' -ForegroundColor Cyan
  Write-Host ''
  if ($WaitPid -gt 0) {
    Write-Host '  Esperando a que se cierre el juego...'
    try { Wait-Process -Id $WaitPid -Timeout 60 -ErrorAction SilentlyContinue } catch {}
  }
  Start-Sleep -Seconds 1

  $wc = New-Object System.Net.WebClient
  $wc.Encoding = [System.Text.Encoding]::UTF8
  $stamp = '?t=' + [DateTime]::UtcNow.Ticks
  $manifest = $wc.DownloadString($base + 'manifest.txt' + $stamp)
  $lines = $manifest -split "`r?`n" | Where-Object { $_ -match '\|' }

  Write-Host ('  Comprobando ' + $lines.Count + ' archivos...')
  $todo = @()
  foreach ($l in $lines) {
    $p = $l.Split('|', 3)
    $hash = $p[0]; $size = [int64]$p[1]; $rel = $p[2]
    $local = Join-Path $GameDir ($rel -replace '/', '\')
    $need = $true
    if (Test-Path -LiteralPath $local) {
      $fi = Get-Item -LiteralPath $local
      if ($fi.Length -eq $size) {
        $h = (Get-FileHash -LiteralPath $local -Algorithm SHA1).Hash.ToLower()
        if ($h -eq $hash) { $need = $false }
      }
    }
    if ($need) { $todo += ,@($rel, $local) }
  }

  Write-Host ('  Archivos que hay que descargar: ' + $todo.Count) -ForegroundColor Yellow
  $i = 0; $fallos = 0
  foreach ($t in $todo) {
    $i++
    $rel = $t[0]; $local = $t[1]
    Write-Host ('  [' + $i + '/' + $todo.Count + '] ' + $rel)
    $dir = Split-Path -Parent $local
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $tmp = $local + '.descarga'
    try {
      $wc.DownloadFile((Get-Url $rel), $tmp)
      Move-Item -LiteralPath $tmp -Destination $local -Force
    } catch {
      $fallos++
      Write-Host ('      No se pudo descargar: ' + $_.Exception.Message) -ForegroundColor Red
      if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force }
    }
  }

  if ($fallos -eq 0) {
    $wc.DownloadFile($base + 'version.txt' + $stamp, (Join-Path $GameDir 'version.txt'))
    Write-Host ''
    Write-Host '  Actualizacion completada. Abriendo el juego...' -ForegroundColor Green
    Start-Sleep -Seconds 2
    Start-Process -FilePath (Join-Path $GameDir 'Game.exe') -WorkingDirectory $GameDir
  } else {
    Write-Host ''
    Write-Host ('  Han fallado ' + $fallos + ' archivos. Vuelve a abrir el juego para reintentarlo.') -ForegroundColor Red
    Read-Host '  Pulsa Enter para salir'
  }
} catch {
  Write-Host ''
  Write-Host ('  Error al actualizar: ' + $_.Exception.Message) -ForegroundColor Red
  Write-Host '  Comprueba tu conexion a internet y vuelve a abrir el juego.'
  Read-Host '  Pulsa Enter para salir'
}
