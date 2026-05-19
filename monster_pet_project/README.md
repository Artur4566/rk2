# Monster Pet Adapter

[![Build, Test and Release](https://github.com/yourusername/monster-pet-adapter/actions/workflows/build.yml/badge.svg)](https://github.com/yourusername/monster-pet-adapter/actions/workflows/build.yml)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Демонстрация паттерна Адаптер (Adapter) на C++ с автоматической сборкой через GitHub Actions.

## 📦 Установка

### Ubuntu/Debian (AMD64)
```bash
wget https://github.com/yourusername/monster-pet-adapter/releases/latest/download/monster-pet-adapter_1.0.0_amd64.deb
sudo dpkg -i monster-pet-adapter_1.0.0_amd64.deb
wget https://github.com/yourusername/monster-pet-adapter/releases/latest/download/monster-pet-adapter_1.0.0_arm64.deb
sudo dpkg -i monster-pet-adapter_1.0.0_arm64.deb
wget https://github.com/yourusername/monster-pet-adapter/releases/latest/download/monster-pet-adapter_1.0.0_arm64.deb
sudo dpkg -i monster-pet-adapter_1.0.0_arm64.deb
git clone https://github.com/yourusername/monster-pet-adapter.git
cd monster-pet-adapter
mkdir build && cd build
cmake .. -DBUILD_TESTS=ON
make -j$(nproc)
./monster_pet
cd build
ctest --output-on-failure
git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0

## 7. Скрипт для локального тестирования CI/CD

```bash
cat > test-ci-locally.sh << 'EOF'
#!/bin/bash

# Локальное тестирование CI/CD пайплайна
echo "=== Testing CI/CD Pipeline Locally ==="

# Проверка синтаксиса YAML
echo "Checking YAML syntax..."
for yaml in .github/workflows/*.yml; do
    python3 -c "import yaml; yaml.safe_load(open('$yaml'))"
    if [ $? -eq 0 ]; then
        echo "✓ $yaml is valid"
    else
        echo "✗ $yaml has errors"
        exit 1
    fi
done

# Запуск локальной сборки
echo "Running local build..."
mkdir -p build
cd build
cmake .. -DBUILD_TESTS=ON -DCMAKE_BUILD_TYPE=Release
make -j$(nproc)
ctest --output-on-failure
make package

echo "=== CI/CD Pipeline Test Complete ==="
