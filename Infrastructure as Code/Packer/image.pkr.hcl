packer {
  required_plugins {
    docker = {
      version = ">= 1.1.0, < 2.0.0"
      source  = "github.com/hashicorp/docker"
    }
  }
}

source "docker" "ubuntu" {
  image  = "ubuntu:24.04"
  commit = true

  changes = [
    "EXPOSE 80",
    "CMD [\"nginx\", \"-g\", \"daemon off;\"]"
  ]
}

build {
  name    = "dso-tap-packer"
  sources = ["source.docker.ubuntu"]

  provisioner "shell" {
    script = "scripts/provision.sh"
  }

  provisioner "file" {
    source      = "files/index.html"
    destination = "/var/www/html/index.html"
  }

  post-processor "docker-tag" {
    repository = "dso-tap-packer-nginx"
    tags       = ["1.0.0"]
  }
}
