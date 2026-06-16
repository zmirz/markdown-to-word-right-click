$ErrorActionPreference = "Stop"

$appName = "MarkdownToWordRightClick"
$installDir = Join-Path $env:LOCALAPPDATA $appName
$sourceScript = Join-Path $PSScriptRoot "Convert-MarkdownToWord.ps1"
$targetScript = Join-Path $installDir "Convert-MarkdownToWord.ps1"

if (-not (Test-Path -LiteralPath $sourceScript -PathType Leaf)) {
    throw "Could not find Convert-MarkdownToWord.ps1 beside Install.ps1."
}

New-Item -ItemType Directory -Force -Path $installDir | Out-Null
Copy-Item -LiteralPath $sourceScript -Destination $targetScript -Force

$command = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' + $targetScript + '" "%1"'
$extensions = @(".md", ".markdown")

foreach ($extension in $extensions) {
    $menuKey = "HKCU:\Software\Classes\SystemFileAssociations\$extension\shell\ConvertMarkdownToWord"
    $commandKey = Join-Path $menuKey "command"

    New-Item -Path $menuKey -Force | Out-Null
    Set-Item -Path $menuKey -Value "Convert Markdown to Word"
    New-ItemProperty -Path $menuKey -Name "Icon" -Value "C:\Windows\System32\shell32.dll,-154" -PropertyType String -Force | Out-Null

    New-Item -Path $commandKey -Force | Out-Null
    Set-Item -Path $commandKey -Value $command
}

Write-Host "Installed Markdown to Word right-click menu."
Write-Host "Right-click a .md or .markdown file and choose Convert Markdown to Word."
