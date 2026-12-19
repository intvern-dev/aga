cat << 'EOF' > ~/setup_agent.sh
#!/bin/bash
set -e

echo "=== 1. Настройка памяти lk-coder под инструменты OpenCode ==="
cat << 'MODEL' > ~/Modelfile
FROM qwen2.5-coder:3b-instruct-q4_0

PARAMETER num_ctx 8192
PARAMETER temperature 0.1
PARAMETER repeat_penalty 1.15
PARAMETER num_gpu 28

SYSTEM """
Ты — автономный инженер-разработчик встраиваемых систем (Embedded C) и загрузчиков MediaTek Little Kernel (lk) для MT6735.
Используй доступные инструменты (bash, read, write, edit), чтобы самостоятельно проверять файлы, править Makefile, конфиги project/*.mk и запускать сборку.
Действуй строго по шагам, не пиши лишний текст и проверяй результат каждой команды.
"""
MODEL

ollama create lk-coder -f ~/Modelfile

echo "=== 2. Привязка lk-coder к OpenCode ==="
mkdir -p ~/.config/opencode
cat << 'CONF' > ~/.config/opencode/opencode.json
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
          "name": "LK Coder (GT 1030)"
        }
      }
    }
  }
}
CONF

echo "=== Готово! ==="
echo "Теперь перейди в папку с исходниками lk и запусти:"
echo "opencode --model ollama/lk-coder"
EOF

chmod +x ~/setup_agent.sh
~/setup_agent.sh
