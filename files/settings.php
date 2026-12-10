<?php
/**
 * AgenDAV settings for this image: everything comes from the environment, so
 * the image needs no mounted config. Only settings that differ from
 * config/default.settings.php are set here.
 */
$env = static function (string $name, string $default = ''): string {
    $value = getenv($name);
    return ($value === false || $value === '') ? $default : $value;
};

// The entrypoint generates a secret when AGENDAV_CSRF_SECRET is not set.
$csrf = $env('AGENDAV_CSRF_SECRET');
if ($csrf === '' && is_readable(__DIR__ . '/../var/csrf.secret')) {
    $csrf = trim((string) file_get_contents(__DIR__ . '/../var/csrf.secret'));
}

$caldav = $env('AGENDAV_CALDAV_SERVER', 'http://localhost/');

return [
    'site.title' => $env('AGENDAV_TITLE', 'Calendar'),

    'db.options' => [
        'driver' => 'pdo_sqlite',
        'path' => __DIR__ . '/../var/db/agendav.sqlite',
    ],

    'csrf.secret' => $csrf,

    // PHP file sessions: the default 'pdo' handler uses advisory locks, which
    // SQLite does not have ("SQLite does not support advisory locks", 3.4.0).
    'session.handler' => 'native',

    // Logs to the container output instead of dated files in var/log
    'log.file' => 'php://stderr',
    'log.level' => $env('AGENDAV_LOG_LEVEL', 'WARNING'),

    'caldav.baseurl' => $caldav,
    'caldav.authmethod' => $env('AGENDAV_CALDAV_AUTH', 'basic'),
    'caldav.baseurl.public' => $env('AGENDAV_CALDAV_PUBLIC_URL', $caldav),

    'defaults.timezone' => $env('AGENDAV_TIMEZONE', 'UTC'),
    'defaults.language' => $env('AGENDAV_LANG', 'en'),
    'defaults.weekstart' => (int) $env('AGENDAV_WEEKSTART', '1'),
    'defaults.date_format' => $env('AGENDAV_DATE_FORMAT', 'dmy'),
];
