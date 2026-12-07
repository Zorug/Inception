#!/bin/bash
set -e

DB_PASS=$(cat /run/secrets/db_password)
WP_ADMIN_PASS=$(grep '^WP_ADMIN_PASS=' /run/secrets/credentials | cut -d '=' -f2-)
WP_USER_PASS=$(grep '^WP_USER_PASS=' /run/secrets/credentials | cut -d '=' -f2-)

until mariadb-admin ping -h mariadb -u "${MYSQL_USER}" -p"${DB_PASS}" --silent; do
    echo "A aguardar pelo MariaDB..."
    sleep 2
done

if [ ! -f /var/www/html/wp-config.php ]; then
    cd /var/www/html
    wp core download --allow-root
    wp config create \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${DB_PASS}" \
        --dbhost="mariadb:3306" \
        --allow-root
    wp core install \
        --url="https://${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASS}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --skip-email \
        --allow-root
    wp user create "${WP_USER}" "${WP_USER_EMAIL}" \
        --user_pass="${WP_USER_PASS}" \
        --role=author \
        --allow-root
fi

chown -R www-data:www-data /var/www/html
mkdir -p /run/php

exec php-fpm8.2 -F
