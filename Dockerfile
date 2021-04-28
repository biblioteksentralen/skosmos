FROM php:7.4-apache

RUN apt-get update \
    && \
        apt-get -y install \
            locales \
            libicu-dev \
            libxslt-dev \
            zip \
            unzip \
            libzip-dev \
            zlib1g-dev \
            git \
    && \
        for locale in en_GB en_US fi_FI fr_FR sv_SE nb_NO nn_NO; do \
            echo "${locale}.UTF-8 UTF-8" >> /etc/locale.gen ; \
        done \
    && \
        locale-gen

RUN a2enmod rewrite

RUN docker-php-ext-configure opcache --enable-opcache \
    && \
        docker-php-ext-install \
            opcache \
            gettext \
            intl \
            xsl \
            zip

# Enable modproxy for the id service
RUN ln -s /etc/apache2/mods-available/proxy.load /etc/apache2/mods-enabled/proxy.load \
    && ln -s /etc/apache2/mods-available/proxy_http.load /etc/apache2/mods-enabled/proxy_http.load \
    && ln -s /etc/apache2/mods-available/ssl.load /etc/apache2/mods-enabled/ssl.load

# Overwrite default Apache vhost config
COPY 000-default.conf /etc/apache2/sites-available/

COPY docker-entrypoint.sh /usr/local/bin/

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["apache2-foreground"]

HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 CMD curl -sS --fail 'http://localhost/rest/v1/health' || exit 1
