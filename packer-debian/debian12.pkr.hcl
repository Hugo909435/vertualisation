packer {
  required_plugins {
    virtualbox = {
      version = ">= 1.0.0"
      source  = "github.com/hashicorp/virtualbox"
    }
    vagrant = {
      version = ">= 1.0.0"
      source  = "github.com/hashicorp/vagrant"
    }
  }
}

variable "vm_name" { default = "debian12-base" }
variable "output_dir" { default = "output-debian12" }

source "virtualbox-iso" "debian12" {
  vm_name       = var.vm_name
  guest_os_type = "Debian_64"

  iso_url      = "https://cdimage.debian.org/cdimage/archive/12.12.0/amd64/iso-cd/debian-12.12.0-amd64-netinst.iso"
  iso_checksum = "none"

  ssh_username = "vagrant"
  ssh_password = "vagrant"
  ssh_timeout  = "60m"

  disk_size = 20480
  memory    = 1024
  cpus      = 2

  boot_wait = "5s"

  boot_command = [
    "<esc><wait2>",
    "auto ",
    "preseed/url=http://{{ .HTTPIP }}:{{ .HTTPPort }}/preseed.cfg ",
    "debian-installer=fr_FR.UTF-8 ",
    "locale=fr_FR.UTF-8 ",
    "keymap=fr ",
    "hostname=debian12-base ",
    "domain=local ",
    "<enter><wait>"
  ]

  http_directory   = "http"
  shutdown_command = "echo 'vagrant' | sudo -S shutdown -h now"
  output_directory = var.output_dir
}

build {
  sources = ["source.virtualbox-iso.debian12"]

  provisioner "shell" {
    execute_command = "echo 'vagrant' | sudo -S bash {{.Path}}"
    script          = "scripts/setup.sh"
  }

  post-processor "vagrant" {
    output = "${var.vm_name}.box"
  }
}