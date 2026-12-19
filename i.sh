cat << 'EOF' > ~/Modelfile
FROM qwen2.5-coder:3b-instruct-q4_0

PARAMETER num_ctx 8192
PARAMETER temperature 0.1
PARAMETER repeat_penalty 1.15
PARAMETER num_gpu 28
EOF

ollama create lk-coder -f ~/Modelfile

cat << 'EOF' > ~/.config/opencode/opencode.json
{
  "$schema": "https://opencode.ai",
  "provider": {
    "ollama": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Ollama Local",
      "options": {
        "baseURL": "http://localhost:11434/v1"
      },
      "models": {
        "lk-coder": {
          "name": "LK Coder (GT 1030)",
          "limit": {
            "context": 8192,
            "output": 2048
          }
        }
      }
    }
  }
}
EOF
