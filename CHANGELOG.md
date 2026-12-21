# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [v4.0.0-1] - 2026-12-21
### :construction_worker: Build System
- [`437b19a`](https://github.com/visibilityspots/dockerfile-agendav/commit/437b19aadc44416fe59e9161f00d971e0e4565bb) - **deps**: bump agendav to 4.0.0 *(commit by [@github-actions[bot]](https://github.com/apps/github-actions))*


## [v3.4.1-1] - 2026-12-21
### :bug: Bug Fixes
- [`da217b0`](https://github.com/visibilityspots/dockerfile-agendav/commit/da217b051ab5b5f8f714da709782f3f8d656a4ee) - **build**: pin twig 3.32.1 for the 2026-12-21 Twig advisories *(commit by [@visibilityspots](https://github.com/visibilityspots))*

### :construction_worker: Build System
- [`652cb3e`](https://github.com/visibilityspots/dockerfile-agendav/commit/652cb3ed41d0b1359f34e485cc0baad5c70a7bf8) - **deps**: bump agendav to 3.4.1 *(commit by [@github-actions[bot]](https://github.com/apps/github-actions))*
- [`e87abf3`](https://github.com/visibilityspots/dockerfile-agendav/commit/e87abf3d14dfba2e2ee6e39637f76ec49f70e4b1) - **upstream-watch**: pass the Gotify token for bump-PR messages *(commit by [@visibilityspots](https://github.com/visibilityspots))*


## [v3.4.0-4] - 2026-12-19
### :bug: Bug Fixes
- [`06539be`](https://github.com/visibilityspots/dockerfile-agendav/commit/06539bee93ad65931b1a0e454d3cd0e9fe18e5e9) - **build**: pin patched composer versions, build stage on the build platform *(commit by [@visibilityspots](https://github.com/visibilityspots))*
- [`664ff65`](https://github.com/visibilityspots/dockerfile-agendav/commit/664ff65d104b0741a97ed487e01e9cdeb1180e62) - **build**: patch symfony/http-foundation and symfony/cache in the builder stage *(commit by [@visibilityspots](https://github.com/visibilityspots))*


## [v3.4.0-3] - 2026-12-19
### :bug: Bug Fixes
- [`f1faa67`](https://github.com/visibilityspots/dockerfile-agendav/commit/f1faa6755a9473ba733aaf06f9af5b9f5f47c471) - **docker**: create the agendav user before installing nginx *(commit by [@visibilityspots](https://github.com/visibilityspots))*
- [`478782b`](https://github.com/visibilityspots/dockerfile-agendav/commit/478782b8b79539b9ed80d82f1c4fb63516dcda3f) - **deps**: patch vendored twig and symfony/security-core in the builder *(commit by [@visibilityspots](https://github.com/visibilityspots))*
- [`bc4776c`](https://github.com/visibilityspots/dockerfile-agendav/commit/bc4776ce8e336c135679f7e5645b159308e42798) - **docker**: add php85-tokenizer to the builder stage *(commit by [@visibilityspots](https://github.com/visibilityspots))*

### :white_check_mark: Tests
- [`ddb7ec4`](https://github.com/visibilityspots/dockerfile-agendav/commit/ddb7ec4563a215d95f85b216fbf3230ec8594242) - reword goss comment on the anonymous redirect *(commit by [@visibilityspots](https://github.com/visibilityspots))*


## [v3.4.0-2] - 2026-12-13
### :sparkles: New Features
- [`b330970`](https://github.com/visibilityspots/dockerfile-agendav/commit/b330970f8ddc298770bd19be99a0d073b01c2eaf) - add /healthz endpoint that opens no PHP session *(commit by [@visibilityspots](https://github.com/visibilityspots))*

[v3.4.0-2]: https://github.com/visibilityspots/dockerfile-agendav/compare/v3.4.0-1...v3.4.0-2
[v3.4.0-3]: https://github.com/visibilityspots/dockerfile-agendav/compare/v3.4.0-2...v3.4.0-3
[v3.4.0-4]: https://github.com/visibilityspots/dockerfile-agendav/compare/v3.4.0-3...v3.4.0-4
[v3.4.1-1]: https://github.com/visibilityspots/dockerfile-agendav/compare/v3.4.0-4...v3.4.1-1
[v4.0.0-1]: https://github.com/visibilityspots/dockerfile-agendav/compare/v3.4.1-1...v4.0.0-1
