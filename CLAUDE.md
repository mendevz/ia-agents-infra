# ia-agents-infra

Servidor base para un curso de desarrollo con agentes IA. Terraform lo crea en Hetzner y Ansible instala la plataforma.

## Alcance

| Va en este repo | No va en este repo |
|---|---|
| Servidor, firewall y llave SSH (Terraform) | Claves de proveedores de IA, GitHub y credenciales personales |
| Docker y Dokploy (Ansible) | Tareas con agentes y todo lo que se enseñe en el curso |
| Paperclip y su PostgreSQL, desplegados desde Dokploy (Ansible) | El proyecto del curso |
| El .NET SDK 10 en el home de Paperclip (Ansible), para que los agentes compilen y prueben | El proyecto .NET que se compila con el SDK |
| Backup diario de la base y del home de Paperclip (Ansible) | |
| Documentación y runbooks de lo anterior | |

El estado final que se busca es el del prompt de la lección 1.1 del curso, que se usa como especificación y lista de comprobaciones.

## Seguridad (este repo es PÚBLICO)

- Nunca escribir tokens, claves, IPs, dominios ni datos del servidor en archivos versionados, ni en los .md.
- El token de Hetzner vive solo en la variable de entorno `HCLOUD_TOKEN`. No pedirlo ni imprimirlo.
- No leer `~/.ssh`. Terraform solo necesita la ruta de la llave pública.
- Los secretos de Ansible se pasan al ejecutar, nunca se guardan en el repo.
- Los secretos de Paperclip se generan en el servidor y viven en `/root/course-secrets` (carpeta 700, archivos 600). Nunca van al repo ni al chat.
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
