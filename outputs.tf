output "load_balancer_ip" {
  description = "IP pública del load balancer"
  value       = digitalocean_loadbalancer.demo.ip
}

output "droplet_ips" {
  description = "IPs públicas de los droplets"
  value       = digitalocean_droplet.web[*].ipv4_address
}

output "droplet_names" {
  value = digitalocean_droplet.web[*].name
}

output "test_command" {
  description = "Probar el balanceo"
  value       = "for i in $(seq 1 10); do curl -s http://${digitalocean_loadbalancer.demo.ip} | grep -o 'Servidor [0-9]'; done;"
}