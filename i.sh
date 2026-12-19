cat << 'EOF' > ~/switch_to_qwen3.sh
#!/bin/bash
set -e

echo "=== 1. Удаление старой модели qwen2.5-coder ==="
ollama rm lk-coder 2>/dev/null || true
ollama rm qwen2.5-coder:3b-instruct-q4_0 2>/dev/null || true

echo "=== 2. Скачивание qwen3:4b и сборка lk-coder ==="
cat << 'MODEL' > ~/Modelfile
FROM qwen3:4b

PARAMETER num_ctx 8192
PARAMETER temperature 0.2
PARAMETER repeat_penalty 1.15
PARAMETER num_gpu 22
MODEL

ollama create lk-coder -f ~/Modelfile

echo "=== 3. Обновление конфига OpenCode ==="
mkdir -p ~/.config/opencode
cat << 'CONF' > ~/.config/opencode/opencode.json
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "ollama": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Ollama Local",
      "options": {
        "baseURL": "http://localhost:11434/v1"
      },
      "models": {
        "lk-coder": {
          "name": "LK Coder (Qwen3 4B)",
          "limit": {
            "context": 8192,
            "output": 2048
          }
        }
      }
    }
  }
}
CONF

echo "=== Готово! ==="
echo "Запускай OpenCode командой: opencode --model ollama/lk-coder"
EOF

chmod +x ~/switch_to_qwen3.sh
bash ~/switch_to_qwen3.sh
