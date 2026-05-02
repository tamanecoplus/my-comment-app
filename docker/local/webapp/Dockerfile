FROM php:8.5-fpm-alpine

RUN apk add --no-cache nginx \
 && docker-php-ext-install pdo_mysql

# Composerのインストール
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/webapp

# nginx / entrypoint 設定
COPY docker/local/nginx/default.conf /etc/nginx/http.d/default.conf
COPY docker/local/entrypoint.sh      /entrypoint.sh
RUN chmod +x /entrypoint.sh \
 && mkdir -p /run/nginx

EXPOSE 8080
CMD ["/entrypoint.sh"]
