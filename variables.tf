variable "region" {
  description = "Región de DigitalOcean"
  type        = string
  default     = "nyc3"
}

variable "project_name" {
  description = "Prefijo para nombrar todos los recursos"
  type        = string
  default     = "demo-lb"
}

variable "droplet_count" {
  description = "Cantidad de droplets detrás del load balancer"
  type        = number
  default     = 2
}

variable "droplet_image" {
  type    = string
  default = "ubuntu-22-04-x64"
}

variable "droplet_size" {
  type    = string
  default = "s-1vcpu-1gb"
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