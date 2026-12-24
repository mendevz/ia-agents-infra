# Backups de Paperclip

Pregunta que responde: ¿qué se respalda, cómo compruebo que sirve y cómo lo uso?

Lo instala el último bloque de [ansible/playbook.yml](../../ansible/playbook.yml); el script está en [ansible/files/paperclip-backup.sh](../../ansible/files/paperclip-backup.sh).

| Dato | Valor |
|---|---|
| Qué se guarda | Volcado de la base (`db-<fecha>.dump`), archivo del home (`home-<fecha>.tar.gz`) y sus checksums (`SHA256SUMS-<fecha>`) |
| Dónde | `/var/backups/paperclip` en el servidor (carpeta 700, archivos 600) |
| Cuándo | Cada día a las 03:30 por cron; se conservan 7 días |
| Registro | `journalctl -t paperclip-backup` |

Además, Paperclip hace por sí mismo un respaldo lógico de su base cada hora dentro de `/opt/paperclip/home`. No lo sustituye: vive en el mismo disco.

## Pasos

1. Crea los backups y la tarea de cron con el playbook. Es el mismo comando de siempre y la primera vez toma un backup:

   ```bash
   ansible-playbook -i ia-agents, ansible/playbook.yml
   ```

2. Toma un backup cuando quieras:

   ```bash
   ssh ia-agents "/usr/local/sbin/paperclip-backup.sh backup"
   ```

3. Comprueba que el último volcado restaura. Verifica los checksums, lo restaura en una base temporal, compara el número de tablas con la real y borra la temporal:

   ```bash
   ssh ia-agents "/usr/local/sbin/paperclip-backup.sh restore-test"
   ```

   Debe terminar con `restore test OK: <n> tables restored`.

4. Comprueba que el archivo del home se puede extraer, en una carpeta temporal:

   ```bash
   ssh ia-agents 'cd /var/backups/paperclip; t=$(mktemp -d); tar -xzf $(ls -t home-*.tar.gz | head -1) -C $t; ls $t; rm -rf $t'
   ```

5. Para llevarte una copia a tu PC (el backup solo vive en el servidor):

   ```bash
   scp -r ia-agents:/var/backups/paperclip ./paperclip-backup
   ```

   No la subas al repo: contiene datos de tu instancia.

## Restaurar de verdad: no probado

Lo que se probó es la restauración en una base temporal (paso 3) y la extracción del home en una carpeta temporal (paso 4). La restauración sobre la instancia real, que consiste en detener Paperclip, restaurar la base y reponer el home, **no se ha probado**, así que no hay pasos documentados. Hazla primero en un servidor de prueba antes de depender de ella.

## Done when

- [ ] `/var/backups/paperclip` tiene un `db-*.dump`, un `home-*.tar.gz` y su `SHA256SUMS-*`.
- [ ] `crontab -l` en el servidor muestra la tarea de las 03:30.
- [ ] El `restore-test` termina con `restore test OK`.
- [ ] Un segundo `ansible-playbook` termina con `changed=0`.
