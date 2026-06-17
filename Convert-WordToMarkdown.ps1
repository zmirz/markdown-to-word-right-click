param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$WordPath,

    [switch]$NoOpen
)

$ErrorActionPreference = "Stop"

function Show-Message {
    param(
        [string]$Text,
        [string]$Title = "Word to Markdown"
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
    if (-not (Test-Path -LiteralPath $WordPath -PathType Leaf)) {
        Show-Message "Could not find this file:`n$WordPath"
        exit 1
    }

    $extension = [System.IO.Path]::GetExtension($WordPath)
    if ($extension -ne ".docx") {
        Show-Message "This converter expects a .docx file:`n$WordPath"
        exit 1
    }

    $pandocPath = Get-PandocPath
    if (-not $pandocPath) {
        Show-Message "Pandoc was not found. Install Pandoc, then try again.`n`nhttps://pandoc.org/installing.html"
        exit 1
    }

    $inputFile = Get-Item -LiteralPath $WordPath
    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($inputFile.Name)
    $outputStem = $baseName
    $outputPath = [System.IO.Path]::Combine($inputFile.DirectoryName, "$outputStem.md")
    $mediaFolder = [System.IO.Path]::Combine($inputFile.DirectoryName, "$outputStem-media")

    if ((Test-Path -LiteralPath $outputPath) -or (Test-Path -LiteralPath $mediaFolder)) {
        $outputStem = "$baseName-markdown"
        $outputPath = [System.IO.Path]::Combine($inputFile.DirectoryName, "$outputStem.md")
        $mediaFolder = [System.IO.Path]::Combine($inputFile.DirectoryName, "$outputStem-media")
        $index = 2

        while ((Test-Path -LiteralPath $outputPath) -or (Test-Path -LiteralPath $mediaFolder)) {
            $outputStem = "$baseName-markdown-$index"
            $outputPath = [System.IO.Path]::Combine($inputFile.DirectoryName, "$outputStem.md")
            $mediaFolder = [System.IO.Path]::Combine($inputFile.DirectoryName, "$outputStem-media")
            $index++
        }
    }

    Push-Location -LiteralPath $inputFile.DirectoryName
    try {
        $outputFileName = [System.IO.Path]::GetFileName($outputPath)
        $mediaFolderName = [System.IO.Path]::GetFileName($mediaFolder)
        & $pandocPath $inputFile.Name -t gfm -o $outputFileName "--extract-media=$mediaFolderName"
    }
    finally {
        Pop-Location
    }

    if ($LASTEXITCODE -ne 0) {
        throw "Pandoc failed with exit code $LASTEXITCODE."
    }

    if (-not $NoOpen) {
        Start-Process -FilePath $outputPath
    }
}
catch {
    Show-Message "Could not convert the Word file:`n$($_.Exception.Message)"
    exit 1
}
