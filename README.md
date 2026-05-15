# DigitalOcean Terraform — Infraestructura Segura con MongoDB

Infraestructura como código (IaC) para desplegar un servidor de aplicaciones con base de datos MongoDB en DigitalOcean, siguiendo principios de mínimo privilegio y red privada.

---

## Arquitectura

```
Internet
   │
   ├── SSH (22)  ──────────────────────────────────────────────┐
   │   Solo desde IP whitelist (190.5.32.215/32)               │
   │                                                           ▼
   ├── HTTP  (80)  ──────────────────────────────────►  Droplet (App Server)
   │   0.0.0.0/0                                         Ubuntu 24.04
   │                                                     s-1vcpu-1gb
   └── HTTPS (443) ──────────────────────────────────►   IP Privada: 10.x.x.x
       0.0.0.0/0                                         SSH Key: ED25519
                                                              │
                              ┌───────────────────────────────┘
                              │  Puerto 27017 (solo vía VPC privada)
                              ▼
                    MongoDB Database Cluster
                      Engine: MongoDB 7
                      Size:   db-s-1vcpu-1gb
                      Nodos:  3
                      Red:    Privada (VPC 10.0.0.0/16, nyc1)
```

Todo el tráfico hacia MongoDB viaja **exclusivamente por la red privada VPC**. El clúster no es accesible desde Internet.

---

## Recursos desplegados

| Recurso          | Tipo      | Detalle                                      |
|------------------|-----------|----------------------------------------------|
| VPC              | Network   | `10.0.0.0/16`, región `nyc1`                 |
| Droplet          | Compute   | Ubuntu 24.04, 1 vCPU, 1 GB RAM               |
| MongoDB Cluster  | Database  | MongoDB 7, 3 nodos, red privada              |
| Cloud Firewall   | Security  | 3 reglas inbound / 4 reglas outbound         |
| DB Firewall      | Security  | Solo permite conexiones del Droplet (por ID) |

---

## Reglas de Firewall

### Cloud Firewall — Inbound (whitelist)

| Protocolo | Puerto | Origen                    |
|-----------|--------|---------------------------|
| TCP       | 22     | `190.5.32.215/32` (tu IP) |
| TCP       | 80     | `0.0.0.0/0` (HTTP)        |
| TCP       | 443    | `0.0.0.0/0` (HTTPS)       |

### Cloud Firewall — Outbound

| Protocolo | Puerto | Destino             |
|-----------|--------|---------------------|
| TCP       | 53     | `0.0.0.0/0` DNS     |
| UDP       | 53     | `0.0.0.0/0` DNS     |
| TCP       | 80     | `0.0.0.0/0` HTTP    |
| TCP       | 443    | `0.0.0.0/0` HTTPS   |

### Database Firewall (MongoDB)

Solo el Droplet de la aplicación puede conectarse al clúster MongoDB en el puerto `27017`. La regla se aplica por **ID del Droplet**, no por IP, lo que la hace más robusta ante cambios de IP.

---

## Estructura del proyecto

```
digitalocean-terraform/
├── main.tf                   # Raíz: llama a todos los módulos
├── variables.tf              # Variables globales del proyecto
├── terraform.tfvars.example  # Ejemplo de configuración (sin secretos)
├── .gitignore                # Excluye .tfstate, .tfvars y .terraform/
└── modules/
    ├── vpc/
    │   ├── main.tf           # Crea la VPC privada
    │   └── variables.tf
    ├── droplet/
    │   ├── main.tf           # Crea el Droplet (servidor de app)
    │   └── variables.tf
    ├── mongodb/
    │   ├── main.tf           # Crea el clúster MongoDB + DB Firewall
    │   └── variables.tf
    └── firewall/
        ├── main.tf           # Crea el Cloud Firewall del Droplet
        └── variables.tf
```

---

## Requisitos previos

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.14
- Cuenta en [DigitalOcean](https://cloud.digitalocean.com)
- Token de API de DigitalOcean con permisos de escritura
- Clave SSH registrada en DigitalOcean (ED25519 recomendado)

---

## Uso

### 1. Clonar el repositorio

```bash
git clone <url-del-repo>
cd digitalocean-terraform
```

### 2. Configurar variables

```bash
cp terraform.tfvars.example terraform.tfvars
```

Editar `terraform.tfvars` con tus valores reales:

```hcl
do_token         = "dop_v1_..."          # Token de DigitalOcean
region           = "nyc1"
project_name     = "mi-proyecto"
allowed_cidrs    = ["TU_IP/32"]          # Tu IP pública para SSH
droplet_size     = "s-1vcpu-1gb"
ssh_fingerprints = ["xx:xx:xx:..."]      # Fingerprint de tu SSH key
```

> `terraform.tfvars` está en `.gitignore`. **Nunca lo subas al repositorio.**

### 3. Inicializar y desplegar

```bash
terraform init
terraform plan
terraform apply
```

### 4. Obtener outputs

```bash
# IP pública del servidor
terraform output droplet_ip

# URI de conexión privada a MongoDB (sensible)
terraform output -json mongodb_private_uri
```

---

## Variables disponibles

| Variable          | Descripción                            | Por defecto    |
|-------------------|----------------------------------------|----------------|
| `do_token`        | Token de API de DigitalOcean           | —              |
| `project_name`    | Prefijo para nombrar los recursos      | `secure-app`   |
| `region`          | Región de DigitalOcean                 | `nyc3`         |
| `droplet_size`    | Tamaño del Droplet                     | `s-1vcpu-1gb`  |
| `ssh_fingerprints`| Fingerprints de claves SSH             | `[]`           |
| `allowed_cidrs`   | CIDRs con acceso al firewall           | `[]`           |
| `app_user_data`   | Script cloud-init para el servidor     | `""`           |

---

## Principios de seguridad aplicados

- **Mínimo privilegio**: el firewall solo abre los puertos estrictamente necesarios.
- **SSH restringido**: el acceso por SSH está limitado a una IP específica, no a Internet abierto.
- **MongoDB aislado en VPC**: el clúster no tiene IP pública; solo el Droplet puede conectarse.
- **DB Firewall por ID**: la regla de firewall de base de datos usa el ID del Droplet, no su IP.
- **Secretos fuera del repositorio**: el token de API y el `tfvars` real están excluidos con `.gitignore`.

---

## Destruir la infraestructura

```bash
terraform destroy
```

> Esto elimina **todos** los recursos creados, incluido el clúster MongoDB y sus datos.
