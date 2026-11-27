---
name: gdrive
description: >-
  Manage, upload, download, sync, and inspect files on Google Drive using
  `rclone` (`gdrive:` remote). Use when transferring large datasets or model
  weights for Colab (`gdrive:colab-workspace`), backing up local files to
  Google Drive, checking Drive quota/folders, or moving files between local
  storage and Google Drive.
---

# Google Drive Operator (`rclone`)

Operate Google Drive via `rclone` for fast, scriptable transfers, Colab large-file staging, and cloud backups.

## Prerequisites & Quick Verification

Check available remotes and Drive quota before running transfers:

```bash
rclone listremotes && rclone about gdrive:
```

- Default remote name is `gdrive:` (if a different Drive remote name appears in `rclone listremotes`, use that one).
- If `gdrive:` is missing or auth expired on a headless/SSH machine, instruct the user to forward port `53682` from their browser machine:
  ```bash
  ssh -L 53682:127.0.0.1:53682 <user>@<host>
  rclone config create gdrive drive
  ```
- In proxy environments, `rclone` respects `http_proxy` / `https_proxy`.

## Conventions

- **Colab shared workspace**: `gdrive:colab-workspace/` (maps to `/content/drive/MyDrive/colab-workspace/` when mounted in Colab).
- Stage large datasets and checkpoints to `gdrive:colab-workspace/` **before** spinning up a billable Colab GPU runtime, and pull outputs back **after** stopping the GPU runtime.

## Safe Command Patterns

### Inspect & Browse

```bash
rclone lsd gdrive:                           # Top-level directories
rclone ls gdrive:colab-workspace             # Files with sizes
rclone size gdrive:colab-workspace           # Total size and object count
rclone about gdrive:                         # Storage quota (Total/Used/Free)
```

### Upload & Download (`copy` is default and safe)

`rclone copy` only adds or updates files and **never deletes** extra files at the destination:

```bash
# Local -> Drive
rclone copy ./local-dir gdrive:colab-workspace/local-dir --progress

# Drive -> Local
rclone copy gdrive:colab-workspace/outputs ./outputs --progress

# Single file upload / download
rclone copyto ./report.pdf gdrive:colab-workspace/report.pdf --progress
rclone copyto gdrive:colab-workspace/report.pdf ./report.pdf --progress

# Stream small text directly without temp files
echo "hello" | rclone rcat gdrive:colab-workspace/note.txt
rclone cat gdrive:colab-workspace/note.txt
```

### Performance Flags (Large Transfers)

For many files or large blobs, add `--transfers 8 --checkers 16 --fast-list --progress` (skip `--fast-list` if memory-constrained on huge trees).

## Safety Guardrails (Mandatory)

- **Never run `rclone sync`, `rclone delete`, `rclone purge`, or `rclone move` without explicit user confirmation.**
- Before any `rclone sync`, **always** run with `--dry-run` first and show the user what would be deleted or overwritten:
  ```bash
  rclone sync ./src gdrive:target --dry-run
  ```
- Never print or commit `~/.config/rclone/rclone.conf` (contains OAuth tokens).
- If `rclone` warns about the shared `client_id` rate-limiting or retirement during heavy usage, suggest configuring a personal GCP OAuth `client_id` in `rclone.conf`.
