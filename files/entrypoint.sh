#!/bin/sh
set -e

# var/ can be a fresh volume, owned by root. Only the directories themselves
# are fixed, never recursively.
mkdir -p /app/var/db /app/var/cache /app/var/log /app/var/sessions
chown agendav:nginx /app/var /app/var/db /app/var/cache /app/var/log /app/var/sessions

if [ -z "${AGENDAV_CSRF_SECRET:-}" ] && [ ! -s /app/var/csrf.secret ]; then
  (umask 027; php -r 'echo bin2hex(random_bytes(32));' > /app/var/csrf.secret)
  chown agendav:nginx /app/var/csrf.secret
fi

# Creates the SQLite database on the first start and applies new migrations
# after an upgrade. Fails the start when the database cannot be migrated.
su -s /bin/sh agendav -c 'php /app/bin/agendavcli migrations:migrate --no-interaction --allow-no-migration -q'

php-fpm85 --daemonize
exec nginx -g 'daemon off;'
