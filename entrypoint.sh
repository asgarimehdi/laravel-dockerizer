#!/bin/bash
set -e

if [ -z "$GIT_REPO" ]; then
  echo "❌ لطفاً متغیر محیطی GIT_REPO را تنظیم کنید."
  exit 1
fi

# پاک کردن محتوای قبلی (برای توسعه)
rm -rf /var/www/* /var/www/.* 2>/dev/null || true

# کلون پروژه
git clone --depth=1 "$GIT_REPO" /var/www
cd /var/www

# نصب وابستگی‌ها
composer install --no-interaction --prefer-dist --optimize-autoloader

# نصب Octane اگر نبود
if ! grep -q '"laravel/octane"' composer.json; then
  composer require laravel/octane --no-interaction
  php artisan octane:install --no-interaction
fi

# ساخت .env
if [ ! -f .env ]; then
  cp .env.example .env || true
fi

# جایگزینی مقادیر دیتابیس
php artisan key:generate --force
sed -i "s/DB_HOST=.*/DB_HOST=${DB_HOST}/" .env
sed -i "s/DB_DATABASE=.*/DB_DATABASE=${DB_DATABASE}/" .env
sed -i "s/DB_USERNAME=.*/DB_USERNAME=${DB_USERNAME}/" .env
sed -i "s/DB_PASSWORD=.*/DB_PASSWORD=${DB_PASSWORD}/" .env

# صبر برای دیتابیس
echo "⏳ منتظر دیتابیس..."
until mysql -h"${DB_HOST}" -u"${DB_USERNAME}" -p"${DB_PASSWORD}" -e "SELECT 1;" >/dev/null 2>&1; do
    sleep 2
done

# مایگریشن و سید
php artisan migrate --force
php artisan db:seed --force || true

# اجرای Octane با Swoole
exec php artisan octane:start --server=swoole --host=0.0.0.0 --port=8000