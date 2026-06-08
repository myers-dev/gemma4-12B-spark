#!/usr/bin/env bash
# Open WebUI pointed at the local vLLM OpenAI endpoint. Reach it at http://<node>:8080
set -euo pipefail

docker rm -f open-webui 2>/dev/null || true

docker run -d --name open-webui --network host \
  -e "OPENAI_API_BASE_URL=http://localhost:8000/v1" \
  -e "OPENAI_API_KEY=x" \
  -e "WEBUI_AUTH=False" \
  -e "ENABLE_OLLAMA_API=False" \
  -v open-webui:/app/backend/data \
  ghcr.io/open-webui/open-webui:main

echo "Open WebUI starting on :8080 -> vLLM :8000"
