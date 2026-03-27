terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_image" "nginx" {
  name = "nginx:latest"
}

resource "docker_container" "nginx" {
  image = docker_image.nginx.name
  name  = "nginx-test"

  ports {
    internal = 80
    external = 8080
  }
}

output "nginx_container_id" {
  value = docker_container.nginx.id
}

output "nginx_url" {
  value = "http://localhost:8080"
}
