ARG PHP_VERSION=8.3
ARG COMPOSER_VERSION=2.9
ARG NODE_VERSION=26

# Stage 1: Composer dependencies
FROM composer:${COMPOSER_VERSION} AS composer-installer

WORKDIR /app
COPY composer.json /app/
COPY src /app/src
RUN composer install \
      --no-interaction \
      --no-dev \
      --optimize-autoloader \
      --ignore-platform-req=ext-intl \
      --ignore-platform-req=ext-xsl \
      --ignore-platform-req=php

# Stage 2: Node dependencies (Vue, Bootstrap, Font Awesome etc. are served from node_modules)
FROM node:${NODE_VERSION}-alpine AS npm-installer

WORKDIR /app
COPY package.json /app/
RUN npm install --ignore-scripts --omit=dev

# Stage 3: Runtime
FROM php:${PHP_VERSION}-apache

RUN apt-get update \
    && apt-get -y install --no-install-recommends \
        libicu-dev \
        libxslt-dev \
        msmtp \
    && rm -rf /var/lib/apt/lists/*

RUN docker-php-ext-configure opcache --enable-opcache \
    && docker-php-ext-install \
        opcache \
        intl \
        xsl

# APCu caches the parsed config.ttl and external resources (skosmos:loadExternalResources) for a day.
# About 7 KB per resource, and the ~10k NEO terms mapped from Bibbi and WebDewey don't fit in the default 32M.
RUN pecl install apcu-5.1.28 \
    && docker-php-ext-enable apcu \
    && echo 'apc.shm_size=128M' >> "$PHP_INI_DIR/conf.d/docker-php-ext-apcu.ini" \
    && rm -rf /tmp/pear

# mod_rewrite for Skosmos, mod_proxy for the id service
RUN a2enmod rewrite expires proxy proxy_http ssl

# Overwrite default Apache vhost config
COPY docker/000-default.conf /etc/apache2/sites-available/

# Configure PHP to use mSMTP
RUN echo 'sendmail_path = "/usr/bin/msmtp -t"' >> /usr/local/etc/php/conf.d/mail.ini

COPY docker/docker-entrypoint.sh docker/opcache.ini /docker/

WORKDIR /var/www/html

COPY --from=composer-installer /app/vendor /var/www/html/vendor
COPY --from=npm-installer /app/node_modules /var/www/html/node_modules

# Only production files (like the production stage in dockerfiles/Dockerfile.ubuntu)
COPY bin /var/www/html/bin
COPY config /var/www/html/config
COPY custom-templates /var/www/html/custom-templates
COPY plugins /var/www/html/plugins
COPY resource /var/www/html/resource
COPY src /var/www/html/src
COPY .env .htaccess composer.json config.ttl favicon.ico swagger.json /var/www/html/

ENTRYPOINT ["/docker/docker-entrypoint.sh"]

CMD ["apache2-foreground"]

HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 CMD curl -sS --fail 'http://localhost/rest/v1/health' || exit 1
