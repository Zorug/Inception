# Developer Documentation

## 1. Setting Up the Environment from Scratch
1. Install Debian Stable on a VM with **Docker Engine**, **Docker Compose plugin**, **Make**, **Git**, and **cURL**.
2. Add your user to the `docker` group (`sudo usermod -aG docker $USER`) and ensure `/home/cgross-s` is writable.
3. Add `127.0.0.1 cgross-s.42.fr` to `/etc/hosts`.
4. Create `srcs/.env` with domain, database, and WordPress user variables, and create `secrets/db_root_password.txt`, `secrets/db_password.txt`, and `secrets/credentials.txt` (`chmod 600 secrets/*`).

## 2. Building and Launching
* `make` (or `make up`): Creates `/home/cgross-s/data/mariadb` and `/home/cgross-s/data/wordpress`, builds custom images from `srcs/requirements/*/Dockerfile`, and launches services via `docker compose -f srcs/docker-compose.yml up -d --build`.
* `make re`: Tears down containers, prunes Docker resources/volumes, clears host data folders, and rebuilds everything.

## 3. Managing Containers and Volumes
* **List containers:** `docker ps`
* **Shell access:** `docker exec -it <mariadb|wordpress|nginx> bash`
* **WP-CLI checks:** `docker exec wordpress wp user list --allow-root`
* **Inspect volumes & network:** `docker volume ls`, `docker volume inspect srcs_mariadb_data srcs_wordpress_data`, `docker network inspect srcs_inception`

## 4. Data Storage and Persistence
Data persists across container restarts and `make down`/`make up` cycles through two Docker named volumes backed by the host filesystem (`local` driver with `type: none` and `o: bind`):
* **MariaDB data:** `/home/cgross-s/data/mariadb` mounted at `/var/lib/mysql`.
* **WordPress files:** `/home/cgross-s/data/wordpress` mounted at `/var/www/html`.
