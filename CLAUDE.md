# ia-agents-infra

Servidor base para un curso de desarrollo con agentes IA. Terraform lo crea en Hetzner y Ansible instala la plataforma.

## Alcance

| Va en este repo | No va en este repo |
|---|---|
| Servidor, firewall y llave SSH (Terraform) | Paperclip y su PostgreSQL |
| Docker y Dokploy (Ansible) | .NET SDK |
| Documentación y runbooks de lo anterior | Todo lo que se enseñe en el curso |

## Seguridad (este repo es PÚBLICO)

- Nunca escribir tokens, claves, IPs, dominios ni datos del servidor en archivos versionados, ni en los .md.
- El token de Hetzner vive solo en la variable de entorno `HCLOUD_TOKEN`. No pedirlo ni imprimirlo.
- No leer `~/.ssh`. Terraform solo necesita la ruta de la llave pública.
- Los secretos de Ansible se pasan al ejecutar, nunca se guardan en el repo.
- Puertos abiertos: 22/tcp, 80/tcp, 443/tcp, 443/udp e ICMP. Al puerto 3000 de Dokploy se entra por túnel SSH.

## Idioma

| Tipo de archivo | Idioma |
|---|---|
| Chat, `.md`, runbooks y README | Español |
| Código y configuración (`.tf`, `.yml`, scripts) y sus comentarios | Inglés |

## Cómo trabajamos

- El usuario es nuevo en Terraform: lo más simple que funcione, explicando cada comando y cada bloque de código línea por línea.
- El usuario teclea los comandos de infraestructura. Claude escribe los archivos.
- Tareas chicas: decir qué va a cambiar y esperar el visto bueno antes de cada una.
- Cada commit se revisa entre los dos antes de hacerlo.

## Documentación

- Una página responde una pregunta.
- Tablas antes que texto largo.
- Enlazar al código, no copiarlo.
- Un runbook solo contiene pasos que se probaron y termina con "Done when".
