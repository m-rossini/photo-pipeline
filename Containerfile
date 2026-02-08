# =====================================================
# Base stage: common for dev & run
# =====================================================
FROM python:3.12-slim AS base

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
# Google Takeout helper (replace with the actual project you choose)
RUN pip install --no-cache-dir google-photos-takeout-helper

# ----------------------
# Common workdir
# ----------------------
WORKDIR /app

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
