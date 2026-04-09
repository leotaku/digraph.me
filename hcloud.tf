provider "hcloud" {}

resource "hcloud_ssh_key" "default" {
  name       = "default"
  public_key = file("./secrets/id_rsa.pub")
}

resource "hcloud_firewall" "web_and_ssh" {
  name = "web_and_ssh"
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "443"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "80"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "22"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
}

resource "hcloud_server" "webserver" {
  name         = "webserver"
  server_type  = "cax11"
  ssh_keys     = [resource.hcloud_ssh_key.default.id]
  firewall_ids = [hcloud_firewall.web_and_ssh.id]
  image        = "alma-10"
  user_data    = data.cloudinit_config.webserver.rendered

  provisioner "remote-exec" {
    connection {
      host        = hcloud_server.webserver.ipv4_address
      private_key = file("secrets/id_rsa")
    }
    inline = ["cloud-init status --wait >/dev/null || [ $? -ne 1 ]"]
  }
}

data "cloudinit_config" "webserver" {
  gzip          = false
  base64_encode = false

  part {
    content_type = "text/x-shellscript"
    content      = file("image/setup.sh")
  }

  part {
    filename     = "cloud-config.yaml"
    content_type = "text/cloud-config"

    content = yamlencode({
      write_files = [
        {
          content = file("image/Caddyfile")
          path    = "/etc/caddy/Caddyfile"
        },
        {
          content = file("image/fpm-overrides.conf")
          path    = "/etc/php-fpm.d/xxx-overrides.conf"
        }
      ]
    })
  }
}

resource "terraform_data" "upload_to_webserver" {
  triggers_replace = {
    id = hcloud_server.webserver.id
    files = {
      for filename in fileset("image/static/", "**") :
      filename => filesha256("image/static/${filename}")
    }
  }

  provisioner "local-exec" {
    command = <<-EOF
rsync -crL "image/static/" root@"${hcloud_server.webserver.ipv4_address}":"/var/web/" \
  -e "ssh -i secrets/id_rsa -o PasswordAuthentication=no -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no" \
  --info "flist2" --itemize-changes
EOF
  }
}
