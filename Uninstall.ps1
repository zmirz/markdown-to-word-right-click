$ErrorActionPreference = "Stop"

$appName = "MarkdownToWordRightClick"
$installDir = Join-Path $env:LOCALAPPDATA $appName
$extensions = @(".md", ".markdown")

foreach ($extension in $extensions) {
    $menuKey = "HKCU:\Software\Classes\SystemFileAssociations\$extension\shell\ConvertMarkdownToWord"

    if (Test-Path -LiteralPath $menuKey) {
        Remove-Item -LiteralPath $menuKey -Recurse -Force
    }
}

if (Test-Path -LiteralPath $installDir) {
    Remove-Item -LiteralPath $installDir -Recurse -Force
}

Write-Host "Removed Markdown to Word right-click menu."
