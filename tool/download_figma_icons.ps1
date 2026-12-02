# Download SVG exports from Figma "Extension Icon pack" into assets/icons/.
# Requires a Figma personal access token: https://www.figma.com/developers/api#access-tokens
#
#   $env:FIGMA_TOKEN = "figd_..."
#   .\tool\download_figma_icons.ps1

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$manifestPath = Join-Path $PSScriptRoot "figma_icon_manifest.json"
$outDir = Join-Path $root "assets\icons"
$fileKey = "IpO8Uu3xfjwsn1a3m6BdnD"

if (-not $env:FIGMA_TOKEN) {
  Write-Error "Set FIGMA_TOKEN to a Figma personal access token."
}

if (-not (Test-Path $manifestPath)) {
  Write-Error "Missing manifest: $manifestPath"
}

New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json

# Duplicate .key: presentation (260:7111) vs certificate (260:7199)
$assetByNode = @{}
foreach ($entry in $manifest) {
  $asset = $entry.ext
  if ($entry.nodeId -eq "260:7199") { $asset = "key_ssl" }
  $assetByNode[$entry.nodeId] = $asset
}

$batchSize = 40
for ($i = 0; $i -lt $manifest.Count; $i += $batchSize) {
  $end = [Math]::Min($i + $batchSize - 1, $manifest.Count - 1)
  $batch = $manifest[$i..$end]
  $ids = ($batch | ForEach-Object { $_.nodeId }) -join ","
  $uri = "https://api.figma.com/v1/images/$fileKey?ids=$ids&format=svg&svg_include_id=false"
  $resp = Invoke-RestMethod -Uri $uri -Headers @{ "X-Figma-Token" = $env:FIGMA_TOKEN }
  if ($resp.err) { Write-Error $resp.err }

  foreach ($entry in $batch) {
    $url = $resp.images.($entry.nodeId)
    if (-not $url) {
      Write-Warning "No URL for $($entry.nodeId) .$($entry.ext)"
      continue
    }
    $asset = $assetByNode[$entry.nodeId]
    $dest = Join-Path $outDir "$asset.svg"
    Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing
    Write-Host "Wrote $asset.svg"
  }
  Start-Sleep -Milliseconds 350
}

Write-Host "Done. Run:"
Write-Host "  dart run tool/strip_svg_canvas_background.dart"
Write-Host "  dart run tool/generate_icon_registry.dart"