# terraform-demo

Demos de **Infraestructura como Código** con Terraform + DigitalOcean.

Cada demo vive en su propia rama y agrega una capa sobre la anterior. Cada rama
tiene su propio `README.md` con el detalle, el paso a paso y el listado de recursos.

## Las demos

| Demo | Rama | Qué muestra | Recursos nuevos |
|------|------|-------------|-----------------|
| 1 | [`demo-1`](../../tree/demo-1) | Primer droplet + firewall SSH | `digitalocean_ssh_key`, `digitalocean_droplet`, `digitalocean_firewall` |
| 2 | [`demo-2`](../../tree/demo-2) | Un mismo código, varios entornos con `.tfvars` | `dev.tfvars`, `prod.tfvars` |
| 3 | [`demo-3`](../../tree/demo-3) | Provisioning con `cloud-init`: Nginx en Docker | `cloud-init.yaml`, regla inbound :80 |
| 4 | [`demo-4`](../../tree/demo-4) | Escalado horizontal: VPC + N droplets + Load Balancer | `digitalocean_vpc`, `digitalocean_loadbalancer`, `count`, `templatefile` |

## Progresión conceptual

```
demo-1  1 droplet                          → recursos, variables, outputs
demo-2  1 droplet x N entornos             → -var-file, workspaces de config
demo-3  1 droplet que se autoconfigura     → user_data / cloud-init
demo-4  N droplets detrás de un LB         → count, VPC, load balancer, templatefile
```

## Requisitos comunes

- Terraform >= 1.5
- Cuenta de DigitalOcean y un Personal Access Token
- Un par de claves SSH

```bash
# Token del provider (nunca hardcodear en el .tf)
export DIGITALOCEAN_TOKEN="dop_v1_xxxxxxxx"

# Clave SSH usada por las demos (default: ~/.ssh/do_demo)
ssh-keygen -t ed25519 -f ~/.ssh/do_demo -C "demo-iac"
```

## Cómo correr una demo

```bash
git checkout demo-1        # o demo-2 / demo-3 / demo-4
terraform init
terraform plan
terraform apply
# ...
terraform destroy          # importante: los recursos de DO se cobran por hora
```

> **Ojo con los costos.** Todas las demos crean recursos pagos (droplets, y en la
> demo 4 también un load balancer). Correr `terraform destroy` al terminar.

## Estado

El estado (`terraform.tfstate`) es local y está en `.gitignore`. Contiene datos
sensibles: no se commitea. Para uso real, usar un backend remoto (DO Spaces, S3,
Terraform Cloud).
