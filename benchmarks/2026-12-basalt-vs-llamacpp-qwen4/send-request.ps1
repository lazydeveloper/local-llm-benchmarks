# Sends the benchmark prompt to whichever server is running on port 8080.
$body = @{
  model = "qwen4"
  messages = @(@{ role = "user"; content = "Write a Java Spring Boot REST controller for a simple todo list with create, read, update and delete endpoints." })
} | ConvertTo-Json -Depth 5

Invoke-RestMethod -Uri http://127.0.0.1:8080/v1/chat/completions -Method Post -ContentType "application/json" -Body $body | Out-Null
