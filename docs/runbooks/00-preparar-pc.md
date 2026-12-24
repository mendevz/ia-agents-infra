# Preparar mi PC

Pregunta que responde: ¿qué necesito instalado antes de crear el servidor?

## Requisitos

| Qué | Cómo |
|---|---|
| Ubuntu 26.04 en el PC (probado así) | n/a |
| Ansible (probado con 2.20) | El playbook usa solo módulos de `ansible.builtin`, sin colecciones extra |
| Par de llaves SSH `~/.ssh/ia-agents` y `~/.ssh/ia-agents.pub` | Se crea una vez con `ssh-keygen` |
| Token de API de Hetzner con lectura y escritura | Se crea en la consola de Hetzner y solo se usa en la variable `HCLOUD_TOKEN` |

## Instalar Terraform 1.17.3

1. Descarga la llave de firma de HashiCorp y muestra su huella:

   ```bash
   curl -fsSL https://apt.releases.hashicorp.com/gpg -o /tmp/hashicorp.asc
   gpg --show-keys --with-fingerprint /tmp/hashicorp.asc
   ```

2. Compara la huella con la de la [página de seguridad de HashiCorp](https://www.hashicorp.com/trust/security). Si no coincide, detente.

3. Instala la llave y agrega el repositorio:

   ```bash
   sudo install -m 644 /tmp/hashicorp.asc /usr/share/keyrings/hashicorp.asc
   echo "deb [signed-by=/usr/share/keyrings/hashicorp.asc] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
   ```

4. Instala la versión fija y congélala:

   ```bash
   sudo apt update
   sudo apt install terraform=1.17.3-1
   sudo apt-mark hold terraform
   ```

5. Comprueba:

   ```bash
   terraform version
   ```

## Done when

- [ ] `terraform version` muestra `Terraform v1.17.3`.
- [ ] Existen `~/.ssh/ia-agents` y `~/.ssh/ia-agents.pub`.
- [ ] Tienes el token de Hetzner guardado en un lugar seguro, fuera del repo.
