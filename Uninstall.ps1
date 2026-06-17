$ErrorActionPreference = "Stop"

$appName = "MarkdownToWordRightClick"
$installDir = Join-Path $env:LOCALAPPDATA $appName
$menuKeys = @(
    "HKCU:\Software\Classes\SystemFileAssociations\.md\shell\ConvertMarkdownToWord",
    "HKCU:\Software\Classes\SystemFileAssociations\.markdown\shell\ConvertMarkdownToWord",
    "HKCU:\Software\Classes\SystemFileAssociations\.docx\shell\ConvertWordToMarkdown"
)

foreach ($menuKey in $menuKeys) {
    if (Test-Path -LiteralPath $menuKey) {
        Remove-Item -LiteralPath $menuKey -Recurse -Force
    }
}

if (Test-Path -LiteralPath $installDir) {
    Remove-Item -LiteralPath $installDir -Recurse -Force
}

Write-Host "Removed Markdown and Word right-click converters."
