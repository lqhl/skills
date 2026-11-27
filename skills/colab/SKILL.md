---
name: colab
description: >-
  Run GPU/TPU workloads and manage remote Google Colab runtimes via the official
  `colab` CLI (`google-colab-cli`) and `rsync` over SSH. Use when a task needs
  cloud GPU/TPU acceleration (PyTorch/CUDA, Whisper transcription, PDF OCR,
  image/video generation, LLM fine-tuning/inference, heavy batch compute), or
  when checking Colab compute units, listing/stopping active sessions, or
  syncing project files with a Colab VM.
---

# Colab GPU Operator

Use the official `colab` CLI (`google-colab-cli`) to run on-demand GPU/TPU jobs on Google Colab without opening a browser.

## Prerequisites & Quick Verification

Before allocating compute, verify CLI availability, auth, and remaining Compute Units (CCU):

```bash
which colab && colab usage && colab sessions
```

- If `colab` is missing: `uv tool install google-colab-cli` (requires Python 3.12+).
- If auth fails (401/403): tell the user to run `colab usage` interactively to refresh OAuth (do **not** run `colab auth` — that is for VM-side GCP creds).
- In proxy environments, ensure `http_proxy` / `https_proxy` are present in the shell environment; `colab` inherits them automatically.

## Mental Model & Cost Discipline

- **Billing**: Every active runtime burns CCU continuously while connected, even when idle. Approximate burn rates: CPU ~0.07/hr, T4 ~1.2–1.6/hr, L4 ~1.7–3.0/hr, TPU v5e-1 ~4.5/hr, A100 ~5.4–10.6/hr, H100 ~18/hr.
- **Default accelerator choice**:
  - Prefer `T4` for lightweight GPU tasks (Whisper, OCR, small inference).
  - Prefer `L4` (24 GB VRAM) as the best price/performance default for heavier workloads.
  - Ask the user before provisioning `A100` or `H100` unless they explicitly requested it.
- **Kernel persistence**: Within a named session (`colab new -s <name>`), `colab exec` reattaches to the same live Jupyter kernel—imports and variables persist across calls until `colab restart-kernel` or `colab stop`.
- **Working directory**: Remote working directory is `/content`. Prefer absolute paths `/content/...`.
- **Never hang on TTY commands**: Agents must **not** invoke interactive commands (`colab repl`, `colab drivemount`, `colab auth`, or bare `colab ssh` without `-- CMD`).

## Core Workflows

### 1. Ephemeral One-Shot Job (Preferred — Auto-Cleans Up)

`colab run` provisions a VM, executes a local Python script (forwarding args), propagates exit codes, separates `[colab]` status logs to stderr and script output to stdout, and terminates the VM automatically (even on error):

```bash
colab run --gpu T4 ./job.py --arg1 value
```

Use `--keep -s <name>` only if you need to inspect or pull files afterward, and remember to `colab stop -s <name>`.

### 2. Multi-Step Named Session

Always pass an explicit `-s <name>`:

```bash
colab new -s work --gpu L4
colab install -s work faster-whisper
colab exec -s work -f ./step1.py
echo 'import torch; print(torch.cuda.get_device_name(0))' | colab exec -s work
colab status -s work
colab log -s work -n 20
```

For non-interactive shell commands on a running session:

```bash
colab ssh -s work -- ls -la /content
# Fallback if SSH hits 429/key issues:
echo '!nvidia-smi' | colab exec -s work
```

### 3. Syncing Files Between Local and Colab

- **Single files**:
  ```bash
  colab upload -s work ./input.pdf /content/input.pdf
  colab download -s work /content/output.md ./output.md
  ```
- **Project directories (`rsync` over `colab-*` SSH alias)**:
  If `~/.ssh/config` defines `Host colab-*` using `ProxyCommand ... colab ssh --proxy-mode -s "${0#colab-}"`:
  ```bash
  rsync -avz --exclude='.git' --exclude='.venv' ./proj/ colab-work:/content/proj/
  rsync -avz colab-work:/content/proj/outputs/ ./proj/outputs/
  ```
- **Large datasets / model weights (GB-scale)**:
  Avoid uploading gigabytes while a GPU VM is billing. Transfer to Google Drive first using the `gdrive` skill (`rclone copy ... gdrive:colab-workspace/...`), then have the user mount Drive or pull directly from Hugging Face Hub on the VM.

### 4. Port Forwarding (WebUIs like ComfyUI / TensorBoard)

Use official `colab ssh --proxy-mode` rather than third-party tunnels (ngrok/cloudflared violate Colab ToS):

```bash
ssh -L 8188:localhost:8188 colab-work
```

## Cleanup Checklist (Mandatory)

After finishing a named session, **always** stop it and confirm zero active sessions:

```bash
colab stop -s work && colab sessions
```

For parallel agent runs, isolate state with `--config /tmp/colab-<id>.json`.
