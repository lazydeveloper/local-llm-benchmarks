# Local LLM Benchmarks

Personal benchmarks of local LLM inference engines and models on a single NVIDIA RTX 5090.

Each benchmark lives in its own folder under [`benchmarks/`](benchmarks/) with its setup, method, results, caveats, scripts and raw logs, so it can be repeated on its own. The test machine is described once in [HARDWARE.md](HARDWARE.md).

## Benchmarks

| Date | Benchmark | Headline result |
|---|---|---|
| 2026-12 | [Basalt vs llama.cpp (Qwen4-35B-A3B)](benchmarks/2026-12-basalt-vs-llamacpp-qwen4/) | Basalt ~3.2× faster decode (~695 vs ~219 tok/s) |
