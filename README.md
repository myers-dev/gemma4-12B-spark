# Gemma 4 12B on a single DGX Spark (vLLM + Open WebUI)

Run Google's Gemma 4 12B (unified, encoder-free multimodal) on one DGX Spark (GB10), served by vLLM behind an OpenAI-compatible endpoint, with Open WebUI in front.

## Requirement: the unified image
The 12B is the `gemma4_unified` architecture. The stock NVIDIA `vllm:26.04` container and vLLM's `gemma4-0505` Spark image don't recognize it (bundled Transformers too old). Use the unified image:

```
vllm/vllm-openai:gemma4-unified-arm64-cu130   # transformers 5.10.1, vLLM dev (2026-06-03)
```

## 1. Serve

```bash
# weights: single ~22.8 GiB safetensors, ~12 min to pull
docker run -d --name gemma4-vllm --network host --gpus all --shm-size 10.24g \
  -v /mnt/models/huggingface:/root/.cache/huggingface \
  vllm/vllm-openai:gemma4-unified-arm64-cu130 \
  --model google/gemma-4-12B-it --served-model-name gemma-4-12b \
  --max-model-len 8192 --gpu-memory-utilization 0.85 \
  --limit-mm-per-prompt '{"image": 6}' --port 8000
```

Cold start to first token ~290 s (weight load + CUDA-graph capture). OpenAI endpoint on `:8000`.

Or use the script: `scripts/serve.sh` (set `MTP=1` to enable MTP speculative decoding with the `google/gemma-4-12B-it-assistant` drafter).

## 2. Web GUI (Open WebUI)

```bash
docker run -d --name open-webui --network host \
  -e OPENAI_API_BASE_URL=http://localhost:8000/v1 -e OPENAI_API_KEY=x -e WEBUI_AUTH=False \
  ghcr.io/open-webui/open-webui:main
```

Open the UI at `http://<node>:8080`. Or use the script: `scripts/webui.sh`.

## Scripts
- `scripts/serve.sh` — serve (set `MTP=1` for speculative decoding)
- `scripts/webui.sh` — Open WebUI on `:8080`, pointed at vLLM on `:8000`
