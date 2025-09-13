FROM php:8.3-cli

# نصب ابزارها و اکستنشن‌ها

RUN apt-get update && apt-get install -y \
    mariadb-client \
    git unzip libzip-dev libpng-dev libonig-dev libxml2-dev \
    libssl-dev zlib1g-dev libbrotli-dev \
    pkg-config build-essential autoconf \
 && pecl install swoole \
 && docker-php-ext-enable swoole
# نصب Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8000
ENTRYPOINT ["/entrypoint.sh"]