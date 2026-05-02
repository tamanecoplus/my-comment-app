# ---- base ----
FROM php:8.5-fpm-alpine AS base

RUN apk add --no-cache nginx bash \
 && docker-php-ext-install pdo_mysql
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/webapp
RUN mkdir -p /run/nginx

# ---- local ----
FROM base AS local

COPY docker/local/nginx/default.conf /etc/nginx/http.d/default.conf
COPY docker/local/entrypoint.sh      /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8080
CMD ["/entrypoint.sh"]

# ---- prod ----
FROM base AS prod

# 依存だけ先に入れてキャッシュを効かせる
COPY webapp/composer.json webapp/composer.lock ./
RUN composer install --no-dev --no-scripts --no-interaction --prefer-dist --optimize-autoloader

# アプリ本体
COPY webapp/ ./

RUN composer dump-autoload --optimize \
 && mkdir -p storage/framework/{cache,sessions,views} storage/logs bootstrap/cache \
 && chown -R www-data:www-data storage bootstrap/cache \
 && chmod -R ug+rwx storage bootstrap/cache

COPY docker/prod/nginx.conf    /etc/nginx/http.d/default.conf
COPY docker/prod/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV PORT=8080
EXPOSE 8080
CMD ["/entrypoint.sh"]
