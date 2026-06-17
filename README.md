# Markdown Word Right-Click

Convert between Markdown and Word documents from the Windows right-click menu.

This small utility adds right-click menu items for Markdown and Word files:

- **Convert Markdown to Word** for `.md` and `.markdown` files
- **Convert Word to Markdown** for `.docx` files

It uses [Pandoc](https://pandoc.org/) to create the converted file beside the original, then opens the new file automatically.

## Why

Microsoft Word opens Markdown as plain text, so formatting markers like `#`, `**bold**`, and `- bullets` remain visible. Pandoc converts those Markdown markers into real Word formatting.

Pandoc can also turn Word documents back into clean GitHub-flavored Markdown. If a Word document contains images, they are extracted into a sibling media folder.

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

### Markdown to Word

1. Right-click a `.md` or `.markdown` file.
2. Choose **Convert Markdown to Word**.
3. A `.docx` file is created in the same folder and opened automatically.

On Windows 11, the menu item may appear under **Show more options**.

If `notes.docx` already exists, the converter creates a safe alternate name such as `notes-word.docx` or `notes-word-2.docx`.

### Word to Markdown

1. Right-click a `.docx` file.
2. Choose **Convert Word to Markdown**.
3. A `.md` file is created in the same folder and opened automatically.

If the Word document contains images, they are extracted into a folder such as:

```text
notes-media
```

If `notes.md` or `notes-media` already exists, the converter creates a safe alternate name such as `notes-markdown.md` and `notes-markdown-media`.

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

Or convert Word to Markdown:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Convert-WordToMarkdown.ps1 "C:\path\to\file.docx"
```

## License

MIT
