# diarium

Scripts and utilities for exporting and converting [Diarium](https://diariumapp.com/en) journal entries to Markdown format.

## Table of Contents

- [Requirements](#requirements)
- [Quick Start](#quick-start)
- [Configuration](#configuration)
- [Usage](#usage)
  - [Overwrite Parameter](#overwrite-parameter)
  - [FFmpegMovToMp4 Parameter](#ffmpegmovtomp4-parameter)
  - [CleanupOnSuccess Parameter](#cleanuponsuccess-parameter)
- [ConvertToMarkdown.ps1](#convertttomarkdownps1)
- [Output Format](#output-format)
- [Troubleshooting](#troubleshooting)

## Requirements

- Windows PC with PowerShell 5.0 or later
- Diarium application installed (for exporting)
- Access to the folder where you export your Diarium backups

## Quick Start

1. Clone this repository
2. Copy and configure your settings:
   ```powershell
   cd src
   cp config.template.psd1 config.psd1
   # Edit config.psd1 with your settings
   ```
3. Run the script:
   ```powershell
   .\ConvertToMarkdown.ps1
   ```

## Configuration

Create a `config.psd1` file in the `/src` folder by copying `config.template.psd1`:

```powershell
@{
    ZipFolder = 'C:\Users\you\Backup\Diarium'
    Overwrite = $true
    FFmpegMovToMp4 = $false
    CleanupOnSuccess = $true
}
```

**Settings:**
- `ZipFolder` (required): The folder where you export your Diarium zip files
- `Overwrite` (optional, default: `$true`): If `$true`, overwrites existing markdown files. If `$false`, skips existing markdown files and logs them as skipped
- `FFmpegMovToMp4` (optional, default: `$false`): If `$true`, converts `.mov` attachments to `.mp4` with `ffmpeg` when available. If `ffmpeg` is not found, `.mov` files are copied as-is
- `CleanupOnSuccess` (optional, default: `$true`): If `$true`, automatically deletes temporary files (`.zip.converted`, `.json`, and `*-media` folders) after successful conversion. If `$false`, keeps these files for inspection or reprocessing

## Usage

Run the script from PowerShell in the `/src` directory:

```powershell
# Default: Overwrite existing files
.\ConvertToMarkdown.ps1

# Or with explicit folder path
.\ConvertToMarkdown.ps1 -ZipFolder 'C:\Users\you\Backup\Diarium'

# Overwrite all markdown files
.\ConvertToMarkdown.ps1 -Overwrite $true

# Convert .mov attachments to .mp4 with ffmpeg (if available)
.\ConvertToMarkdown.ps1 -FFmpegMovToMp4 $true

# Disable cleanup to keep temporary files
.\ConvertToMarkdown.ps1 -CleanupOnSuccess $false
```

The script will:
1. Scan your `ZipFolder` for Diarium exports
2. Extract contents from zip files
3. Convert entries to Markdown format
4. Organize by date in `Diarium\YYYY\MM` folders
5. Include attachments and location data
6. Clean up temporary files (if `CleanupOnSuccess` is enabled)

### Overwrite Parameter

The script supports an optional `Overwrite` parameter to control whether existing markdown files should be recreated:

| Setting | Behavior |
|---------|----------|
| `-Overwrite $false` | Skips existing markdown files; only creates new entry files |
| `-Overwrite $true` | Recreates markdown files, overwriting existing ones |

**Examples:**

```powershell
# Overwrite existing files (default behavior)
.\ConvertToMarkdown.ps1

# Force overwrite all files
.\ConvertToMarkdown.ps1 -Overwrite $true

# Or configure in config.psd1
# Edit config.psd1 and set: Overwrite = $true
# Then run: .\ConvertToMarkdown.ps1
```

Attachments are now only copied/created when missing. Existing attachment files are always skipped.

When files are skipped, they are logged to the console with format: `Skipped: C:\path\to\file.md`

### FFmpegMovToMp4 Parameter

The optional `FFmpegMovToMp4` parameter controls whether `.mov` attachments are converted to `.mp4`:

| Setting | Behavior |
|---------|----------|
| `-FFmpegMovToMp4 $false` | Keeps `.mov` attachments without conversion (default) |
| `-FFmpegMovToMp4 $true` | Converts `.mov` attachments to `.mp4` when `ffmpeg` is available |

FFmpeg must be installed and available on `PATH`. If FFmpeg is not found or a conversion fails, the script keeps the original `.mov` attachment.

Converting `.mov` attachments to `.mp4` is necessary to embed the videos in the Markdown file so they can be played directly. Without conversion, `.mov` videos are only linked to from the Markdown.

Install FFmpeg from PowerShell or Command Prompt with [WinGet](https://learn.microsoft.com/windows/package-manager/winget/):

```powershell
winget install --id Gyan.FFmpeg --exact
```

Open a new terminal after installation, then verify that FFmpeg is available:

```powershell
ffmpeg -version
```

**Examples:**

```powershell
# Convert MOV attachments when FFmpeg is available
.\ConvertToMarkdown.ps1 -FFmpegMovToMp4 $true

# Keep MOV attachments without conversion
.\ConvertToMarkdown.ps1 -FFmpegMovToMp4 $false

# Or configure in config.psd1
# Edit config.psd1 and set: FFmpegMovToMp4 = $true
# Then run: .\ConvertToMarkdown.ps1
```

### CleanupOnSuccess Parameter

The script supports an optional `CleanupOnSuccess` parameter to control whether temporary extraction files should be cleaned up after successful conversion:

| Setting | Behavior |
|---------|----------|
| `-CleanupOnSuccess $true` | Deletes temporary files (`.zip.converted`, `.json`, `*-media` folders) after successful conversion |
| `-CleanupOnSuccess $false` | Keeps temporary files for inspection or manual processing |

Cleanup only occurs when **all** of the following conditions are met:
1. `CleanupOnSuccess` is set to `$true`
2. No entry markdown files failed to write
3. No attachment files failed to copy

If any processing errors occur, cleanup is automatically skipped and you'll see a warning message.

**Examples:**

```powershell
# Default behavior: cleanup enabled
.\ConvertToMarkdown.ps1

# Keep temporary files
.\ConvertToMarkdown.ps1 -CleanupOnSuccess $false

# Or configure in config.psd1
# Edit config.psd1 and set: CleanupOnSuccess = $true (or $false)
# Then run: .\ConvertToMarkdown.ps1
```

## ConvertToMarkdown.ps1

This script automates the conversion of exported Diarium entries into organized Markdown files with the following features:

- **Date-based Organization**: Entries organized by year and month
- **Attachments**: Extracted and linked from entries
- **Location Data**: Preserved from original entries
- **Markdown Format**: Easy to read and version-control friendly

### Export Settings

When exporting from Diarium, ensure you use these settings:

1. **Format**: Save as JSON (not DOCX or other formats)
2. **Attachments**: Check "Create separate files for attachments"

![Export options](export-opts.png "Export options")

## Output Format

The script creates the following directory structure:

```
Diarium\
├── 2024\
│   ├── 01\
│   │   ├── 2024-01-15.md
│   │   ├── 2024-01-20.md
│   │   └── attachments\
│   └── 02\
│       └── 2024-02-10.md
└── ...
```

Each `.md` file contains your journal entry with metadata (location, date, attachments).

## Troubleshooting

**Issue**: Script can't find the zip files
- **Solution**: Verify the `ZipFolder` path in `config.psd1` is correct and contains exported Diarium zip files

**Issue**: Attachments not extracted
- **Solution**: When exporting from Diarium, ensure "Create separate files for attachments" is checked

**Issue**: Permission denied errors
- **Solution**: Ensure you have read/write permissions to the `ZipFolder` and destination directories

**Issue**: Files not being created when expected
- **Solution**: Check if files already exist. Markdown files follow the `Overwrite` setting (`$true` by default). Attachments are only copied when missing; delete an attachment file manually if you need to recreate it


