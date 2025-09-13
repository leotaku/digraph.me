packer {
  required_plugins {
    hcloud = {
      version = ">= 1.0.0"
      source  = "github.com/hetznercloud/hcloud"
    }
  }
}

source "hcloud" "almalinux" {
  location        = "hel1"
  server_type     = "cax11"
  image           = "alma-10"
  ssh_username    = "root"
  snapshot_labels = { name : "webserver" }
}

build {
  sources = ["source.hcloud.almalinux"]

  provisioner "shell" {
    script = "setup.sh"
  }

  provisioner "file" {
    source      = "Caddyfile"
    destination = "/etc/caddy/Caddyfile"
  }

  provisioner "file" {
    source      = "fpm-overrides.conf"
    destination = "/etc/php-fpm.d/xxx-overrides.conf"
  }

  provisioner "shell" {
    inline = ["mkdir -p /var/web"]
  }

  provisioner "file" {
    source      = "static/"
    destination = "/var/web/"
  }
}
