# pip-check-venv

Bash script to audit and check outdated packages in Python virtual environments.

## Requirements

- Python 3
- bash

## Installation

Copy `pip-check-venv.sh` to a directory on your `PATH`:

```bash
cp pip-check-venv.sh /usr/local/bin/pip-check-venv
```

On first run, the script automatically installs `pip-audit` into its own isolated venv at `~/.venv-pip-check`.

## Usage

```
pip-check-venv <command> [path] [options]
```

### Commands

| Command | Description |
|---------|-------------|
| `audit` | Check venv packages for known vulnerabilities |
| `outdated` | List outdated packages in venv |
| `self-check` | Check this tool's own venv for outdated packages |
| `self-update` | Reinstall this tool's venv from scratch |

### Arguments

- `path` — path to venv directory (default: auto-detects `.venv`, then `venv`, then `.`)

### Options (`audit` only)

- `--ignore-vuln ID` — ignore given vulnerability ID, e.g. `PYSEC-2026-2132` (repeatable)

## Examples

```bash
# Audit the venv in the current directory
pip-check-venv audit

# Audit a specific venv
pip-check-venv audit /path/to/.venv

# Audit, ignoring specific vulnerabilities
pip-check-venv audit --ignore-vuln PYSEC-2026-2132
pip-check-venv audit .venv --ignore-vuln PYSEC-2026-2132 --ignore-vuln PYSEC-2025-1111

# List outdated packages
pip-check-venv outdated .venv

# Update pip-audit itself
pip-check-venv self-update
```
