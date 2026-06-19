param(
  [string]$TargetDir = $PSScriptRoot
)

$ErrorActionPreference = "SilentlyContinue"

function Format-Duration {
  param([int]$Seconds)

  $span = [TimeSpan]::FromSeconds($Seconds)
  $hours = [Math]::Floor($span.TotalHours)
  return "{0:00}:{1:00}:{2:00}" -f $hours, $span.Minutes, $span.Seconds
}

function Convert-DurationTextToSeconds {
  param([string]$Text)

  if ([string]::IsNullOrWhiteSpace($Text)) {
    return $null
  }

  $clean = ($Text -replace "[^\d:：\.]", "").Replace("：", ":").Trim()
  if (-not $clean) {
    return $null
  }

  $parts = $clean.Split(":")
  if ($parts.Count -eq 3) {
    return [double]$parts[0] * 3600 + [double]$parts[1] * 60 + [double]$parts[2]
  }
  if ($parts.Count -eq 2) {
    return [double]$parts[0] * 60 + [double]$parts[1]
  }

  return $null
}

function Get-DurationColumn {
  param(
    $Folder,
    [string]$FolderPath,
    [hashtable]$Cache
  )

  if ($Cache.ContainsKey($FolderPath)) {
    return $Cache[$FolderPath]
  }

  $column = -1
  if ($Folder) {
    for ($i = 0; $i -lt 400; $i++) {
      $name = $Folder.GetDetailsOf($null, $i)
      if ($name -match "^(Length|Duration|长度|时长)$") {
        $column = $i
        break
      }
    }
  }

  $Cache[$FolderPath] = $column
  return $column
}

function Get-VideoDurationSeconds {
  param(
    [System.IO.FileInfo]$File,
    $Shell,
    [hashtable]$DurationColumnCache,
    [string]$FfprobePath
  )

  if ($FfprobePath) {
    $raw = & $FfprobePath -v error -show_entries format=duration -of default=nw=1:nk=1 $File.FullName 2>$null
    if ($raw -and $raw -ne "N/A") {
      $parsed = 0.0
      if ([double]::TryParse($raw, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$parsed)) {
        return $parsed
      }
    }
  }

  $folder = $Shell.Namespace($File.DirectoryName)
  if (-not $folder) {
    return $null
  }

  $item = $folder.ParseName($File.Name)
  if (-not $item) {
    return $null
  }

  $mediaDuration = $item.ExtendedProperty("System.Media.Duration")
  if ($mediaDuration) {
    try {
      return [double]$mediaDuration / 10000000
    } catch {
    }
  }

  $durationColumn = Get-DurationColumn $folder $File.DirectoryName $DurationColumnCache
  if ($durationColumn -ge 0) {
    return Convert-DurationTextToSeconds ($folder.GetDetailsOf($item, $durationColumn))
  }

  return $null
}

if (-not (Test-Path -LiteralPath $TargetDir -PathType Container)) {
  Write-Host "文件夹不存在：$TargetDir"
  exit 1
}

$TargetDir = (Resolve-Path -LiteralPath $TargetDir).Path
$extensions = @(
  ".mp4", ".mov", ".m4v", ".avi", ".mkv", ".webm", ".wmv", ".flv",
  ".mpeg", ".mpg", ".3gp", ".mts", ".m2ts", ".ts"
)

$ffprobe = Get-Command ffprobe -ErrorAction SilentlyContinue
$ffprobePath = if ($ffprobe) { $ffprobe.Source } else { $null }
$shell = New-Object -ComObject Shell.Application
$durationColumnCache = @{}

Write-Host ""
Write-Host "正在扫描：$TargetDir"
Write-Host ""

$files = Get-ChildItem -LiteralPath $TargetDir -Recurse -File |
  Where-Object { $extensions -contains $_.Extension.ToLowerInvariant() }

if (-not $files -or $files.Count -eq 0) {
  Write-Host "没有找到视频文件。"
  Write-Host ""
  exit 0
}

$total = 0.0
$count = 0
$failed = 0

foreach ($file in $files) {
  $duration = Get-VideoDurationSeconds $file $shell $durationColumnCache $ffprobePath
  $relativePath = $file.FullName.Substring($TargetDir.Length).TrimStart("\")

  if ($null -eq $duration) {
    Write-Host "无法读取时长：$relativePath"
    $failed++
    continue
  }

  $rounded = [int][Math]::Round($duration)
  $total += $duration
  $count++

  "{0,10}  {1}" -f (Format-Duration $rounded), $relativePath
}

$totalSeconds = [int][Math]::Round($total)
$minutes = [Math]::Floor($totalSeconds / 60)
$seconds = $totalSeconds % 60

$summary = @"

统计完成：

视频数量：$count 个
总时长：$(Format-Duration $totalSeconds)
合计：$minutes 分 $seconds 秒
总秒数：$totalSeconds 秒
扫描文件夹：$TargetDir
"@

if ($failed -gt 0) {
  $summary += "`n未计入文件：$failed 个（系统无法读取时长）"
}

Write-Host $summary

try {
  Set-Clipboard -Value $summary
  Write-Host ""
  Write-Host "结果已复制到剪贴板。"
} catch {
}

Write-Host ""
