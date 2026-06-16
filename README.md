# Markdown to Word Right-Click

Convert Markdown files to Word documents from the Windows right-click menu.

This small utility adds a **Convert Markdown to Word** menu item for `.md` and `.markdown` files. It uses [Pandoc](https://pandoc.org/) to create a `.docx` file beside the original Markdown file, then opens the Word document automatically.

## Why

Microsoft Word opens Markdown as plain text, so formatting markers like `#`, `**bold**`, and `- bullets` remain visible. Pandoc converts those Markdown markers into real Word formatting.

## Requirements

- Windows 10 or Windows 11
- Microsoft Word, or another app that can open `.docx` files
- Pandoc installed

Install Pandoc with Windows Package Manager:

```powershell
winget install --id JohnMacFarlane.Pandoc
```

Close and reopen PowerShell after installing Pandoc if Windows does not recognize it right away.

## Install

Download this repository, then double-click:

```text
install.cmd
```

The installer copies the converter to:

```text
%LOCALAPPDATA%\MarkdownToWordRightClick
```

It adds the right-click menu only for the current Windows user. It does not require administrator access.

## Use

1. Right-click a `.md` or `.markdown` file.
2. Choose **Convert Markdown to Word**.
3. A `.docx` file is created in the same folder and opened automatically.

On Windows 11, the menu item may appear under **Show more options**.

If `notes.docx` already exists, the converter creates a safe alternate name such as `notes-word.docx` or `notes-word-2.docx`.

## Uninstall

Double-click:

```text
uninstall.cmd
```

This removes the right-click menu and deletes the copied converter from `%LOCALAPPDATA%`.

## Manual Conversion

You can also run the converter directly:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Convert-MarkdownToWord.ps1 "C:\path\to\file.md"
```

## License

MIT
