# ia-agents-infra

Servidor base para un curso de desarrollo con agentes IA: Terraform crea el servidor en Hetzner y Ansible instala Docker, Dokploy y Paperclip con su base de datos, más un backup diario. El curso trae su propio proyecto; aquí no va nada de él.

## Qué se crea

| Pieza | Herramienta | Código |
|---|---|---|
| Llave SSH, firewall y servidor CX23 (Falkenstein, Ubuntu 24.04) | Terraform | [terraform/main.tf](terraform/main.tf) |
| Docker y Compose | Ansible | [ansible/playbook.yml](ansible/playbook.yml) |
| Dokploy (con Traefik y su PostgreSQL), con el panel en HTTPS | Ansible | [ansible/playbook.yml](ansible/playbook.yml) |
| Paperclip y su PostgreSQL, desplegados desde Dokploy | Ansible, con la API de Dokploy | [ansible/templates/paperclip-compose.yml.j2](ansible/templates/paperclip-compose.yml.j2) |
| .NET SDK 10 dentro del home de Paperclip, visible en el contenedor | Ansible y Compose | [ansible/playbook.yml](ansible/playbook.yml) |
| Backup diario de la base y del home de Paperclip | Ansible y cron | [ansible/files/paperclip-backup.sh](ansible/files/paperclip-backup.sh) |

## Versiones

| Software | Versión | Cómo se fija |
|---|---|---|
| Ubuntu | 24.04 | `image` en `main.tf` |
| Terraform | 1.17.3 | `required_version` en `main.tf` |
| Proveedor `hcloud` | rama 1.72 | [terraform/.terraform.lock.hcl](terraform/.terraform.lock.hcl) |
| Docker | 28.5.2 | `docker_version` en el playbook, con `hold` |
| Docker Compose | La última al instalar (v5.8.1 en la prueba) | No se fija |
| Dokploy | v0.31.13 | `dokploy_version` y checksum en el playbook |
| Traefik y PostgreSQL de Dokploy | v3.8.0 y 16 | Los trae el instalador de esa versión de Dokploy |
| Paperclip | 2026.1221.0 | Tag y digest en la plantilla del Compose |
| .NET SDK | 10.0.405 | `dotnet_sdk_version` y checksum SHA-512 en el playbook |
| PostgreSQL de Paperclip | 17 (alpine) | Tag y digest en la plantilla del Compose |

## Puertos

| Puerto | Estado |
|---|---|
| 22/tcp, 80/tcp, 443/tcp, 443/udp, ICMP | Abiertos en el firewall de Hetzner |
| 3000 (panel de Dokploy), 3100 (Paperclip), 5432 y el resto | Cerrados. El panel y Paperclip se publican por HTTPS a través de Traefik |

## Cómo se usa

Se siguen en orden:

| Pregunta | Página |
|---|---|
| ¿Cómo preparo mi PC? | [00-preparar-pc](docs/runbooks/00-preparar-pc.md) |
| ¿Cómo creo el servidor y le pongo nombre? | [01-crear-servidor](docs/runbooks/01-crear-servidor.md) |
| ¿Cómo instalo Docker y Dokploy, y publico el panel? | [02-configurar-servidor](docs/runbooks/02-configurar-servidor.md) |
| ¿Cómo despliego Paperclip y lo publico? | [03-desplegar-paperclip](docs/runbooks/03-desplegar-paperclip.md) |
| ¿Cómo funcionan los backups y cómo los compruebo? | [04-backups](docs/runbooks/04-backups.md) |

## Dónde quedan las credenciales

Ningún secreto está en el repo.

| Credencial | Dónde está |
|---|---|
| Token de Hetzner | Solo en tu variable de entorno `HCLOUD_TOKEN` |
| Administrador de Dokploy y dueño de Paperclip | En tu gestor de contraseñas; las eliges tú |
| Clave de API de Dokploy | En tu gestor de contraseñas; se pasa por `DOKPLOY_API_KEY` al ejecutar |
| Secretos de Paperclip y de su base | En el servidor: `/root/course-secrets/paperclip.env` (carpeta 700, archivo 600). Léelos solo cuando haga falta, por SSH como root |

## Qué queda para el curso

- Las claves de proveedores de IA, la conexión con GitHub, las suscripciones personales y las tareas con agentes.

## Limitaciones conocidas

- La restauración de un backup sobre la instancia real no está probada; sí lo está la restauración en una base temporal. Ver [04-backups](docs/runbooks/04-backups.md).
- Los backups viven solo en el servidor; no hay copia externa automática.
- Paperclip tiene activado `PAPERCLIP_TRUSTED_MCP_RUNTIME_HOST`, que permite el inicio de sesión con suscripción y que Paperclip supervise procesos locales dentro de su contenedor. Es razonable con un solo dueño.

## Antes de empezar

- El estado de Terraform (`terraform.tfstate`) vive solo en tu PC y no se versiona. Si lo pierdes, Terraform ya no reconoce el servidor y tendrás que borrarlo a mano en la consola de Hetzner. Haz una copia segura.
- Hetzner cobra por hora mientras el servidor exista.
- Las reglas de seguridad y de trabajo están en [CLAUDE.md](CLAUDE.md). El repositorio es público: nunca se versionan tokens, IPs ni dominios.
