# Photo Pipeline

A comprehensive Google Photos migration and organization pipeline. This project provides tools to extract and balance Google Takeout archives, preparing your photos for migration to alternative photo management services.

## Table of Contents

- [Project Overview](#project-overview)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Running via Container](#running-via-container)
  - [Using Docker](#using-docker)
  - [Using Podman](#using-podman)
- [Developer Setup](#developer-setup)
  - [Creating a Developer Container](#creating-a-developer-container)
  - [Attaching VS Code](#attaching-vs-code)
  - [Running Commands in Dev Container](#running-commands-in-dev-container)
- [Available Commands](#available-commands)
- [Pipeline Workflow](#pipeline-workflow)
- [Directory Structure](#directory-structure)
- [Project Scripts](#project-scripts)
- [Troubleshooting](#troubleshooting)

## Project Overview

The Photo Pipeline processes Google Takeout exports to extract and balance photos. It includes:

- **`google-photo-balancer`**: CLI tool for balancing and organizing extracted photos
- **Google Takeout Pipeline**: End-to-end workflow for extracting and organizing photos
- Multi-stage container build supporting both production and development workflows

## Prerequisites

### For Container Execution

You need **either** Docker or Podman installed:

- **Docker**: [Install Docker](https://docs.docker.com/get-docker/)
- **Podman**: [Install Podman](https://podman.io/getting-started/installation)

The Makefile uses Podman by default, but you can substitute `podman` with `docker` in any command.

### System Requirements

- Python 3.13 or higher
- Linux, macOS, or WSL2 on Windows
- At least 2 GB free disk space for images and working data

### Dependencies (pre-installed in container)

- `exiftool`: Image metadata handling
- `jq`: JSON processing
- `unzip`, `tar`: Archive extraction
- `git`: Version control

## Quick Start

### Running the Pipeline (Production)

```bash
# Build both dev and run images
make build

# Run the pipeline with your data
make start-run ARGS="/data/photo-pipeline/sources/google/takeout_zips /data/photo-pipeline/sources/google/extracted /data/photo-pipeline/work/google/balanced"
```

### Starting Development Environment

```bash
# Build dev image
make build-dev

# Start interactive dev container
make start-dev

# Attach with VS Code (see Developer Setup section)
```

## Running via Container

### Using Docker

#### Building Images

```bash
# Build dev image
docker build --target dev -t photo-pipeline-dev .

# Build run image
docker build --target run -t photo-pipeline-run .

# Build both
docker build --target dev -t photo-pipeline-dev . && \
docker build --target run -t photo-pipeline-run .
```

#### Running the Pipeline

```bash
docker run --rm \
  -v $(pwd)/data:/data/photo-pipeline:Z \
  photo-pipeline-run \
  /data/photo-pipeline/sources/google/takeout_zips \
  /data/photo-pipeline/sources/google/extracted \
  /data/photo-pipeline/work/google/balanced
```

#### Interactive Container

```bash
docker run -it \
  -v $(pwd)/data:/data/photo-pipeline:Z \
  -v $(pwd):/app:Z \
  photo-pipeline-dev bash
```

### Using Podman

#### Building Images

```bash
# Build dev image
podman build --target dev -t photo-pipeline-dev .

# Build run image
podman build --target run -t photo-pipeline-run .

# Build both
podman build --target dev -t photo-pipeline-dev . && \
podman build --target run -t photo-pipeline-run .
```

#### Running the Pipeline

```bash
podman run --rm \
  -v $(pwd)/data:/data/photo-pipeline:Z \
  photo-pipeline-run \
  /data/photo-pipeline/sources/google/takeout_zips \
  /data/photo-pipeline/sources/google/extracted \
  /data/photo-pipeline/work/google/balanced
```

#### Interactive Container

```bash
podman run -it \
  -v $(pwd)/data:/data/photo-pipeline:Z \
  -v $(pwd):/app:Z \
  photo-pipeline-dev bash
```

### Using Make (Podman)

The project includes a Makefile with convenient targets. All Make targets use Podman by default.

```bash
# View all available targets
make help

# Build images
make build          # Build both dev and run
make build-dev      # Build only dev
make build-run      # Build only run

# Start containers
make start-dev      # Start interactive dev container
make start-run      # Start pipeline (background)

# Stop containers
make stop-dev       # Stop dev container
make stop-run       # Stop pipeline

# Clean up
make clean-dev      # Remove dev container
make clean-run      # Remove run container
make nuke-dev       # Remove dev container + image
make nuke-run       # Remove run container + image

# Run pipeline
make run-pipeline   # Execute the full pipeline
```

## Developer Setup

### Creating a Developer Container

The developer container is a long-running, interactive environment with development tools pre-installed (vim, less, htop, ping, make).

#### Using Make

```bash
# Build the dev image
make build-dev

# Start the dev container
make start-dev
```

The dev container will:
- Mount your project code at `/app` (read/write)
- Mount data volume at `/data/photo-pipeline`
- Run with hostname `photo-pipeline-dev`
- Stay running in the background (not auto-exit)

#### Using Docker/Podman Directly

With Docker:
```bash
docker run -it -d \
  --name photo-pipeline-dev \
  -v $(pwd)/data:/data/photo-pipeline:Z \
  -v $(pwd):/app:Z \
  -h photo-pipeline-dev \
  -w /app \
  photo-pipeline-dev
```

With Podman:
```bash
podman run -it -d \
  --name photo-pipeline-dev \
  -v $(pwd)/data:/data/photo-pipeline:Z \
  -v $(pwd):/app:Z \
  -h photo-pipeline-dev \
  -w /app \
  photo-pipeline-dev
```

### Attaching VS Code

VS Code's "Dev Containers" extension makes it easy to develop inside containers.

#### Method 1: Using Dev Containers Extension

1. **Install the Extension**
   - Open VS Code
   - Go to Extensions (Ctrl+Shift+X / Cmd+Shift+X)
   - Search for "Dev Containers" by Microsoft
   - Install it

2. **Attach to Running Container**
   - Open Command Palette (Ctrl+Shift+P / Cmd+Shift+P)
   - Type "Dev Containers: Attach to Running Container"
   - Select `photo-pipeline-dev`

3. **Or Create from Dockerfile**
   - Open Command Palette
   - Type "Dev Containers: Reopen in Container"
   - Follow the prompts

#### Method 2: Using Remote Containers

1. Open the project folder in VS Code
2. Click the "Dev Container" indicator in the bottom left corner
3. Choose "Reopen in Container"
4. Select the `photo-pipeline-dev` image

#### Method 3: Manual SSH/SSH-over-Docker

For advanced setups, you can configure VS Code Remote - SSH to connect to a container:

```bash
# In the container, ensure SSH is available or use docker exec
docker exec -it photo-pipeline-dev bash

# Or with Podman
podman exec -it photo-pipeline-dev bash
```

### Running Commands in Dev Container

Once attached, you can run commands directly in VS Code's terminal:

```bash
# Install/update dependencies
pip install -e .

# Run the CLI tool
google-photo-balancer -i /data/photos -o /data/output

# Run pipeline scripts
bash /app/scripts/run-google-pipeline.sh <takeout_dir> <extracted_dir> <balanced_dir>

# Make targets
make help
make run-pipeline
```

### Debugging

With VS Code attached, you can:
- Set breakpoints directly in the editor
- Use Python Debugger (built-in or with extensions like Pylance)
- View logs in real-time
- Edit files with live reload

Example: Adding a Python debugger

```python
import pdb; pdb.set_trace()  # Set breakpoint
```

Or use VS Code's debugger by creating `.vscode/launch.json`:

```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Python: google-photo-balancer",
            "type": "python",
            "request": "launch",
            "module": "photo_pipeline.google_photo_balancer",
            "args": [
                "-i", "/data/photo-pipeline/sources/google/extracted",
                "-o", "/data/photo-pipeline/work/google/balanced"
            ]
        }
    ]
}
```

## Available Commands

### CLI Tools

#### google-photo-balancer

Balance and organize extracted Google Photos:

```bash
google-photo-balancer \
  -i <input_directory> \
  -o <output_directory> \
  [--log-level {DEBUG,INFO,WARNING,ERROR,CRITICAL}] \
  [--preserve-dirs]
```

**Options:**
- `-i, --input` (required): Input directory with extracted Google Photos
- `-o, --output` (required): Output directory for balanced photos
- `--log-level`: Logging verbosity (default: INFO)
- `--preserve-dirs`: Preserve original directory structure

**Example:**

```bash
google-photo-balancer \
  -i /data/photo-pipeline/sources/google/extracted \
  -o /data/photo-pipeline/work/google/balanced \
  --log-level DEBUG \
  --preserve-dirs
```

### Shell Scripts

#### run-google-pipeline.sh

Complete end-to-end pipeline:

```bash
bash /app/scripts/run-google-pipeline.sh <takeout_dir> <extracted_dir> <balanced_dir>
```

**Arguments:**
1. `<takeout_dir>`: Directory containing Google Takeout `.tgz` files
2. `<extracted_dir>`: Directory for extracted archives
3. `<balanced_dir>`: Directory for balanced output

**Example:**

```bash
bash /app/scripts/run-google-pipeline.sh \
  /data/photo-pipeline/sources/google/takeout_zips \
  /data/photo-pipeline/sources/google/extracted \
  /data/photo-pipeline/work/google/balanced
```

#### extract-google-takeout.sh

Extract Google Takeout archives:

```bash
bash /app/scripts/extract-google-takeout.sh <takeout_dir> <extracted_dir>
```

#### balance-google-photos.sh

Balance extracted photos:

```bash
bash /app/scripts/balance-google-photos.sh <extracted_dir> <balanced_dir>
```

## Pipeline Workflow

The pipeline executes the following steps:

```
1. INPUT: Google Takeout .tgz archives
   ↓
2. EXTRACT: Decompress archives to file system
   ↓
3. BALANCE: Organize and balance photos
   ↓
4. OUTPUT: Balanced photos ready for migration
```

### Data Directory Structure (Example)

```
/data/photo-pipeline/
├── sources/
│   └── google/
│       ├── takeout_zips/          # Input: .tgz files
│       └── extracted/             # Step 1 output
├── work/
│   └── google/
│       └── balanced/              # Final output
└── logs/                           # Optional: pipeline logs
```

## Directory Structure

```
photo-pipeline/
├── Containerfile                  # Multi-stage Docker/Podman build
├── Makefile                       # Development convenience targets
├── README.md                      # This file
├── containers/
│   ├── entrypoint-dev.sh         # Dev container startup
│   └── entrypoint-run.sh         # Run container startup
├── scripts/
│   ├── run-google-pipeline.sh    # Main pipeline orchestrator
│   ├── extract-google-takeout.sh # Extraction step
│   ├── balance-google-photos.sh  # Balancing step
│   └── lib.sh                    # Shared shell utilities
└── src/
    ├── pyproject.toml            # Python project config
    └── photo_pipeline/
        ├── __init__.py
        ├── google_photo_balancer.py  # Python CLI tool
        └── __pycache__/
```

## Project Scripts

### lib.sh

Provides common logging and utility functions:

- `log_info()`: Log info messages
- `log_error()`: Log errors
- `log_warn()`: Log warnings
- `log_success()`: Log success messages

Usage in scripts:

```bash
source "$SCRIPT_DIR/lib.sh"
info "Processing started"
error "Something went wrong"
success "Completed!"
```

## Troubleshooting

### Container Not Starting

**Error**: `Error response from daemon: ... no such file or directory`

**Solution**: Ensure volumes exist:

```bash
mkdir -p data/photo-pipeline/{sources/google/takeout_zips,sources/google/extracted,work/google/balanced}
```

### Permission Denied on Files

**Error**: `Permission denied` when accessing mounted volumes

**Solution**: The `:Z` flag on volume mounts handles SELinux permissions. If using AppArmor or on macOS:

```bash
# Remove :Z flag
docker run -v $(pwd)/data:/data photo-pipeline-dev
```

### Container Exits Immediately

**Error**: Dev container starts and exits immediately

**Solution**: Dev container should stay running. Check logs:

```bash
docker logs photo-pipeline-dev

# Or restart:
docker restart photo-pipeline-dev
```

### VS Code Can't Connect to Container

**Error**: "Failed to connect to container"

**Solution**:
1. Ensure Dev Containers extension is installed
2. Verify container is running: `docker ps`
3. Try re-attaching from command palette
4. Check container logs: `docker logs photo-pipeline-dev`

### Out of Disk Space

**Error**: `No space left on device`

**Solution**: Clean up container images and data:

```bash
# Remove stopped containers
docker container prune -f

# Remove unused images
docker image prune -f

# Remove unused volumes
docker volume prune -f

# Or with Podman
podman container prune -f
podman image prune -f
podman volume prune -f
```

### Performance Issues

**Symptoms**: Slow file operations, high CPU

**Solution**:
- Use native volumes (avoid WSL2 cross-filesystem mounts)
- Allocate more resources to Docker/Podman in settings
- Use `.dockerignore` to exclude unnecessary files

### Debugging Pipeline Issues

Enable debug logging:

```bash
google-photo-balancer \
  -i /data/input \
  -o /data/output \
  --log-level DEBUG
```

Check container logs:

```bash
docker logs photo-pipeline-run

# Or follow logs in real-time
docker logs -f photo-pipeline-run
```

## Contributing

When modifying the project:

1. Make changes in the attached dev container
2. Test locally with `make build && make start-run`
3. Update documentation if behavior changes
4. Use meaningful commit messages

## License

[Add your license information here]

## Support

For issues, questions, or contributions, please:
- Check the [Troubleshooting](#troubleshooting) section
- Review Docker/Podman logs
- Consult the Makefile for available targets
