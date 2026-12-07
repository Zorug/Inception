*This project has been created as part of the 42 curriculum by cgross-s.*

## Description

**Inception** is a system administration project focused on containerization and service orchestration using **Docker** and **Docker Compose** inside a Virtual Machine. The goal is to build a multi-service web infrastructure from scratch using custom `Dockerfile` definitions for each service without relying on pre-built application images.

The stack consists of three isolated containers communicating over a dedicated bridge network:
* **NGINX:** Sole entry point to the infrastructure over HTTPS (port `443`) using `TLSv1.2` and `TLSv1.3`.
* **WordPress + PHP-FPM:** Dynamic PHP processing on internal port `9000` without an embedded web server.
* **MariaDB:** Persistent relational database storage on internal port `3306`.

## Project Description

### Use of Docker and Included Sources
Every service runs in its own container built from `debian:bookworm` (the penultimate stable release of Debian) and is managed from the root `Makefile`:
* `Makefile`: Creates host data directories, builds images, and manages container lifecycle (`up`, `down`, `stop`, `start`, `clean`, `fclean`, `re`).
* `srcs/docker-compose.yml`: Defines services, the `inception` bridge network, named volumes, environment variables, and Docker secrets.
* `srcs/requirements/mariadb/`: Custom `Dockerfile`, `conf/50-server.cnf`, and `tools/init_db.sh`.
* `srcs/requirements/wordpress/`: Custom `Dockerfile`, `conf/www.conf`, and `tools/init_wp.sh`.
* `srcs/requirements/nginx/`: Custom `Dockerfile`, `conf/nginx.conf`, and `tools/init_nginx.sh`.

### Main Design Choices
* **Proper PID 1 Handling:** Entrypoint scripts configure services on first boot and end with `exec` (`exec mariadbd`, `exec php-fpm8.2 -F`, `exec nginx -g "daemon off;"`) so each daemon runs as PID 1 and handles termination signals properly without infinite loops.
* **Security & Credential Isolation:** Passwords are stored locally in `secrets/` (mounted at `/run/secrets/`) and general settings reside in `srcs/.env`, both excluded from Git via `.gitignore`.
* **Persistent Storage:** Two Docker named volumes (`mariadb_data` and `wordpress_data`) map to `/home/cgross-s/data/` on the host VM so database tables and website files persist across container rebuilds.

### Technical Comparisons

| Topic | Comparison |
| :--- | :--- |
| **Virtual Machines vs Docker** | **Virtual Machines** virtualize hardware and run a full guest OS kernel per instance, causing higher resource overhead and slower startup. **Docker containers** share the host kernel and isolate user-space processes, making them lightweight and fast. |
| **Secrets vs Environment Variables** | **Environment Variables** (`.env`) store general settings (domains, usernames) but can appear in `docker inspect` or child environments. **Docker Secrets** mount sensitive passwords as read-only in-memory files under `/run/secrets/`. |
| **Docker Network vs Host Network** | A **Docker Network** (`bridge`) isolates containers on a private virtual subnet where they resolve each other by service name (`mariadb:3306`) while exposing only port `443`. **Host Network** shares the host's network stack directly, removing isolation. |
| **Docker Volumes vs Bind Mounts** | **Docker Volumes** are managed by Docker's storage engine (using `local` driver options for `/home/cgross-s/data`), ensuring consistent lifecycle management. **Bind Mounts** directly link arbitrary host paths into containers, coupling them to host structure. |

## Instructions

### Prerequisites
* Linux VM with **Docker Engine**, **Docker Compose v2**, **Make**, and **OpenSSL/cURL**.
* Local domain entry in `/etc/hosts`: `127.0.0.1 cgross-s.42.fr`.
* Local `srcs/.env` and `secrets/` files (`db_root_password.txt`, `db_password.txt`, `credentials.txt`).

### Execution
* `make` — Creates host folders, builds images, and starts all containers.
* `make down` — Stops and removes containers and network while keeping data.
* `make stop` / `make start` — Pauses or resumes existing containers.
* `make fclean` — Removes containers, images, volumes, and persistent host data.
* `make re` — Performs a clean rebuild from scratch.

## Resources

### References
* [Docker Official Documentation](https://docs.docker.com/)
* [Docker Compose File Reference](https://docs.docker.com/compose/compose-file/)
* [Dockerfile Best Practices (PID 1)](https://docs.docker.com/build/building/best-practices/)
* [NGINX HTTPS Configuration Guide](https://nginx.org/en/docs/http/configuring_https_servers.html)
* [MariaDB Knowledge Base](https://mariadb.com/kb/en/)
* [WP-CLI Documentation](https://developer.wordpress.org/cli/commands/)

### Use of AI
AI tools were used as a technical reference to clarify Docker PID 1 signal handling (`exec`), named volume `driver_opts` syntax, SSH port forwarding/SOCKS5 tunneling to the headless VM, and documentation formatting. All files were manually reviewed, adapted to 42 subject rules, and tested in the VM.
