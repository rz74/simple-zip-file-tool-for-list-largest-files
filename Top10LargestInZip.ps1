# Top10LargestInZip.ps1
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.IO.Compression.FileSystem

# Pick a ZIP
$dlg = New-Object System.Windows.Forms.OpenFileDialog
$dlg.Filter = "ZIP files (*.zip)|*.zip"
$dlg.Title  = "Select a ZIP file to scan"
$null = $dlg.ShowDialog()

if (-not $dlg.FileName) { 
  [System.Windows.Forms.MessageBox]::Show("No file selected.","Top 10 in ZIP")
  exit
}

$zipPath = $dlg.FileName
$reportPath = [System.IO.Path]::Combine([System.IO.Path]::GetDirectoryName($zipPath), ([System.IO.Path]::GetFileNameWithoutExtension($zipPath) + "-top10.txt"))

try {
    $zip = [IO.Compression.ZipFile]::OpenRead($zipPath)
} catch {
    [System.Windows.Forms.MessageBox]::Show("Failed to open ZIP: `n$($_.Exception.Message)","Top 10 in ZIP")
    exit 1
}

# Collect top 10 (skip directory entries)
$entries = $zip.Entries | Where-Object { -not $_.FullName.EndsWith("/") } | Sort-Object Length -Descending | Select-Object -First 10
$zip.Dispose()

function HumanSize($bytes) {
    $sizes = "B","KB","MB","GB","TB"
    $i = 0
    $f = [double]$bytes
    while ($f -ge 1024 -and $i -lt $sizes.Length-1) { $f = $f / 1024; $i++ }
    "{0:N2} {1}" -f $f, $sizes[$i]
}

# Build report text
$lines = @()
$lines += "Top 10 largest files in: $zipPath"
$lines += ("-" * 80)
$idx = 1
foreach ($e in $entries) {
    $lines += ("{0,2}. {1}  [{2}]  ({3} bytes)" -f $idx, $e.FullName, (HumanSize $e.Length), $e.Length)
    $idx++
}

# Write and show
Set-Content -LiteralPath $reportPath -Value ($lines -join [Environment]::NewLine) -Encoding UTF8
Start-Process notepad.exe $reportPath
