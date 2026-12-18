# Basalt vs llama.cpp — Qwen4-35B-A3B (December 2026)

**Result:** Basalt generated tokens about **3.2x faster** than llama.cpp on the same GPU, same model, same prompt.

| Engine | Quant | Run 1 | Run 2 | Run 3 | **Average** |
|---|---|---|---|---|---|
| llama.cpp b13171 | Q4_K_M | 217.1 tok/s | 221.5 tok/s | 219.1 tok/s | **~219 tok/s** |
| Basalt v0.8.0 | NVFP4 | 682.3 tok/s | 717.6 tok/s | 684.7 tok/s | **~695 tok/s** |

Tokens generated per run (thinking on): llama.cpp 3,499 / 3,308 / 5,483 — Basalt 3,538 / 3,408 / 4,175.

Speeds are generation (decode) speed as reported in each server's own log (see [`logs/`](logs/)). Prefill was not compared: the prompt is only 44 tokens.

## Setup

Hardware: see [HARDWARE.md](../../HARDWARE.md).

| Software | Version |
|---|---|
| llama.cpp | b13171, Windows CUDA 13.5 x64 release |
| Basalt | v0.8.0, Windows x64 release |
| NVIDIA driver | 610.88 |
| OS | Windows 11 Pro, build 26300 |

### Models

| Engine | Model file | Source | Size |
|---|---|---|---|
| llama.cpp | `Qwen4-35B-A3B-Q4_K_M.gguf` | lmstudio-community/Qwen4-35B-A3B-GGUF | 33.6 GiB (incl. ~13.4 GB Engram table) |
| Basalt | `Qwen4-35B-A3B-NVFP4.basalt` | jesdga/Qwen4-35B-A3B-Basalt | 19.6 GiB |

Qwen4-35B-A3B is a mixture-of-experts model: 256 experts, 8 active per token (~3B active parameters).

### Memory placement

- **llama.cpp:** ~22.0 GB on the GPU (model 20.2 GB + context 1.7 GB + compute 0.1 GB). The Engram lookup table (`per_layer_token_embd`, 13.4 GB) stays in system RAM by default. All 42 layers on the GPU.
- **Basalt:** 19.1 GiB on the GPU, 0.5 GiB in RAM, KV cache up to 0.8 GiB on the GPU.

## Method

- Same prompt, same client, sent directly to each server's OpenAI-compatible API. No chat UI, no hidden system prompt.
- One engine running at a time, both on port 8080.
- Each engine freshly started, then 3 runs back to back.
- Context: 65,536 tokens on both. One request at a time.
- Sampling: model defaults on both (temperature 1.0, top_p 0.95, top_k 20). Thinking on (model default).

Prompt:

> Write a Java Spring Boot REST controller for a simple todo list with create, read, update and delete endpoints.

## How to reproduce

| File | Purpose |
|---|---|
| [`start-qwen4.ps1`](start-qwen4.ps1) | Starts `llama-server` (edit `$model` to point at your GGUF) |
| [`basalt_config.json`](basalt_config.json) | Basalt server config |
| [`send-request.ps1`](send-request.ps1) | Sends the benchmark prompt to port 8080 |
| [`logs/`](logs/) | Raw server logs from each run |

1. Start **one** engine:
   - llama.cpp: run `start-qwen4.ps1` from the llama.cpp folder.
   - Basalt: from the Basalt folder, run `.\bin\basalt.exe serve --config basalt_config.json`.
2. Run `send-request.ps1` three times.
3. Read the decode tok/s for each request from the server log.
4. Stop the server and repeat with the other engine.

## Caveats

- **Different quantization formats.** llama.cpp used Q4_K_M (GGUF); Basalt used NVFP4 (Blackwell's native 4-bit format). Output quality was not compared.
- **Speculative decoding.** Basalt ran with speculative decoding on by default (`spec=8`, ~62–77% of drafts accepted). llama.cpp ran without it. This accounts for part of the gap. A fairer next test would enable llama.cpp's MTP draft path.
- **Different KV cache precision.** Basalt used an int8 KV cache; llama.cpp used f16.
- **Single machine, single prompt, 3 runs each.** Treat these as one data point, not a definitive ranking.
- Basalt only runs on NVIDIA Blackwell GPUs and its own `.basalt` model format; llama.cpp runs GGUF on almost any hardware.
