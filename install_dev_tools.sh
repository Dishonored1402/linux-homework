#!/bin/bash

set -e

echo "=== Починаємо перевірку та встановлення інструментів ==="

# 1. Перевірка та встановлення Docker
if command -v docker &> /dev/null; then
    echo "Docker уже встановлено: $(docker --version)"
else
    echo "Встановлюємо Docker..."
    sudo apt-get update
    sudo apt-get install -y docker.io
    sudo usermod -aG docker $USER || true
    echo "Docker успішно встановлено!"
fi

# 2. Перевірка та встановлення Docker Compose
if docker compose version &> /dev/null; then
    echo "Docker Compose уже встановлено: $(docker compose version)"
else
    echo "Встановлюємо Docker Compose..."
    sudo apt-get update
    sudo apt-get install -y docker-compose-v2
    echo "Docker Compose успішно встановлено!"
fi

# 3. Перевірка та встановлення Python (3.9 або новіше) та pip
NEED_PYTHON=true
if command -v python3 &> /dev/null; then
    if python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)' &> /dev/null; then
        echo "Python уже встановлено: $(python3 --version)"
        NEED_PYTHON=false
    fi
fi

if [ "$NEED_PYTHON" = true ]; then
    echo "Встановлюємо Python 3 та pip..."
    sudo apt-get update
    sudo apt-get install -y python3 python3-pip
    echo "Python встановлено: $(python3 --version)"
fi

if ! python3 -m pip --version &> /dev/null; then
    echo "Встановлюємо pip..."
    sudo apt-get update
    sudo apt-get install -y python3-pip
fi

# 4. Перевірка та встановлення Django через pip
if python3 -m django --version &> /dev/null; then
    echo "Django уже встановлено: $(python3 -m django --version)"
else
    echo "Встановлюємо Django..."
    python3 -m pip install --break-system-packages django || python3 -m pip install django
    echo "Django успішно встановлено: $(python3 -m django --version)"
fi

echo "=== Усі інструменти готові до роботи! ==="
