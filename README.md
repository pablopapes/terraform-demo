# Demo 1 — Primer droplet + firewall

Rama: `demo-1` · Anterior: — · Siguiente: [`demo-2`](../../tree/demo-2)

El "hola mundo" de IaC: describir un servidor en un archivo, aplicarlo y tenerlo
corriendo. Sin clicks en el panel de DigitalOcean.

## Qué crea

| Recurso | Para qué |
|---------|----------|
| `digitalocean_ssh_key.demo` | Sube tu clave pública a DO para poder entrar al droplet |
| `digitalocean_droplet.demo` | El servidor: Ubuntu 22.04, `s-1vcpu-1gb`, región `nyc3` |
| `digitalocean_firewall.demo` | Inbound solo TCP :22. Outbound TCP/UDP abierto |

## Archivos

```
main.tf        provider + los 3 recursos
variables.tf   region, droplet_name, droplet_image, droplet_size,
               ssh_public_key_path, allowed_ssh_ips, tags
outputs.tf     droplet_ip, droplet_id, ssh_command
```

## Conceptos que se ven

- **Provider y `required_version`**: fijar versiones para que el plan sea reproducible.
- **Credenciales fuera del código**: el token sale de `DIGITALOCEAN_TOKEN`, el
  bloque `provider` va vacío.
- **Variables con `default`**: parametrizar sin obligar a pasar nada.
- **Referencias entre recursos**: el firewall apunta a
  `digitalocean_droplet.demo.id`, y el droplet a
  `digitalocean_ssh_key.demo.fingerprint`. Terraform deduce el orden de creación
  del grafo de dependencias — no hace falta declararlo.
- **Outputs**: exponer los datos que sólo se conocen después del `apply` (la IP).
- **Funciones**: `file(pathexpand(...))` para leer la clave pública y expandir `~`.

## Correrlo

```bash
export DIGITALOCEAN_TOKEN="dop_v1_xxxxxxxx"
ssh-keygen -t ed25519 -f ~/.ssh/do_demo -C "demo-iac"   # si no existe

terraform init
terraform plan
terraform apply
```

Al terminar, Terraform imprime:

```
droplet_ip  = "159.x.x.x"
ssh_command = "ssh -i ~/.ssh/do_demo root@159.x.x.x"
```

Copiá `ssh_command` y entrá al servidor.

```bash
terraform destroy   # al terminar
```

## Cambiar algo sin tocar el código

```bash
terraform apply -var="droplet_size=s-2vcpu-2gb" -var="region=sfo3"
```

Ojo: cambiar `region` o `image` fuerza **recrear** el droplet (destroy + create).
Cambiar `size` es un resize in-place. El `plan` lo dice antes de hacerlo — leerlo
siempre.

## Detalle a mejorar

`allowed_ssh_ips` viene con default `["0.0.0.0/0", "::/0"]`: **el puerto 22 queda
abierto a internet**. Sirve para la demo; para algo real, restringir a tu IP:

```bash
terraform apply -var='allowed_ssh_ips=["'"$(curl -s ifconfig.me)"'/32"]'
```
