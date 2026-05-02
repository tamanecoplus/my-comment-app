FROM php:8.5-fpm-alpine

RUN apk add --no-cache nginx supervisor bash \
 && docker-php-ext-install pdo_mysql bcmath
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/webapp

# 依存だけ先に入れてキャッシュを効かせる
COPY webapp/composer.json webapp/composer.lock ./
RUN composer install --no-dev --no-scripts --no-interaction --prefer-dist --optimize-autoloader

# アプリ本体
COPY webapp/ ./

RUN composer dump-autoload --optimize \
 && mkdir -p storage/framework/{cache,sessions,views} storage/logs bootstrap/cache \
 && chown -R www-data:www-data storage bootstrap/cache \
 && chmod -R ug+rwx storage bootstrap/cache

# nginx / php-fpm / supervisor / entrypoint
COPY docker/prod/nginx.conf      /etc/nginx/http.d/default.conf
COPY docker/prod/supervisord.conf /etc/supervisord.conf
COPY docker/prod/entrypoint.sh   /entrypoint.sh
RUN chmod +x /entrypoint.sh \
 && mkdir -p /run/nginx

ENV PORT=8080
EXPOSE 8080
CMD ["/entrypoint.sh"]
