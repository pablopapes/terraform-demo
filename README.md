# Demo 3 — Provisioning con cloud-init: Nginx en Docker

Rama: `demo-3` · Anterior: [`demo-2`](../../tree/demo-2) · Siguiente: [`demo-4`](../../tree/demo-4)

Hasta acá el droplet nacía vacío. Ahora nace **con la app andando**: al primer
boot instala Docker y levanta un contenedor de Nginx. Sin entrar por SSH.

## Qué cambia respecto de demo-2

1. Nuevo `cloud-init.yaml`, inyectado en el droplet vía `user_data`:

```yaml
#cloud-config
package_update: true
packages:
  - docker.io
runcmd:
  - systemctl enable --now docker
  - docker run -d -p 80:80 nginx
```

2. `main.tf` — el droplet lo consume:

```hcl
user_data = file("${path.module}/cloud-init.yaml")
```

3. `main.tf` — nueva regla de firewall para que la web sea accesible:

```hcl
inbound_rule {
  protocol         = "tcp"
  port_range       = "80"
  source_addresses = ["0.0.0.0/0", "::/0"]
}
```

4. `outputs.tf` — nuevo output `app_url`.

## Archivos

```
main.tf          + user_data, + inbound :80
cloud-init.yaml  script de primer boot (docker + nginx)
outputs.tf       + app_url
variables.tf     sin cambios
dev.tfvars / prod.tfvars   sin cambios
```

## Conceptos que se ven

- **`user_data` / cloud-init**: bootstrap del servidor declarado como código, en
  el mismo repo que la infra.
- **Infraestructura inmutable**: no se configura un server a mano; si hay que
  cambiar algo, se cambia el YAML y se recrea. Editar `cloud-init.yaml` marca el
  droplet para **reemplazo** en el `plan` — eso es lo esperado, no un bug.
- **`path.module`**: rutas relativas al módulo, no al directorio desde donde se
  ejecuta el comando.
- **Firewall que sigue a la app**: abrir el puerto es parte del mismo cambio que
  despliega el servicio.
- **Outputs como interfaz**: `app_url` deja el link listo para copiar y pegar.

## Correrlo

```bash
export DIGITALOCEAN_TOKEN="dop_v1_xxxxxxxx"
terraform init
terraform apply -var-file="dev.tfvars"
```

```
droplet_ip = "159.x.x.x"
app_url    = "http://159.x.x.x"
```

`apply` termina apenas el droplet existe, pero cloud-init sigue corriendo adentro.
Dar **30–90 segundos** antes de que el puerto 80 responda.

```bash
curl -I "$(terraform output -raw app_url)"     # esperar el 200 OK
```

Ver qué pasó en el arranque:

```bash
ssh -i ~/.ssh/do_demo root@$(terraform output -raw droplet_ip)
cloud-init status --long
tail -f /var/log/cloud-init-output.log
docker ps
```

```bash
terraform destroy -var-file="dev.tfvars"
```

## Si no carga

| Síntoma | Causa probable |
|---------|----------------|
| Connection refused en :80 | cloud-init todavía instalando. Esperar y reintentar |
| Timeout | Falta la regla inbound :80, o el firewall no se aplicó |
| Nginx no está | Ver `/var/log/cloud-init-output.log`; suele ser `apt` sin red todavía |
