# Desplegar Paperclip

Pregunta que responde: ¿cómo despliego Paperclip con su base de datos, reclamo mi cuenta y lo publico con HTTPS?

Requisito: [02-configurar-servidor](02-configurar-servidor.md), con la clave de API de Dokploy ya exportada en `DOKPLOY_API_KEY`. Lo que se despliega está en [ansible/playbook.yml](../../ansible/playbook.yml) y [ansible/templates/paperclip-compose.yml.j2](../../ansible/templates/paperclip-compose.yml.j2).

| Dato | Valor |
|---|---|
| Proyecto y Compose en Dokploy | `ai-learning-course` y `paperclip` |
| Imágenes | Fijadas por digest en la plantilla |
| Carpetas del servidor | `/opt/paperclip/home` (con el SDK de .NET en `dotnet/`) y `/opt/paperclip/db` |
| Secretos | `/root/course-secrets/paperclip.env` (carpeta 700, archivo 600) |

## Pasos

1. Registro DNS: el nombre de Paperclip debe resolver a la IP del servidor, sin proxy de Cloudflare.

2. Despliega en modo privado. La primera vez baja unos 5 GB de imágenes y puede tardar más de diez minutos:

   ```bash
   ansible-playbook -i ia-agents, ansible/playbook.yml
   ```

   Si se agota la espera, ejecútalo otra vez: no duplica nada.

3. Comprueba que arrancó y que sigue sin reclamar:

   ```bash
   ssh ia-agents "docker ps --format '{{.Names}} {{.Status}}'"
   ssh ia-agents "curl -s http://127.0.0.1:3100/api/health"
   ```

   Debes ver `healthy` en Paperclip y su base, y `bootstrapStatus` en `bootstrap_pending`.

4. Reclama la instancia por túnel. Mientras nadie la reclame, quien entre primero queda como dueño; por eso solo se abre por el servidor:

   ```bash
   ssh -L 3100:localhost:3100 ia-agents
   ```

   Abre `http://localhost:3100` (exactamente `localhost`), crea tu cuenta con una contraseña larga de tu gestor y pulsa **Claim this instance**. No conectes proveedores de IA ni GitHub.

5. Comprueba que quedó reclamada. `bootstrapStatus` debe decir `ready`:

   ```bash
   ssh ia-agents "curl -s http://127.0.0.1:3100/api/health"
   ```

6. Publica con tu dominio. El playbook se detiene si la instancia no está reclamada:

   ```bash
   ansible-playbook -i ia-agents, ansible/playbook.yml -e paperclip_domain=<dominio-de-paperclip>
   ```

   Cambia a exposición pública, cierra el registro, activa el proxy de confianza y agrega el dominio con Let's Encrypt. Repítelo: debe dar `changed=0`.

7. Abre `https://<dominio-de-paperclip>` e inicia sesión como dueño. Hay que entrar de nuevo, porque la sesión del túnel era de `localhost`.

## .NET SDK para los agentes

El playbook descarga el SDK fijado (`dotnet_sdk_version`, con su SHA-512) en `/opt/paperclip/home/dotnet`, que el contenedor ve como `/paperclip/dotnet`, y la plantilla del Compose añade `DOTNET_ROOT` y `PATH`. Las variables llegan al contenedor en el siguiente despliegue: si Paperclip ya estaba publicado, repite el paso 6 y Dokploy lo redespliega.

Comprueba el SDK dentro del contenedor, con el mismo usuario que ejecuta a los agentes:

```bash
ssh ia-agents 'id=$(docker ps -q --filter label=com.docker.compose.service=paperclip); docker exec -u node "$id" dotnet --version'
```

Debe imprimir `10.0.405`. Para actualizar, cambia la versión y el checksum juntos en el playbook y repite el paso 6.

## Si algo falla

Las tareas con la clave o los secretos usan `no_log`, así que el error sale recortado. Anota el nombre de la tarea y revisa `ssh ia-agents "docker service logs dokploy --tail 50"` y los logs de Traefik con `ssh ia-agents "docker logs dokploy-traefik --tail 50"`.

## Done when

- [ ] `https://<dominio-de-paperclip>` carga con certificado de Let's Encrypt válido y `http://` redirige a `https://`.
- [ ] Puedes iniciar sesión como dueño.
- [ ] `/api/health` muestra `deploymentMode: authenticated`, `deploymentExposure: public` y `bootstrapStatus: ready`.
- [ ] Sin sesión, `/api/auth/get-session` responde 401 y `/api/companies` responde 403.
- [ ] Una solicitud de alta nueva se rechaza con `EMAIL_PASSWORD_SIGN_UP_DISABLED`.
- [ ] Desde fuera, los puertos 3100 y 5432 no responden.
- [ ] Dentro del contenedor, `getaddrinfo` de Python y `dns.resolve4` de Node devuelven la IP pública del servidor.
- [ ] `dotnet --version` dentro del contenedor, como usuario `node`, imprime `10.0.405`.
- [ ] Tras reiniciar Paperclip y su base, y tras reiniciar el servidor, todo vuelve a `healthy` y tu cuenta sigue.
