source "yandex" "debian_docker" {
  disk_type           = "network-hdd"
  disk_size_gb        = 30
  platform_id         = "standard-v1"
  preemptible         = true
  folder_id           = "b1g5dgo1e587oip847ls"
  image_description   = "my custom debian with docker"
  image_name          = "debian-11-docker"
  source_image_family = "debian-11"
  ssh_username        = "debian"
  subnet_id           = "e9bcu7ncea4kbrrrd2kj"
  token               = "xxxxx"
  use_ipv4_nat        = true
  zone                = "ru-central1-a"
}

build {
  sources = ["source.yandex.debian_docker"]

  provisioner "shell" {
    inline = [
      # 1. Убираем проблемный backports репозиторий
      "sudo sed -i.bak '/bullseye-backports/d' /etc/apt/sources.list",
      
      # 2. Обновление системы и установка базовых пакетов
      "sudo apt-get update -y",
      "sudo apt-get install -y ca-certificates curl gnupg lsb-release htop tmux",
      
      # 3. Добавление GPG-ключа Docker
      "sudo mkdir -p /etc/apt/keyrings",
      "curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg",
      "sudo chmod a+r /etc/apt/keyrings/docker.gpg",
      
      # 4. Добавление репозитория Docker - ИСПРАВЛЕННЫЙ СИНТАКСИС
      # Вариант A: Создаем временный файл
      "ARCH=$(dpkg --print-architecture)",
      "echo 'deb [arch='$ARCH' signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian bullseye stable' | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null",
      
      # 5. ОБНОВЛЕНИЕ APT ПОСЛЕ ДОБАВЛЕНИЯ РЕПОЗИТОРИЯ
      "sudo apt-get update -y",
      
      # 6. Установка Docker
      "sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin docker-buildx-plugin",
      
      # 7. Добавление пользователя в группу docker
      "sudo usermod -aG docker $USER",
      
      # 8. Проверка установки
      "docker --version",
      "echo 'Установка завершена успешно!'"
    ]
    
    # Для non-interactive установки
    environment_vars = [
      "DEBIAN_FRONTEND=noninteractive"
    ]
  }
}
