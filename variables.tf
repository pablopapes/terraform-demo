variable "region" {
  description = "Región de DigitalOcean donde se crean los recursos"
  type        = string
  default     = "nyc3"
}

variable "droplet_name" {
  description = "Nombre del droplet"
  type        = string
  default     = "demo-iac"
}

variable "droplet_image" {
  description = "Imagen base del droplet"
  type        = string
  default     = "ubuntu-22-04-x64"
}

variable "droplet_size" {
  description = "Slug del tamaño del droplet"
  type        = string
  default     = "s-1vcpu-1gb"
}

variable "ssh_public_key_path" {
  description = "Path a la clave pública SSH local"
  type        = string
  default     = "~/.ssh/do_demo.pub"
}

variable "allowed_ssh_ips" {
  description = "IPs con acceso SSH permitido"
  type        = list(string)
  default     = ["0.0.0.0/0", "::/0"]
}

variable "tags" {
  description = "Tags aplicados a los recursos"
  type        = list(string)
  default     = ["demo", "iac", "terraform"]
}