output "droplet_ip" {
  description = "IP pública del droplet"
  value       = digitalocean_droplet.demo.ipv4_address
}

output "droplet_id" {
  description = "ID del droplet en DigitalOcean"
  value       = digitalocean_droplet.demo.id
}

output "app_url" {
  description = "URL de la app nginx en el droplet"
  value       = "http://${digitalocean_droplet.demo.ipv4_address}"
}

output "ssh_command" {
  description = "Comando listo para conectarse"
  value       = "ssh -i ${replace(var.ssh_public_key_path, ".pub", "")} root@${digitalocean_droplet.demo.ipv4_address}"
}