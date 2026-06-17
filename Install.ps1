$ErrorActionPreference = "Stop"

$appName = "MarkdownToWordRightClick"
$installDir = Join-Path $env:LOCALAPPDATA $appName
$markdownToWordSource = Join-Path $PSScriptRoot "Convert-MarkdownToWord.ps1"
$wordToMarkdownSource = Join-Path $PSScriptRoot "Convert-WordToMarkdown.ps1"
$markdownToWordTarget = Join-Path $installDir "Convert-MarkdownToWord.ps1"
$wordToMarkdownTarget = Join-Path $installDir "Convert-WordToMarkdown.ps1"

if (-not (Test-Path -LiteralPath $markdownToWordSource -PathType Leaf)) {
    throw "Could not find Convert-MarkdownToWord.ps1 beside Install.ps1."
}

if (-not (Test-Path -LiteralPath $wordToMarkdownSource -PathType Leaf)) {
    throw "Could not find Convert-WordToMarkdown.ps1 beside Install.ps1."
}

New-Item -ItemType Directory -Force -Path $installDir | Out-Null
Copy-Item -LiteralPath $markdownToWordSource -Destination $markdownToWordTarget -Force
Copy-Item -LiteralPath $wordToMarkdownSource -Destination $wordToMarkdownTarget -Force

$markdownToWordCommand = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' + $markdownToWordTarget + '" "%1"'
$wordToMarkdownCommand = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' + $wordToMarkdownTarget + '" "%1"'
$markdownExtensions = @(".md", ".markdown")

foreach ($extension in $markdownExtensions) {
    $menuKey = "HKCU:\Software\Classes\SystemFileAssociations\$extension\shell\ConvertMarkdownToWord"
    $commandKey = Join-Path $menuKey "command"

    New-Item -Path $menuKey -Force | Out-Null
    Set-Item -Path $menuKey -Value "Convert Markdown to Word"
    New-ItemProperty -Path $menuKey -Name "Icon" -Value "C:\Windows\System32\shell32.dll,-154" -PropertyType String -Force | Out-Null

    New-Item -Path $commandKey -Force | Out-Null
    Set-Item -Path $commandKey -Value $markdownToWordCommand
}

$wordMenuKey = "HKCU:\Software\Classes\SystemFileAssociations\.docx\shell\ConvertWordToMarkdown"
$wordCommandKey = Join-Path $wordMenuKey "command"

New-Item -Path $wordMenuKey -Force | Out-Null
Set-Item -Path $wordMenuKey -Value "Convert Word to Markdown"
New-ItemProperty -Path $wordMenuKey -Name "Icon" -Value "C:\Windows\System32\shell32.dll,-152" -PropertyType String -Force | Out-Null

New-Item -Path $wordCommandKey -Force | Out-Null
Set-Item -Path $wordCommandKey -Value $wordToMarkdownCommand

Write-Host "Installed Markdown and Word right-click converters."
Write-Host "Right-click a .md/.markdown file and choose Convert Markdown to Word."
Write-Host "Right-click a .docx file and choose Convert Word to Markdown."
