FROM php:8.5-apache

# Upgrade Apache independently of the PHP base rebuild cadence.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends --only-upgrade apache2 apache2-bin apache2-data apache2-utils; \
    for package in apache2 apache2-bin apache2-data apache2-utils; do \
        dpkg --compare-versions "$(dpkg-query -W -f='${Version}' "$package")" ge '2.4.71~'; \
    done; \
    rm -rf /var/lib/apt/lists/*

# 1. Install the "Magic" Installer Script
COPY --from=mlocati/php-extension-installer /usr/bin/install-php-extensions /usr/local/bin/

# 2. Install System Utilities (Linux Tools)
# These are the tools you asked for: curl, ping, nano, git, unzip
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        curl \
        git \
        iputils-ping \
        nano \
        unzip \
        zip \
        # 'cron' is often useful if you use scheduler, but optional
        cron; \
    rm -rf /var/lib/apt/lists/*

# 3. Bundled PHP extensions and their system libraries
RUN install-php-extensions \
    bcmath \
    bz2 \
    calendar \
    exif \
    gd \
    gettext \
    gmp \
    intl \
    mysqli \
    opcache \
    pcntl \
    pdo_mysql \
    shmop \
    soap \
    sockets \
    sysvmsg \
    sysvsem \
    sysvshm \
    tidy \
    xsl \
    zip

# 4. Install pinned external extensions
COPY --from=ghcr.io/php/pie:1.5.2-bin /pie /usr/local/bin/pie
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends $PHPIZE_DEPS libtool libmagickwand-dev libkrb5-dev libssl-dev; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in amd64) rev="2007f~dfsg-7+b2" ;; *) rev="2007f~dfsg-7+b1" ;; esac; \
    for package in mlock libc-client2007e libc-client2007e-dev; do curl -fsSL "https://deb.debian.org/debian/pool/main/u/uw-imap/${package}_${rev}_${arch}.deb" -o "/tmp/${package}.deb"; done; \
    apt-get install -y --no-install-recommends /tmp/mlock.deb /tmp/libc-client2007e.deb /tmp/libc-client2007e-dev.deb; \
    rm -f /tmp/*.deb; \
    pie install --no-cache imagick/imagick:3.8.1; \
    curl -fsSL --retry 3 https://pecl.php.net/get/mongodb-2.5.9.tgz -o /tmp/mongodb.tgz; \
    echo "9ecf4f6005e1adbb0e5c59c55ff2e9c8347983060aac472043ee3b8570e816f3  /tmp/mongodb.tgz" | sha256sum -c -; \
    mkdir /tmp/mongodb-source; \
    tar -xzf /tmp/mongodb.tgz -C /tmp/mongodb-source; \
    mv /tmp/mongodb-source/package.xml /tmp/mongodb-source/mongodb-2.5.9/package.xml; \
    install-php-extensions /tmp/mongodb-source/mongodb-2.5.9; \
    rm -rf /tmp/mongodb.tgz /tmp/mongodb-source; \
    pie install --no-cache phpredis/phpredis:6.3.0; \
    pie install --no-cache sirlouen/imap:1.1.2; \
    apt-get purge -y $PHPIZE_DEPS libtool libmagickwand-dev libkrb5-dev libssl-dev libc-client2007e-dev; \
    rm -rf /var/lib/apt/lists/* /root/.cache/composer

# 5. Final Configuration
# Enable Apache Rewrite Module
RUN a2enmod rewrite

# 6. Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# 7. Entrypoint — auto-remaps www-data UID to match mounted volume owner
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 80
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
