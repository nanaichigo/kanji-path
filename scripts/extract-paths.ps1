param(
    [ValidateSet("main", "all")]
    [string]$Variant = "main",

    [string]$Out = "data\kanji-paths.json",

    [switch]$Force
)

$ErrorActionPreference = "Stop"

$releaseTag  = "r20250816"
$releaseDate = "20250816"
$zipName     = "kanjivg-${releaseDate}-${Variant}.zip"
$downloadUrl = "https://github.com/KanjiVG/kanjivg/releases/download/${releaseTag}/${zipName}"
$tmpDir      = Join-Path $env:TEMP "kanjivg-${releaseDate}-${Variant}"
$zipPath     = Join-Path $env:TEMP $zipName

$needDownload = (-not (Test-Path $zipPath)) -or $Force.IsPresent
if ($needDownload) {
    Write-Host "Downloading $zipName ..."
    Invoke-WebRequest -Uri $downloadUrl -OutFile $zipPath -UseBasicParsing
} else {
    Write-Host "Using cached $zipPath"
}

$needExtract = (-not (Test-Path $tmpDir)) -or $Force.IsPresent
if ($needExtract) {
    Write-Host "Extracting ..."
    if (Test-Path $tmpDir) {
        Remove-Item $tmpDir -Recurse -Force
    }
    Expand-Archive -Path $zipPath -DestinationPath $tmpDir
}

$svgFiles = Get-ChildItem -Path $tmpDir -Filter "*.svg" -Recurse
Write-Host "Found $($svgFiles.Count) SVG files"

$kvgNs = "http://kanjivg.tagaini.net"
$svgNs = "http://www.w3.org/2000/svg"

$result = [System.Collections.Generic.SortedDictionary[string,object]]::new()

$i = 0
foreach ($file in $svgFiles) {
    $i++
    if ($i % 1000 -eq 0) {
        Write-Host "  Processing $i / $($svgFiles.Count) ..."
    }

    $baseName = $file.BaseName
    if ($baseName -notmatch "^([0-9a-f]{5})(-.*)?$") {
        continue
    }

    $rawCode   = $matches[1]
    $suffix    = $matches[2]
    $codepoint = $rawCode.TrimStart("0")
    if ($codepoint -eq "") { $codepoint = "0" }

    [xml]$svg = Get-Content $file.FullName -Encoding UTF8

    $nsMgr = New-Object System.Xml.XmlNamespaceManager($svg.NameTable)
    $nsMgr.AddNamespace("svg", $svgNs)
    $nsMgr.AddNamespace("kvg", $kvgNs)

    $rootG = $svg.SelectSingleNode("//svg:g[@kvg:element]", $nsMgr)
    $char  = ""
    if ($rootG) {
        $char = $rootG.GetAttribute("element", $kvgNs)
    }

    $pathNodes = $svg.SelectNodes("//svg:path[@d]", $nsMgr)
    $paths = [System.Collections.Generic.List[string]]::new()
    foreach ($p in $pathNodes) {
        $d = $p.GetAttribute("d")
        if ($d) {
            $paths.Add($d)
        }
    }

    if ($paths.Count -eq 0) {
        continue
    }

    $key = if ($suffix) { "${codepoint}${suffix}" } else { $codepoint }

    $result[$key] = [ordered]@{
        char    = $char
        strokes = $paths.Count
        paths   = $paths.ToArray()
    }
}

Write-Host "Extracted $($result.Count) kanji"

$outDir = Split-Path $Out -Parent
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir | Out-Null
}

$result | ConvertTo-Json -Depth 5 -Compress | Set-Content -Path $Out -Encoding UTF8
Write-Host "Saved to $Out"
