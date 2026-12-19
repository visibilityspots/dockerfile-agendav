# AgenDAV

[![trivy](https://github.com/visibilityspots/dockerfile-agendav/actions/workflows/trivy.yml/badge.svg)](https://github.com/visibilityspots/dockerfile-agendav/actions/workflows/trivy.yml)
[![docker-hub-description](https://github.com/visibilityspots/dockerfile-agendav/actions/workflows/docker-hub-description.yml/badge.svg)](https://github.com/visibilityspots/dockerfile-agendav/actions/workflows/docker-hub-description.yml)
[![build status](https://github.com/visibilityspots/dockerfile-agendav/actions/workflows/main.yml/badge.svg)](https://github.com/visibilityspots/dockerfile-agendav/actions/workflows/main.yml)
[![gitHub release](https://img.shields.io/github/v/release/visibilityspots/dockerfile-agendav)](https://github.com/visibilityspots/dockerfile-agendav/releases)
[![docker image size](https://img.shields.io/docker/image-size/visibilityspots/agendav/latest)](https://hub.docker.com/r/visibilityspots/agendav)
[![docker pulls](https://img.shields.io/docker/pulls/visibilityspots/agendav.svg)](https://hub.docker.com/r/visibilityspots/agendav/)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

[AgenDAV](https://github.com/agendav/agendav), a web client for a CalDAV server
(Baikal, Radicale, Nextcloud, ...), published as
[`visibilityspots/agendav`](https://hub.docker.com/r/visibilityspots/agendav).
Configured only through environment variables, so it needs no mounted config.

## Run

```sh
docker run -d -p 8080:80 \
  -e AGENDAV_CALDAV_SERVER=https://caldav.example.com/cal.php/ \
  -e AGENDAV_TIMEZONE=Europe/Brussels \
  -e AGENDAV_LANG=nl \
  visibilityspots/agendav
```

Log in with the username and password of your CalDAV account.

## Configuration

| Variable | Default | |
|---|---|---|
| `AGENDAV_CALDAV_SERVER` | `http://localhost/` | CalDAV base URL that AgenDAV talks to |
| `AGENDAV_CALDAV_PUBLIC_URL` | `AGENDAV_CALDAV_SERVER` | CalDAV URL shown to users |
| `AGENDAV_CALDAV_AUTH` | `basic` | `basic` or `digest` |
| `AGENDAV_TIMEZONE` | `UTC` | default time zone for users |
| `AGENDAV_LANG` | `en` | default language |
| `AGENDAV_WEEKSTART` | `1` | 0 = Sunday, 1 = Monday |
| `AGENDAV_DATE_FORMAT` | `dmy` | `ymd`, `dmy` or `mdy` |
| `AGENDAV_TITLE` | `Calendar` | page title |
| `AGENDAV_LOG_LEVEL` | `WARNING` | logs go to stderr |
| `AGENDAV_CSRF_SECRET` | generated | 64 hex characters; when unset, one is generated in `/app/var` on the first start |

Calendar data stays on the CalDAV server. AgenDAV keeps user preferences and
sessions in SQLite under `/app/var`; mount a volume there to keep them across
container restarts. Without one, users log in again and preferences return to the
defaults after a restart. The database is created and migrated on every start.

Serve it over HTTPS (behind a reverse proxy): the session cookie is `Secure`.

## How the image is built

- **AgenDAV comes from the upstream release tarball**, its checksum pinned in the
  `Dockerfile`. The tarball already ships `vendor/` and the built assets, so
  nothing is compiled. It runs on **Alpine** with nginx and php-fpm 8.5.
- **A few vendored PHP packages are updated at build time.** The tarball's `vendor/`
  lags behind security fixes, so the builder stage runs `composer update` for the
  flagged packages (see the `Dockerfile` for which). These come from Packagist, not
  from the tarball and its checksum; the versions are pinned in the `Dockerfile` and
  checked in `goss.yaml`.
- **Sessions are PHP file sessions** (`session.handler = native`): the default
  database sessions need advisory locks, which SQLite does not have.
- The code is root-owned and read-only for php-fpm (uid 101, `agendav`); only
  `/app/var` is writable.

## Build

```sh
docker build -t visibilityspots/agendav:dev .
```

### buildx

```sh
docker buildx build --platform linux/amd64,linux/arm/v7,linux/arm64 -t visibilityspots/agendav:dev .
```

### dgoss

```sh
dgoss run visibilityspots/agendav:dev
```

### act

```sh
act -j main
```

## Releasing

CI runs on a tag, through the shared
[github-workflows](https://github.com/visibilityspots/github-workflows): build,
`dgoss` test against `goss.yaml`, multi-arch push to Docker Hub
(amd64, arm/v7, arm64), GitHub release. Tags are `v<agendav version>-<N>`; `N` counts
rebuilds of the same AgenDAV version (a base image bump, an `apk upgrade`).

A new AgenDAV version means updating `VERSION` and `SHA256` in the `Dockerfile`
**and** the version string in `goss.yaml`. That bump is automated: on a new
upstream release `upstream-watch` runs `.github/upstream-bump.sh`, builds and tests
the result and opens a pull request. Merging it, or a Dependabot PR that bumps the
Alpine base image, makes `upstream-tag` tag and release the merge commit.

## License

The files in this repository are MIT licensed. AgenDAV itself is GPL-3.0-or-later.
