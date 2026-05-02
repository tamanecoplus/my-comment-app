#!/bin/sh
set -e

# Cloud Run が渡してくる $PORT を nginx の listen に反映
PORT="${PORT:-8080}"
sed -i "s/__PORT__/${PORT}/" /etc/nginx/http.d/default.conf

cd /var/www/webapp

# 設定キャッシュ（環境変数が出揃ったこのタイミングで生成）
php artisan config:cache  || true
php artisan route:cache   || true
php artisan view:cache    || true

exec supervisord -c /etc/supervisord.conf
