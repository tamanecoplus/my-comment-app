#!/bin/sh
set -e

# $PORT を nginx の listen に反映（local はデフォルト 8080、Cloud Run は動的）
PORT="${PORT:-8080}"
sed -i "s/__PORT__/${PORT}/" /etc/nginx/http.d/default.conf

cd /var/www/webapp

# 本番のみ設定キャッシュを生成
if [ "${APP_ENV}" = "production" ]; then
    php artisan config:cache || true
    php artisan route:cache  || true
    php artisan view:cache   || true
fi

nginx
exec php-fpm -F
