#!/usr/bin/env bash
# Serve Gemma 4 12B (unified multimodal) on a single DGX Spark via vLLM, OpenAI endpoint.
# Uses the DGX-Spark preview image that supports Gemma4UnifiedForConditionalGeneration.
set -euo pipefail

IMAGE=vllm/vllm-openai:gemma4-unified-arm64-cu130
MODEL=google/gemma-4-12B-it
NAME=gemma4-vllm
PORT=8000
MTP="${MTP:-0}"   # MTP=1 to enable speculative decoding with the -assistant drafter

docker rm -f "$NAME" 2>/dev/null || true

ARGS=(--model "$MODEL"
  --served-model-name gemma-4-12b
  --max-model-len 8192
  --gpu-memory-utilization 0.85
  --limit-mm-per-prompt '{"image": 6}'
  --port "$PORT")

if [ "$MTP" = "1" ]; then
  ARGS+=(--speculative-config '{"method":"mtp","model":"google/gemma-4-12B-it-assistant","num_speculative_tokens":4}')
fi

docker run -d --name "$NAME" --network host --gpus all --shm-size 10.24g \
  -v /mnt/models/huggingface:/root/.cache/huggingface \
  -e HF_HOME=/root/.cache/huggingface \
  "$IMAGE" "${ARGS[@]}"

echo "Started $NAME on :$PORT (model $MODEL, MTP=$MTP). Tail: docker logs -f $NAME"
