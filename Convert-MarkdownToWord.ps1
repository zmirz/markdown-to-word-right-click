param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$MarkdownPath,

    [switch]$NoOpen
)

$ErrorActionPreference = "Stop"

function Show-Message {
    param(
        [string]$Text,
        [string]$Title = "Markdown to Word"
    )

    try {
        Add-Type -AssemblyName PresentationFramework
        [System.Windows.MessageBox]::Show($Text, $Title) | Out-Null
    }
    catch {
        Write-Host "${Title}: $Text"
    }
}

function Get-PandocPath {
    $pandoc = Get-Command pandoc -ErrorAction SilentlyContinue
    if ($pandoc) {
        return $pandoc.Source
    }

    $candidatePaths = @(
        "$env:LOCALAPPDATA\Pandoc\pandoc.exe",
        "C:\Program Files\Pandoc\pandoc.exe",
        "C:\Program Files (x86)\Pandoc\pandoc.exe"
    )

    return $candidatePaths |
        Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } |
        Select-Object -First 1
}

try {
    if (-not (Test-Path -LiteralPath $MarkdownPath -PathType Leaf)) {
        Show-Message "Could not find this file:`n$MarkdownPath"
        exit 1
    }

    $extension = [System.IO.Path]::GetExtension($MarkdownPath)
    if ($extension -notin @(".md", ".markdown")) {
        Show-Message "This converter expects a .md or .markdown file:`n$MarkdownPath"
        exit 1
    }

    $pandocPath = Get-PandocPath
    if (-not $pandocPath) {
        Show-Message "Pandoc was not found. Install Pandoc, then try again.`n`nhttps://pandoc.org/installing.html"
        exit 1
    }

    $inputFile = Get-Item -LiteralPath $MarkdownPath
    $basePath = [System.IO.Path]::Combine(
        $inputFile.DirectoryName,
        [System.IO.Path]::GetFileNameWithoutExtension($inputFile.Name)
    )
    $outputPath = "$basePath.docx"

    if (Test-Path -LiteralPath $outputPath) {
        $outputPath = "$basePath-word.docx"
        $index = 2

        while (Test-Path -LiteralPath $outputPath) {
            $outputPath = "$basePath-word-$index.docx"
            $index++
        }
    }

    & $pandocPath $inputFile.FullName -o $outputPath

    if ($LASTEXITCODE -ne 0) {
        throw "Pandoc failed with exit code $LASTEXITCODE."
    }

    if (-not $NoOpen) {
        Start-Process -FilePath $outputPath
    }
}
catch {
    Show-Message "Could not convert the Markdown file:`n$($_.Exception.Message)"
    exit 1
}
