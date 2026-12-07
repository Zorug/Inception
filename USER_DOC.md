# User Documentation

## 1. Services Provided by the Stack
* **NGINX (`nginx`):** Reverse proxy and web server handling HTTPS requests exclusively on port `443` (`TLSv1.2`/`TLSv1.3`).
* **WordPress (`wordpress`):** CMS running with PHP-FPM on internal port `9000`.
* **MariaDB (`mariadb`):** Relational database storing WordPress content and users on internal port `3306`.

## 2. Starting and Stopping the Project
Run these commands from the repository root (`~/inception`):
* **Start:** `make` (builds images if needed and starts all containers).
* **Stop temporarily:** `make stop` (pauses containers without deleting them).
* **Resume:** `make start`.
* **Stop and remove containers:** `make down` (preserves persistent volumes).

## 3. Accessing the Website and Administration Panel
Ensure `127.0.0.1 cgross-s.42.fr` is set in `/etc/hosts` (or use a SOCKS5 SSH tunnel from a remote host):
* **Website:** `https://cgross-s.42.fr`
* **Admin Panel:** `https://cgross-s.42.fr/wp-admin`

*(Accept the browser's self-signed TLS certificate warning on first access.)*

## 4. Locating and Managing Credentials
* **General configuration (`srcs/.env`):** Stores `DOMAIN_NAME`, `MYSQL_DATABASE`, `MYSQL_USER`, `WP_TITLE`, `WP_ADMIN_USER`, `WP_ADMIN_EMAIL`, `WP_USER`, and `WP_USER_EMAIL`.
* **Passwords (`secrets/` folder):**
  * `secrets/db_root_password.txt`: MariaDB `root` password.
  * `secrets/db_password.txt`: MariaDB application user password.
  * `secrets/credentials.txt`: WordPress admin (`WP_ADMIN_PASS`) and author (`WP_USER_PASS`) passwords.

To change passwords, edit the files in `secrets/` and rebuild with `make re`.

## 5. Checking That Services Are Running Correctly
* **Container status:** `docker ps` (all three containers must show `Up`, with only port `443` exposed).
* **HTTPS check:** `curl -Ik https://cgross-s.42.fr` (returns `HTTP/1.1 200 OK`).
* **Logs:** `docker logs nginx`, `docker logs wordpress`, or `docker logs mariadb`.
