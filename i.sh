cat << 'EOF' > ~/reinstall_ollama.sh
#!/bin/bash
set -e

echo "=== 1. Полная очистка старой Ollama ==="
sudo systemctl stop ollama || true
sudo systemctl disable ollama || true
sudo rm -f /etc/systemd/system/ollama.service
sudo rm -rf /etc/systemd/system/ollama.service.d
sudo rm -f $(which ollama) /usr/local/bin/ollama /usr/bin/ollama || true
sudo rm -rf /usr/share/ollama ~/.ollama ~/Modelfile
sudo userdel ollama 2>/dev/null || true
sudo groupdel ollama 2>/dev/null || true
sudo systemctl daemon-reload

echo "=== 2. Чистая установка Ollama ==="
curl -fsSL https://ollama.com | sh

echo "=== 3. Настройка лимитов памяти под GT 1030 (2 ГБ) ==="
sudo mkdir -p /etc/systemd/system/ollama.service.d
sudo tee /etc/systemd/system/ollama.service.d/override.conf > /dev/null << 'CONF'
[Service]
Environment="OLLAMA_MAX_LOADED_MODELS=1"
Environment="OLLAMA_NUM_PARALLEL=1"
CONF

sudo systemctl daemon-reload
sudo systemctl restart ollama
sleep 3

echo "=== 4. Сборка модели lk-coder (контекст 4096) ==="
cat << 'MODEL' > ~/Modelfile
FROM qwen2.5-coder:3b-instruct-q4_0

PARAMETER num_ctx 4096
PARAMETER temperature 0.2
PARAMETER repeat_penalty 1.15
PARAMETER num_gpu 99

SYSTEM """
Ты — инженер-разработчик встраиваемых систем (Embedded C) и загрузчиков MediaTek Little Kernel (lk) для платформы MT6735.
Твоя задача: помогать править Makefile, конфиги проектов (project/*.mk), драйверы UART и сборку lk.bin.
Отвечай кратко, только рабочим кодом на C, патчами или точными командами для терминала Linux.
"""
MODEL

ollama create lk-coder -f ~/Modelfile

echo "=== Готово! Запускай: ollama run lk-coder ==="
EOF

chmod +x ~/reinstall_ollama.sh
~/reinstall_ollama.sh
