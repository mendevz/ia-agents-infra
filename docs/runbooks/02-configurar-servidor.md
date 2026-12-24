# Configurar el servidor

Pregunta que responde: ¿cómo instalo Docker y Dokploy y entro al panel?

Siguiente: [03-desplegar-paperclip](03-desplegar-paperclip.md).

Requisito: [01-crear-servidor](01-crear-servidor.md). Lo que se instala está en [ansible/playbook.yml](../../ansible/playbook.yml).

> No ejecutes a mano el instalador de Dokploy: corre `docker swarm leave --force` y reinicia todo. El playbook lo salta si Dokploy ya existe.

## Pasos

1. Ejecuta el playbook desde la raíz del repo. Tarda unos minutos:

   ```bash
   ansible-playbook -i ia-agents, ansible/playbook.yml
   ```

2. Repítelo. Debe terminar con `changed=0`:

   ```bash
   ansible-playbook -i ia-agents, ansible/playbook.yml
   ```

3. Comprueba las versiones y los servicios:

   ```bash
   ssh ia-agents "docker --version && docker compose version"
   ssh ia-agents "docker service ls && docker ps"
   ```

4. Abre el túnel hacia el panel y déjalo abierto. El puerto 3000 está cerrado al público:

   ```bash
   ssh -L 3000:localhost:3000 ia-agents
   ```

5. En el navegador abre `http://localhost:3000` y **crea de inmediato tu administrador**, con una contraseña larga guardada en tu gestor de contraseñas.

6. Publica el panel con HTTPS. Crea un registro A `dokploy.<subdominio>` hacia la IP del servidor, sin proxy de Cloudflare. En el panel, en `/dashboard/settings/profile`, genera una clave en "API/CLI Keys" y guárdala en esta terminal sin que se muestre:

   ```bash
   read -rs DOKPLOY_API_KEY && export DOKPLOY_API_KEY
   ansible-playbook -i ia-agents, ansible/playbook.yml -e panel_domain=dokploy.<subdominio> -e letsencrypt_email=<tu-correo>
   ```

   Repítelo: debe dar `changed=0`.

7. Prueba los puertos desde tu PC:

   ```bash
   for p in 22 80 443 3000; do nc -vz -w5 <subdominio> $p; done
   ```

   El 22, el 80 y el 443 deben conectar; el 3000 debe expirar. Abrir el subdominio en el navegador da un 404 de Traefik: es lo esperado, aún no hay rutas.

8. Reinicia el servidor y comprueba que todo sube solo. Espera unos 2 minutos:

   ```bash
   ssh ia-agents reboot
   ssh ia-agents "uptime -p && docker service ls && docker ps --format '{{.Names}} {{.Status}}'"
   ```

## Done when

- [ ] El segundo `ansible-playbook` termina con `changed=0`.
- [ ] Docker es 28.5.2 y `docker compose version` responde.
- [ ] `dokploy` y `dokploy-postgres` están en `1/1` y `dokploy-traefik` está `Up`, también tras el reinicio.
- [ ] Desde fuera, los puertos 22, 80 y 443 conectan y el 3000 no.
- [ ] `https://dokploy.<subdominio>` carga con certificado válido y puedes entrar con tu administrador.
- [ ] Sin sesión, `https://dokploy.<subdominio>/api/project.all` responde 401.
