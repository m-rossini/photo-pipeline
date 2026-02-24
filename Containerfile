# =====================================================
# Base stage: common for dev & run
# =====================================================
FROM python:3.13-slim AS base

# ----------------------
# System dependencies
# ----------------------
RUN apt-get update && apt-get install -y \
    unzip \
    tar \
    jq \
    exiftool \
    git \
    && rm -rf /var/lib/apt/lists/*

# ----------------------
# Python dependencies
# ----------------------
# Install project dependencies from pyproject.toml
COPY src/pyproject.toml /app/pyproject.toml
COPY src/photo_pipeline /app/photo_pipeline
WORKDIR /app
RUN pip install --no-cache-dir . && \
    pip uninstall -y google-photos-takeout-helper

# ----------------------
# Add project scripts (optional, may bind from host in dev)
# ----------------------
COPY scripts/ ./scripts

# =====================================================
# Development stage
# =====================================================
FROM base AS dev

# Install extra dev tools
RUN apt-get update && apt-get install -y \
    vim \
    less \
    htop \
    iputils-ping \
    make \
    && rm -rf /var/lib/apt/lists/*

# Entrypoint for dev container
CMD ["/bin/bash"]

# =====================================================
# Run stage
# =====================================================
FROM base AS run

# Copy runtime scripts
COPY scripts/ /app/scripts
WORKDIR /app

# Ensure the main pipeline script is executable
RUN chmod +x /app/scripts/run-google-pipeline.sh

# Default entrypoint
ENTRYPOINT ["/app/scripts/run-google-pipeline.sh"]
