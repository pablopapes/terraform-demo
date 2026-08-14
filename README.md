# Demo 2 — Un código, varios entornos (`.tfvars`)

Rama: `demo-2` · Anterior: [`demo-1`](../../tree/demo-1) · Siguiente: [`demo-3`](../../tree/demo-3)

Misma infraestructura de la demo 1, pero ahora dev y prod salen del **mismo
código** con valores distintos. Cero copy-paste de carpetas.

## Qué cambia respecto de demo-1

Los `.tf` son idénticos. Lo nuevo son dos archivos de valores:

```hcl
# dev.tfvars
droplet_size = "s-1vcpu-1gb"
droplet_name = "app-dev"

# prod.tfvars
droplet_size = "s-2vcpu-4gb"
droplet_name = "app-prod"
```

## Archivos

```
main.tf        sin cambios respecto de demo-1
variables.tf   sin cambios
outputs.tf     sin cambios
dev.tfvars     entorno de desarrollo  (1 vCPU / 1 GB)
prod.tfvars    entorno productivo     (2 vCPU / 4 GB)
```

## Conceptos que se ven

- **Separar el "qué" del "con qué valores"**: la definición vive en los `.tf`, la
  configuración por entorno en los `.tfvars`.
- **Precedencia de variables** (de menor a mayor prioridad):
  `default` en `variables.tf` → `terraform.tfvars` (automático) →
  `*.auto.tfvars` → `-var-file` → `-var` → `TF_VAR_*`.
- **`terraform.tfvars` se carga solo**; cualquier otro nombre hay que pasarlo con
  `-var-file`. Por eso los archivos se llaman `dev`/`prod` y no `terraform`.
- **Un state por entorno**: este es el punto fino, ver abajo.

## Correrlo

```bash
export DIGITALOCEAN_TOKEN="dop_v1_xxxxxxxx"
terraform init

# Desarrollo
terraform plan  -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"

# Producción
terraform apply -var-file="prod.tfvars"
```

```bash
terraform destroy -var-file="dev.tfvars"
```

## Cuidado: un solo state

Tal como está, **ambos entornos comparten `terraform.tfstate`**. Aplicar
`prod.tfvars` sobre un state que tiene el droplet de dev no crea un segundo
droplet: **renombra y reemplaza el existente**. Es útil para mostrar el efecto de
las variables, pero no es cómo se maneja multi-entorno de verdad.

Las dos salidas habituales:

```bash
# a) Workspaces: un state por workspace, mismo backend
terraform workspace new dev
terraform workspace select dev
terraform apply -var-file="dev.tfvars"

# b) Un directorio (y un backend) por entorno — lo más usado en producción
envs/dev/  envs/prod/   → cada uno con su propio backend y su propio state
```

Para la demo, alcanza con destruir un entorno antes de levantar el otro.

## Ejercicio sugerido

Agregar `region` a los `.tfvars` (dev en `nyc3`, prod en `sfo3`) y ver en el
`plan` cómo Terraform marca el droplet para **recrear** en lugar de modificar.
