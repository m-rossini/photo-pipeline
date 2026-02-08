
#!/usr/bin/env bash
set -euo pipefail

echo "🚀 Photo Pipeline RUN container"
echo "Starting pipeline at $(date)"

exec /app/scripts/run_google_pipeline.sh
