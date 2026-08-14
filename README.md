# Demo 4 — Escalado horizontal: VPC + N droplets + Load Balancer

Rama: `demo-4` · Anterior: [`demo-3`](../../tree/demo-3) · Siguiente: —

De un servidor a una arquitectura: red privada, N servidores web idénticos y un
load balancer que reparte el tráfico. Cambiar `droplet_count` de 2 a 5 es una
línea.

## Arquitectura

```
                internet
                   │  :80
          ┌────────▼─────────┐
          │  Load Balancer   │   healthcheck HTTP  GET /
          └────────┬─────────┘
        ┌──────────┴──────────┐
   ┌────▼────┐           ┌────▼────┐        VPC 10.10.10.0/24
   │  web-1  │           │  web-2  │        nginx, "Servidor N"
   └─────────┘           └─────────┘
   firewall: :80 SOLO desde el LB, :22 desde allowed_ssh_ips
```

## Qué crea

| Recurso | Notas |
|---------|-------|
| `digitalocean_ssh_key.demo` | igual que en las demos anteriores |
| `digitalocean_vpc.demo` | red privada `10.10.10.0/24` |
| `digitalocean_droplet.web` | **`count = var.droplet_count`** (default 2) |
| `digitalocean_loadbalancer.demo` | forwarding 80→80, healthcheck cada 10 s |
| `digitalocean_firewall.web` | :80 solo desde el LB, :22 desde `allowed_ssh_ips` |

## Qué cambia respecto de demo-3

- **`count` + índice**: los droplets se nombran `${var.project_name}-web-1`,
  `-web-2`, … con `count.index + 1`.
- **`templatefile` en vez de `file`**: el mismo `cloud-init.yaml` se renderiza
  distinto por droplet, pasándole `server_index`. Cada server sirve una página que
  dice "Servidor 1", "Servidor 2" — así se ve el balanceo a simple vista.
- **Nginx nativo** (paquete `nginx`) en lugar de Docker, para simplificar.
- **Splat expressions**: `digitalocean_droplet.web[*].id` arma la lista de IDs
  para el LB y el firewall de una sola vez.
- **Firewall con `source_load_balancer_uids`**: los droplets **no** aceptan :80
  desde internet, sólo desde el load balancer. Entrar por la IP de un droplet da
  timeout, y eso está bien.
- **Variables renombradas**: `droplet_name` desaparece; ahora hay `project_name`
  (prefijo de todos los recursos) y `droplet_count`.

## Archivos

```
main.tf          vpc + droplets con count + loadbalancer + firewall
variables.tf     region, project_name, droplet_count, droplet_image,
                 droplet_size, ssh_public_key_path, allowed_ssh_ips
outputs.tf       load_balancer_ip, droplet_ips, droplet_names, test_command
cloud-init.yaml  template: instala nginx y escribe index.html con ${server_index}
dev.tfvars       2 droplets s-1vcpu-1gb, prefijo app-dev
prod.tfvars      3 droplets s-2vcpu-4gb, prefijo app-prod
```

Los `.tfvars` de la demo 2 siguen acá, actualizados al nuevo esquema de
variables: usan `project_name` (ya no existe `droplet_name`) y agregan
`droplet_count`, así el entorno también define **cuántos** servidores levanta.

## Correrlo

```bash
export DIGITALOCEAN_TOKEN="dop_v1_xxxxxxxx"
terraform init
terraform apply                          # defaults: demo-lb, 2 droplets
terraform apply -var-file="dev.tfvars"   # o un entorno concreto
```

Salida:

```
load_balancer_ip = "159.x.x.x"
droplet_ips      = ["10.x.x.x", "10.x.x.x"]
droplet_names    = ["demo-lb-web-1", "demo-lb-web-2"]
```

El LB tarda **1–3 minutos** en aprovisionar y marcar los droplets como healthy.
Hasta entonces devuelve 503.

### Ver el balanceo

```bash
for i in $(seq 1 10); do
  curl -s http://$(terraform output -raw load_balancer_ip) | grep -o 'Servidor [0-9]'
done
```

Deberían alternarse `Servidor 1` y `Servidor 2` (round-robin).

### Escalar

```bash
terraform apply -var="droplet_count=4"
```

El `plan` muestra 2 droplets a crear y el LB modificado in-place. Volver a 2 los
destruye. Eso es elasticidad declarativa: se cambia el número deseado, no los pasos.

```bash
terraform destroy
```

> **Costo:** el load balancer se cobra aparte de los droplets y es el recurso más
> caro de la demo. No dejarlo levantado.

## Detalle sobre `count`

`count` indexa por **posición**. Si se pasara de una lista de nombres y se
eliminara el elemento del medio, Terraform recrearía todo lo que viene después
por corrimiento de índices. Para recursos que no son intercambiables entre sí, se
usa `for_each` con claves estables. Acá los servidores web son idénticos y
descartables, así que `count` es la herramienta correcta.
