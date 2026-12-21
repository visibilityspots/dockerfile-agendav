# AgenDAV, a CalDAV web client, from the upstream release tarball.
#
# The tarball ships vendor/ and the built assets, so nothing is compiled here.
# It runs on Alpine with nginx and php-fpm 8.5 (AgenDAV 3.x needs PHP >= 8.5).
# Settings come from environment variables (files/settings.php); the database
# is SQLite under /app/var, created and migrated on every start.
# The builder only produces PHP files, identical on every architecture: run it on
# the build platform, not under emulation.
FROM --platform=$BUILDPLATFORM docker.io/library/alpine:3.25 AS builder

ARG VERSION=3.4.1
ARG SHA256=f75478aa048ef28f35eafebf94737d1c85a1cf7a921ebbc8035e0a534a3bbb6d

ADD https://github.com/agendav/agendav/releases/download/${VERSION}/agendav-${VERSION}.tar.gz /tmp/agendav.tar.gz
RUN echo "${SHA256}  /tmp/agendav.tar.gz" | sha256sum -c - && \
    mkdir /app && \
    tar -xzf /tmp/agendav.tar.gz -C /app --strip-components=1 && \
    # development and packaging files, not needed to run it
    rm -rf /app/docker /app/docs /app/tests /app/build /app/.github \
      /app/docker-compose.yml /app/Dockerfile /app/package.json /app/package-lock.json && \
    grep -q "const V = '${VERSION}';" /app/src/Version.php

# The vendor/ of the tarball lags behind security fixes (Trivy flags
# vendor/composer/installed.json). Update only the flagged packages, to the exact
# fixed versions: the versions are in the command so the layer changes with every
# bump (the registry build cache keys on its text) and test and release build the
# same packages. A bump changes this command and goss.yaml together. Remove a
# package here once an upstream release ships it patched. Composer and its PHP
# extensions stay in this stage, they never reach the image. composer resolves the
# dev requirements of the lock file too, even with --no-dev, hence php85-tokenizer.
# symfony/polyfill-php83 is not flagged: http-foundation needs it and the tarball
# does not ship it, so it is pinned too instead of taking the newest release.
RUN apk add --no-cache \
      composer \
      php85 \
      php85-ctype \
      php85-curl \
      php85-dom \
      php85-iconv \
      php85-mbstring \
      php85-openssl \
      php85-phar \
      php85-simplexml \
      php85-tokenizer \
      php85-xmlreader \
      php85-xmlwriter \
      php85-zip && \
    ln -sf php85 /usr/bin/php && \
    cd /app && \
    COMPOSER_ALLOW_SUPERUSER=1 composer update \
      twig/twig:3.32.1 \
      symfony/security-core:7.4.27 \
      symfony/http-foundation:7.4.27 \
      symfony/cache:7.4.27 \
      symfony/polyfill-php83:1.44.1 \
      --no-dev --no-scripts --no-interaction --no-progress

FROM docker.io/library/alpine:3.25

ARG VERSION=3.4.1
LABEL org.opencontainers.image.title="agendav" \
      org.opencontainers.image.description="AgenDAV CalDAV web client on Alpine, nginx and php-fpm" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.source="https://github.com/visibilityspots/dockerfile-agendav"

# apk upgrade first: the base image lags behind the Alpine repo.
# agendav is created before nginx is installed: the nginx package creates its own
# user at the next free system uid, which is now 101. agendav keeps uid 101, the
# owner of the data in an existing /app/var volume, so it must claim it first. The
# nginx group has to exist for that; the package then adds its user at another uid.
RUN apk upgrade --no-cache && \
    addgroup -S nginx && \
    adduser -S -D -H -u 101 -G nginx -h /app agendav && \
    apk add --no-cache \
      nginx \
      php85 \
      php85-ctype \
      php85-curl \
      php85-dom \
      php85-fpm \
      php85-iconv \
      php85-intl \
      php85-mbstring \
      php85-openssl \
      php85-pdo \
      php85-pdo_sqlite \
      php85-session \
      php85-simplexml \
      php85-tokenizer \
      php85-xml \
      php85-xmlreader \
      php85-xmlwriter && \
    ln -sf php85 /usr/bin/php && \
    rm -f /etc/nginx/http.d/default.conf /etc/php85/php-fpm.d/www.conf && \
    ln -sf /dev/stdout /var/log/nginx/access.log && \
    ln -sf /dev/stderr /var/log/nginx/error.log

COPY files/nginx.conf /etc/nginx/http.d/agendav.conf
COPY files/php-fpm.conf /etc/php85/php-fpm.d/agendav.conf
COPY files/php.ini /etc/php85/conf.d/90-agendav.ini
COPY files/entrypoint.sh /usr/local/bin/entrypoint.sh
COPY --from=builder /app /app
COPY files/settings.php /app/config/settings.php
# The code stays root-owned and read-only for php-fpm; only var/ is writable.
RUN mkdir -p /app/var/db /app/var/cache /app/var/log /app/var/sessions && \
    chown -R agendav:nginx /app/var && \
    chmod -R 750 /app/var

EXPOSE 80

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
