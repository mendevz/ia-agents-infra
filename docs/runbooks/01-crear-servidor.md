# Crear el servidor

Pregunta que responde: ¿cómo creo el servidor en Hetzner y entro a él por SSH?

Requisito: [00-preparar-pc](00-preparar-pc.md). Lo que se crea está en [terraform/main.tf](../../terraform/main.tf). **Desde el paso 5 Hetzner cobra por hora.**

## Pasos

1. Entra a la carpeta de Terraform y exporta el token. No lo guardes en ningún archivo:

   ```bash
   cd terraform
   export HCLOUD_TOKEN='tu-token'
   ```

2. Descarga el proveedor y valida la sintaxis:

   ```bash
   terraform init
   terraform validate
   ```

3. Revisa el plan. No crea nada:

   ```bash
   terraform plan
   ```

   Debe terminar con `Plan: 3 to add, 0 to change, 0 to destroy.`

4. Crea los recursos y escribe `yes` cuando lo pida:

   ```bash
   terraform apply
   ```

5. Muestra la IP del servidor:

   ```bash
   terraform output -raw server_ipv4
   ```

6. En tu proveedor de DNS crea un registro **A** del subdominio hacia esa IP. Si usas Cloudflare, déjalo en "DNS only" (sin proxy).

7. Comprueba que el subdominio devuelve la misma IP:

   ```bash
   dig +short <subdominio>
   ```

8. Agrega el alias SSH. Cambia `<subdominio>` por el tuyo; este archivo es local y no se versiona:

   ```bash
   cat >> ~/.ssh/config <<'EOF'

   Host ia-agents
     HostName <subdominio>
     User root
     IdentityFile ~/.ssh/ia-agents
     IdentitiesOnly yes
   EOF
   chmod 600 ~/.ssh/config
   ```

9. Prueba SSH y Ansible. La primera vez SSH pide confirmar el servidor: escribe `yes`.

   ```bash
   ssh ia-agents whoami
   ansible -i ia-agents, all -m ping
   ```

   La coma después de `ia-agents` es obligatoria.

## Done when

- [ ] `terraform plan` dice `No changes` al repetirlo.
- [ ] `dig +short <subdominio>` devuelve la IP del paso 5.
- [ ] `ssh ia-agents whoami` responde `root` sin pedir contraseña.
- [ ] `ansible -i ia-agents, all -m ping` responde `pong`.
