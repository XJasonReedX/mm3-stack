FROM python:3.11-slim

# MM3 stack image — versions pinned & verified 2026-12-17 (see
# ~/Projects/runpod-audio-rnd/skills + docs; diffusers pinned to the merge
# commit of PR #14456, torch wheel sha-verified on the cu132 index).
RUN apt-get update && apt-get install -y --no-install-recommends git curl \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir torch==2.15.0+cu132 \
    --index-url https://download.pytorch.org/whl/cu132

RUN pip install --no-cache-dir \
    https://github.com/huggingface/diffusers/archive/2da7040be1a2e5f2fcbc8b985083342a308f5a86.zip

RUN pip install --no-cache-dir transformers==5.24.1 accelerate soundfile numpy

# import smoke inside the build (no GPU here; CUDA verified at runtime G1)
RUN python -c "import torch, diffusers, transformers, soundfile; \
from diffusers import ModularPipeline, ComponentsManager; \
print('MM3_STACK_OK', torch.__version__, diffusers.__version__, transformers.__version__)"

# keep the container alive on headless hosts (python:slim's default CMD exits 0)
CMD ["sleep", "infinity"]
