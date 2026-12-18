# Starts llama-server for the Basalt vs llama.cpp benchmark.
# Set $model to the path of your Qwen4-35B-A3B-Q4_K_M.gguf.
$model = "C:\path\to\Qwen4-35B-A3B-Q4_K_M.gguf"

$serverArgs = @(
  "-m", $model
  "-ngl", "999"
  "-c", "65536"
  "-np", "1"
  "-fa", "on"
  "--host", "127.0.0.1"
  "--port", "8080"
)

.\llama-server.exe @serverArgs
