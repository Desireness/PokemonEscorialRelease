# Genera manifest.txt con la huella (SHA1) de cada archivo del juego.
# Ejecutalo (o haz doble clic en generar_manifest.bat) ANTES de cada git push.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root
$excluir = '^(\.git/|\.gitignore$|\.gitattributes$|Claude outputs/|Data/_backup|manifest\.txt$|version\.txt$|no_actualizar\.txt$|actualizador_log\.txt$)|\.zip$|\.descarga$'
$out = New-Object System.Collections.Generic.List[string]
$files = Get-ChildItem -LiteralPath $root -Recurse -File -Force
$n = 0
foreach ($f in $files) {
  $rel = $f.FullName.Substring($root.Length + 1) -replace '\\', '/'
  if ($rel -match $excluir) { continue }
  $h = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA1).Hash.ToLower()
  $out.Add($h + '|' + $f.Length + '|' + $rel)
  $n++
  if ($n % 1000 -eq 0) { Write-Host ('  ' + $n + ' archivos...') }
}
$out.Sort([StringComparer]::Ordinal)
[IO.File]::WriteAllLines((Join-Path $root 'manifest.txt'), $out, (New-Object System.Text.UTF8Encoding $false))
Write-Host ('manifest.txt generado con ' + $n + ' archivos.') -ForegroundColor Green
